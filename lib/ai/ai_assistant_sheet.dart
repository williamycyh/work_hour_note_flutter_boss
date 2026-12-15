import 'dart:async';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../utils/app_colors.dart';
import '../pro/ai_quota_service.dart';
import '../pro/paywall_page.dart';
import 'ai_chat_list_page.dart';
import 'ai_chat_store.dart';
import 'ai_gemini_service.dart';
import 'ai_greeting.dart';

/// Modal chat sheet: text / voice → Gemini + local tools.
/// Conversation is persisted locally; closing the sheet does not wipe it.
class AiAssistantSheet extends StatefulWidget {
  const AiAssistantSheet({
    super.key,
    this.onDataChanged,
    this.conversationId,
    this.openedFromList = false,
  });

  final VoidCallback? onDataChanged;
  final String? conversationId;

  /// When true, history button just closes the sheet (list is already underneath).
  final bool openedFromList;

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onDataChanged,
    String? conversationId,
    bool openedFromList = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AiAssistantSheet(
        onDataChanged: onDataChanged,
        conversationId: conversationId,
        openedFromList: openedFromList,
      ),
    );
  }

  @override
  State<AiAssistantSheet> createState() => _AiAssistantSheetState();
}

class _AiAssistantSheetState extends State<AiAssistantSheet> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _recorder = AudioRecorder();

  AiConversation? _convo;
  ChatSession? _chat;
  bool _loading = true;
  bool _voiceMode = false;
  bool _listening = false;
  bool _transcribing = false;
  bool _sending = false;
  bool _pressHeld = false;
  String? _error;
  String? _inputHint;
  String? _recordPath;
  Timer? _maxRecordTimer;
  DateTime? _recordStartedAt;

  static const _maxRecordDuration = Duration(seconds: 45);
  static const _minRecordDuration = Duration(milliseconds: 400);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final l10n = AppLocalizations.of(context);
    final systemType = await AiGreeting.currentSystemType();
    final greeting =
        l10n == null ? null : AiGreeting.forSystemType(l10n, systemType);
    final hint =
        l10n == null ? null : AiGreeting.hintForSystemType(l10n, systemType);

    await AiChatStore.pruneEmptyConversations();

    AiConversation? convo;
    final id = widget.conversationId;
    if (id != null && id.isNotEmpty) {
      convo = await AiChatStore.get(id);
      if (convo != null && !convo.hasUserMessage) {
        await AiChatStore.discardIfEmpty(convo);
        convo = null;
      }
    }
    if (convo == null) {
      final activeId = await AiChatStore.getActiveId();
      if (activeId != null) {
        convo = await AiChatStore.get(activeId);
        if (convo != null && !convo.hasUserMessage) {
          await AiChatStore.discardIfEmpty(convo);
          convo = null;
        }
      }
    }
    if (convo == null) {
      convo = AiChatStore.draft(greeting: greeting);
    } else if (!widget.openedFromList &&
        convo.messages.length >= AiChatStore.autoNewChatMessageThreshold) {
      // Edge entry resume: long thread → start fresh (old chat stays in history).
      convo = AiChatStore.draft(greeting: greeting);
    } else {
      await AiChatStore.setActiveId(convo.id);
    }

    if (!mounted) return;
    setState(() {
      _convo = convo;
      _inputHint = hint;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _maxRecordTimer?.cancel();
    final convo = _convo;
    if (convo != null && !convo.hasUserMessage) {
      // Fire-and-forget: drop greeting-only drafts.
      AiChatStore.discardIfEmpty(convo);
    }
    _controller.dispose();
    _scrollController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _persist() async {
    final convo = _convo;
    if (convo == null) return;
    await AiChatStore.save(convo);
  }

  Future<void> _onHoldStart() async {
    if (_transcribing || _sending || _loading || _listening) return;
    if (!await AiQuotaService.canUse()) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() => _error = l10n.proAiQuotaExceeded);
      await PaywallPage.open(context, source: 'ai');
      return;
    }

    _pressHeld = true;

    final l10n = AppLocalizations.of(context)!;
    try {
      final allowed = await _recorder.hasPermission();
      if (!allowed) {
        _pressHeld = false;
        if (!mounted) return;
        setState(() => _error = l10n.aiSpeechUnavailable);
        _showSpeechSnack(l10n.aiSpeechUnavailable);
        return;
      }
      if (!_pressHeld) return;

      final dir = await getTemporaryDirectory();
      // WAV is the most reliable Gemini inline format on iOS.
      // AAC/M4A + audio/mp4 often returns INVALID_ARGUMENT from googleAI().
      final path =
          '${dir.path}/ai_voice_${DateTime.now().millisecondsSinceEpoch}.wav';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
      if (!_pressHeld) {
        await _cancelRecording();
        return;
      }
      _recordPath = path;
      _recordStartedAt = DateTime.now();
      _maxRecordTimer?.cancel();
      _maxRecordTimer = Timer(_maxRecordDuration, () {
        if (_listening && mounted) {
          _onHoldEnd();
        }
      });
      if (!mounted) return;
      setState(() {
        _listening = true;
        _error = null;
      });
    } catch (e) {
      _pressHeld = false;
      if (kDebugMode) {
        debugPrint('Voice record start failed: $e');
      }
      if (!mounted) return;
      setState(() {
        _listening = false;
        _error = l10n.aiSpeechUnavailable;
      });
      _showSpeechSnack(l10n.aiSpeechUnavailable);
    }
  }

  Future<void> _onHoldEnd() async {
    if (!_pressHeld && !_listening) return;
    _pressHeld = false;
    if (!_listening || _transcribing) return;

    final started = _recordStartedAt;
    _recordStartedAt = null;
    if (started != null &&
        DateTime.now().difference(started) < _minRecordDuration) {
      await _cancelRecording();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() => _error = l10n.aiVoiceEmpty);
      _showSpeechSnack(l10n.aiVoiceEmpty);
      return;
    }

    await _stopAndTranscribe();
  }

  Future<void> _stopAndTranscribe() async {
    _maxRecordTimer?.cancel();
    _maxRecordTimer = null;
    // Synchronous lock: iOS can fire pointer-up twice after gesture-gate timeout.
    if (!_listening || _transcribing) return;

    final l10n = AppLocalizations.of(context)!;
    final languageTag = Localizations.localeOf(context).toLanguageTag();
    _listening = false;
    _transcribing = true;
    if (mounted) {
      setState(() {
        _error = null;
      });
    }

    String? path;
    try {
      path = await _recorder.stop() ?? _recordPath;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Voice record stop failed: $e');
      }
    }
    _recordPath = null;

    if (path == null || path.isEmpty) {
      if (!mounted) return;
      setState(() {
        _transcribing = false;
        _error = l10n.aiVoiceEmpty;
      });
      _showSpeechSnack(l10n.aiVoiceEmpty);
      return;
    }

    try {
      final file = File(path);
      if (!await file.exists()) {
        throw StateError('SPEECH_EMPTY');
      }
      final bytes = await file.readAsBytes();
      try {
        await file.delete();
      } catch (_) {}

      if (bytes.isEmpty) {
        throw StateError('SPEECH_EMPTY');
      }

      if (kDebugMode) {
        final magic = bytes.length >= 4
            ? bytes.sublist(0, 4).map((b) => b.toRadixString(16).padLeft(2, '0')).join()
            : 'n/a';
        debugPrint(
          'Voice clip bytes=${bytes.length} mime=audio/wav magic=$magic',
        );
      }

      final text = await AiGeminiService.transcribeAudio(
        bytes: bytes,
        mimeType: 'audio/wav',
        languageTag: languageTag,
      );
      if (!mounted) return;

      final trimmed = text.trim();
      if (trimmed.isEmpty) {
        setState(() {
          _transcribing = false;
          _error = l10n.aiVoiceEmpty;
        });
        _showSpeechSnack(l10n.aiVoiceEmpty);
        return;
      }

      var words = trimmed;
      if (words.length > kAiMaxUserChars) {
        words = words.substring(0, kAiMaxUserChars);
      }
      setState(() {
        _controller.text = words;
        _controller.selection = TextSelection.collapsed(offset: words.length);
        // Keep "processing" hint visible through chat send.
        _transcribing = false;
        _sending = true;
      });
      await _send(fromVoice: true);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Voice transcribe failed: $e');
      }
      if (!mounted) return;
      final friendly = _friendlyError(e, l10n);
      setState(() {
        _transcribing = false;
        _error = friendly;
      });
      _showSpeechSnack(friendly);
    }
  }

  Future<void> _cancelRecording() async {
    _maxRecordTimer?.cancel();
    _maxRecordTimer = null;
    _pressHeld = false;
    _recordStartedAt = null;
    try {
      if (await _recorder.isRecording()) {
        final path = await _recorder.stop();
        if (path != null) {
          try {
            await File(path).delete();
          } catch (_) {}
        }
      }
    } catch (_) {}
    _recordPath = null;
    if (mounted) {
      setState(() {
        _listening = false;
        _transcribing = false;
      });
    }
  }

  void _showSpeechSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _localizeReply(String reply, AppLocalizations l10n) {
    if (reply == '__AI_PROCESSED__') return l10n.aiProcessedOk;
    if (reply == '__AI_EMPTY__') return l10n.aiEmptyReply;
    return _toPlainChatText(reply);
  }

  static String _toPlainChatText(String raw) {
    var s = raw;
    s = s.replaceAllMapped(
      RegExp(r'\$\$?([^$]+)\$\$?'),
      (m) {
        var inner = m[1] ?? '';
        inner = inner.replaceAllMapped(
          RegExp(r'\\frac\{([^}]+)\}\{([^}]+)\}'),
          (f) => '${f[1]}/${f[2]}',
        );
        return inner.replaceAll(r'\times', '×').replaceAll(r'\approx', '≈');
      },
    );
    s = s.replaceAllMapped(
      RegExp(r'\\frac\{([^}]+)\}\{([^}]+)\}'),
      (m) => '${m[1]}/${m[2]}',
    );
    s = s.replaceAllMapped(RegExp(r'\*\*([^*]+)\*\*'), (m) => m[1] ?? '');
    s = s.replaceAllMapped(RegExp(r'__([^_]+)__'), (m) => m[1] ?? '');
    s = s.replaceAllMapped(
      RegExp(r'(?<!\*)\*([^*\n]+)\*(?!\*)'),
      (m) => m[1] ?? '',
    );
    s = s.replaceAllMapped(
      RegExp(r'^[\s]*#{1,6}\s+', multiLine: true),
      (_) => '',
    );
    s = s.replaceAllMapped(
      RegExp(r'^[\s]*[-*•]\s+', multiLine: true),
      (_) => '• ',
    );
    return s.trim();
  }

  String _friendlyError(Object e, AppLocalizations l10n) {
    final s = e.toString();
    if (s.contains('INPUT_TOO_LONG')) {
      return l10n.aiInputTooLong(kAiMaxUserChars);
    }
    if (s.contains('AI_DAILY_LIMIT')) {
      return l10n.aiErrorDailyLimit(kAiDailyMessageLimit);
    }
    if (s.contains('SPEECH_EMPTY')) {
      return l10n.aiVoiceEmpty;
    }
    if (s.contains('APP_CHECK_RATE_LIMIT') ||
        s.toLowerCase().contains('too many attempts')) {
      return l10n.aiErrorRateLimit;
    }
    if (s.contains('FIREBASE_TIMEOUT')) {
      return l10n.aiErrorFirebaseTimeout;
    }
    if (s.contains('AI_TIMEOUT') ||
        s.contains('Timeout') ||
        s.contains('超时') ||
        s.contains('逾時')) {
      return l10n.aiErrorTimeout;
    }
    if (s.contains('App Check') ||
        s.contains('appCheck') ||
        s.contains('403')) {
      return l10n.aiErrorAppCheck;
    }
    return s
        .replaceFirst(RegExp(r'^Exception:\s*'), '')
        .replaceFirst(RegExp(r'^Bad state:\s*'), '');
  }

  Future<void> _send({bool fromVoice = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final convo = _convo;
    final text = _controller.text.trim();
    if (convo == null || text.isEmpty) return;
    if (_sending && !fromVoice) return;

    if (text.length > kAiMaxUserChars) {
      setState(() {
        _sending = false;
        _error = l10n.aiInputTooLong(kAiMaxUserChars);
      });
      return;
    }

    if (!fromVoice) {
      if (!await AiQuotaService.canUse()) {
        if (!mounted) return;
        setState(() {
          _sending = false;
          _error = l10n.proAiQuotaExceeded;
        });
        await PaywallPage.open(context, source: 'ai');
        return;
      }
    }

    if (!fromVoice && (_listening || _transcribing)) {
      await _cancelRecording();
    }

    final prior = List<AiChatMessage>.from(convo.messages);
    final userMsg = AiChatMessage(text: text, isUser: true);
    final onDataChanged = widget.onDataChanged;
    setState(() {
      convo.messages.add(userMsg);
      _controller.clear();
      _sending = true;
      _error = null;
    });
    await _persist();
    _scrollToEnd();

    try {
      final result = await AiGeminiService.sendMessage(
        userText: text,
        chat: _chat,
        priorMessages: _chat == null ? prior : null,
      );
      final replyText = _localizeReply(result.reply, l10n);
      convo.messages.add(AiChatMessage(text: replyText, isUser: false));
      await AiQuotaService.consume();
      await AiChatStore.save(convo);
      // Refresh home even if the sheet was closed mid-request.
      if (result.dataChanged) {
        onDataChanged?.call();
      }
      if (!mounted) return;
      setState(() {
        _chat = result.chat;
        _sending = false;
      });
      if (result.dataChanged) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.aiProcessedOk),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      _scrollToEnd();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AiAssistantSheet send failed: $e\n$st');
      }
      final friendly = _friendlyError(e, l10n);
      convo.messages.add(
        AiChatMessage(text: l10n.aiRequestFailed(friendly), isUser: false),
      );
      await AiChatStore.save(convo);
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = friendly;
      });
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      // reverse:true → offset 0 is the visual bottom (latest messages).
      _scrollController.jumpTo(0);
    });
  }

  Future<void> _openHistory() async {
    final onDataChanged = widget.onDataChanged;
    final navigator = Navigator.of(context);
    navigator.pop();
    if (widget.openedFromList) return;
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AiChatListPage(onDataChanged: onDataChanged),
      ),
    );
  }

  Future<void> _startNewChat() async {
    final l10n = AppLocalizations.of(context)!;
    final prev = _convo;
    if (prev != null && !prev.hasUserMessage) {
      await AiChatStore.discardIfEmpty(prev);
    }
    final greeting = await AiGreeting.forCurrentMode(l10n);
    final convo = AiChatStore.draft(greeting: greeting);
    if (!mounted) return;
    setState(() {
      _convo = convo;
      _chat = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height * 0.72;
    final messages = _convo?.messages ?? const <AiChatMessage>[];

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.deferToChild,
        child: Container(
          height: height,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.aiAssistantTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.aiChatHistory,
                      onPressed: _loading ? null : _openHistory,
                      icon: const Icon(
                        Icons.forum_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.aiChatNew,
                      onPressed: _loading ? null : _startNewChat,
                      icon: const Icon(Icons.add, color: AppColors.textSecondary),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close, color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF0F0F0)),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                    : ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: messages.length + (_sending ? 1 : 0),
                      itemBuilder: (context, index) {
                        // reverse:true → index 0 sits at the visual bottom.
                        if (_sending && index == 0) {
                          return const Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          );
                        }
                        final msgIndex =
                            messages.length - 1 - (index - (_sending ? 1 : 0));
                        return _Bubble(message: messages[msgIndex]);
                      },
                    ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildModeToggle(l10n),
                    Expanded(
                      child: _voiceMode
                          ? _buildVoiceBar(l10n)
                          : _buildTextBar(l10n),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildModeToggle(AppLocalizations l10n) {
    return IconButton(
      tooltip: _voiceMode ? l10n.aiModeText : l10n.aiModeVoice,
      onPressed: _loading
          ? null
          : () async {
              if (_listening || _transcribing) {
                await _cancelRecording();
              }
              if (!mounted) return;
              setState(() => _voiceMode = !_voiceMode);
            },
      icon: Icon(
        _voiceMode ? Icons.keyboard_alt_outlined : Icons.mic_none_rounded,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildTextBar(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 4,
            maxLength: kAiMaxUserChars,
            enabled: !_loading,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            buildCounter: (
              context, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) {
              if (currentLength < maxLength! - 40) {
                return const SizedBox.shrink();
              }
              return Text(
                '$currentLength/$maxLength',
                style: TextStyle(
                  fontSize: 11,
                  color: currentLength >= maxLength
                      ? Colors.redAccent
                      : AppColors.textTertiary,
                ),
              );
            },
            decoration: InputDecoration(
              hintText: _inputHint ?? l10n.aiInputHintFull,
              filled: true,
              fillColor: const Color(0xFFF5F6FA),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: (_sending || _loading) ? null : _send,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.send_rounded),
        ),
      ],
    );
  }

  Widget _buildVoiceBar(AppLocalizations l10n) {
    final processing = _transcribing || _sending;
    final String label;
    if (_transcribing) {
      label = l10n.aiVoiceTranscribing;
    } else if (_sending) {
      label = l10n.aiVoiceSending;
    } else if (_listening) {
      label = l10n.aiVoiceStop;
    } else {
      label = l10n.aiVoiceTapToSpeak;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_controller.text.trim().isNotEmpty && !processing)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _controller.text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) {
                  if (_loading || processing) return;
                  _onHoldStart();
                },
                onPointerUp: (_) {
                  if (_loading || processing) return;
                  _onHoldEnd();
                },
                onPointerCancel: (_) {
                  if (_listening || _pressHeld) {
                    _cancelRecording();
                  }
                },
                child: Material(
                  color: _listening
                      ? Colors.redAccent
                      : (processing
                          ? AppColors.primary.withValues(alpha: 0.85)
                          : AppColors.primary),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (processing)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        else
                          Icon(
                            _listening
                                ? Icons.mic_rounded
                                : Icons.mic_none_rounded,
                            color: Colors.white,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isUser ? 14 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 14),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isUser ? Colors.white : AppColors.textPrimary,
            fontSize: 14,
            height: 1.35,
          ),
        ),
      ),
    );
  }
}
