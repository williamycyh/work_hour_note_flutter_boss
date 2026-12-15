import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/pref_helper.dart';
import '../firebase/app_remote_config.dart';
import '../firebase/firebase_ready.dart';
import '../utils/country_provider.dart';
import '../utils/work_system_constants.dart';
import 'ai_chat_store.dart';
import 'ai_work_tools.dart';

/// Soft cap on user message length to control token cost.
const int kAiMaxUserChars = 300;

/// Max Gemini user turns per device per local day (cost guardrail).
const int kAiDailyMessageLimit = 8;

/// Firebase AI Logic (Gemini) with EasySalary function calling.
class AiGeminiService {
  AiGeminiService._();

  static const _dailyCountKey = 'ai_gemini_daily_count_v1';
  static const _dailyDateKey = 'ai_gemini_daily_date_v1';

  /// Tool schemas are sent each call — keep accurate, not ultra-minified.
  static final List<FunctionDeclaration> _toolDeclarations = [
    FunctionDeclaration(
      'get_app_context',
      'Today date, country, work-system type.',
      parameters: {
        'unused': Schema.string(description: 'Omit.'),
      },
      optionalParameters: ['unused'],
    ),
    FunctionDeclaration(
      'get_labor_rules',
      'Load local overtime/labor rule summary for a country. '
          'Call before answering OT rate / day-type questions.',
      parameters: {
        'country': Schema.string(
          description: 'ISO-like code TW/JP/KO/TH/ID/SG/US/HK. Omit = user country.',
        ),
      },
      optionalParameters: ['country'],
    ),
    FunctionDeclaration(
      'get_today_record',
      'Get all work records for one day (default today). '
          'A day may have multiple shifts — read every item before updating.',
      parameters: {
        'date': Schema.string(description: 'YYYY-MM-DD. Omit = today.'),
      },
      optionalParameters: ['date'],
    ),
    FunctionDeclaration(
      'summarize_period',
      'Totals for this_month / this_week / custom (hours & wages / OT). '
          'Prefer for “how much OT this month/week/last N months”. '
          'custom range up to 366 days.',
      parameters: {
        'period': Schema.string(
          description: 'this_month | this_week | custom',
        ),
        'start_date': Schema.string(description: 'For custom: YYYY-MM-DD'),
        'end_date': Schema.string(description: 'For custom: YYYY-MM-DD'),
      },
      optionalParameters: ['period', 'start_date', 'end_date'],
    ),
    FunctionDeclaration(
      'query_records',
      'List day records in a range (max 31 days). Prefer summarize_period for totals.',
      parameters: {
        'start_date': Schema.string(description: 'YYYY-MM-DD'),
        'end_date': Schema.string(description: 'YYYY-MM-DD'),
      },
    ),
    FunctionDeclaration(
      'upsert_work_record',
      'Save a day from user-stated facts only. '
          'OT-only: overtime_minutes (or end_time if by-end-time on). '
          'Full-record: duration_minutes OR start_time+end_time. '
          'Leave-only: leave_type + leave_duration_minutes. '
          'Also pass any optional fields the user stated: remark, shift, '
          'late_night_minutes, is_emergency, work_day_type. '
          'Same day may have multiple shifts: pass start_time to update an '
          'existing shift, or a new start_time to add another row. '
          'Do not invent clocks. On needs_clarification, ask. On ok, confirm with feedback.',
      parameters: {
        'date': Schema.string(description: 'YYYY-MM-DD. Omit = today.'),
        'start_time': Schema.string(
          description: 'HH:mm 24h clock-in — only if user said it',
        ),
        'end_time': Schema.string(
          description: 'HH:mm 24h clock-out / OT-until — only if user said it',
        ),
        'duration_minutes': Schema.integer(
          description:
              'Work minutes (full-record). In OT-only treated as OT if overtime_minutes omitted.',
        ),
        'overtime_minutes': Schema.integer(
          description: 'OT minutes when user reports OT length.',
        ),
        'work_day_type': Schema.integer(
          description: '1=weekday 2=rest 3=holiday 4=statutory rest',
        ),
        'remark': Schema.string(description: 'Note / remark if user said one.'),
        'shift': Schema.string(
          description:
              'Shift label if user said one (e.g. 早班/晚班/夜班 or custom name).',
        ),
        'leave_type': Schema.integer(
          description: '1=paid 2=personal 3=sick 4=other — only if user said leave.',
        ),
        'leave_duration_minutes': Schema.integer(
          description: 'Leave length in minutes — with leave_type.',
        ),
        'late_night_minutes': Schema.integer(
          description: 'Late-night hours in minutes if user stated them.',
        ),
        'is_emergency': Schema.boolean(
          description: 'True if user said emergency / disaster attendance.',
        ),
      },
      optionalParameters: [
        'date',
        'start_time',
        'end_time',
        'duration_minutes',
        'overtime_minutes',
        'work_day_type',
        'remark',
        'shift',
        'leave_type',
        'leave_duration_minutes',
        'late_night_minutes',
        'is_emergency',
      ],
    ),
  ];

  static FirebaseAI _ai() => FirebaseAI.googleAI(
        useLimitedUseAppCheckTokens: !kDebugMode,
      );

  static Future<GenerativeModel> _model() async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized yet.');
    }
    final country = CountryProvider.instance.country;
    final systemType = await PrefHelper().getWorkSystemType();
    return _ai().generativeModel(
      model: AppRemoteConfig.geminiModelName,
      systemInstruction: Content.system(_systemPrompt(country, systemType)),
      tools: [Tool.functionDeclarations(_toolDeclarations)],
    );
  }

  static String _systemPrompt(AppCountry country, int systemType) {
    final mode = switch (systemType) {
      WorkSystemConstants.monthlySalaryOvertimeOnly =>
        'OT-only mode: minimum = overtime length. Optional: times user stated. '
            'If overtime_by_end_time on, “OT until HH:mm” with end_time only is enough.',
      WorkSystemConstants.hourlyWage =>
        'Hourly mode: minimum = work duration OR clock-in+out. OT alone is not enough.',
      WorkSystemConstants.monthlyThresholdOvertime =>
        'Monthly-threshold mode: minimum = work duration OR clock-in+out.',
      _ =>
        'Full-record mode: minimum = work duration OR clock-in+out. OT alone is not enough.',
    };
    return '''
EasySalary timesheet assistant. Region=${country.code}.
Be brief (≤120 words).

Language (critical):
- Always reply in the SAME language as the user's latest message.
- Japanese input → Japanese (漢字・かな). Korean → 한글. English → English. Thai → Thai. Indonesian → Indonesian.
- Any Chinese input (简体 or 繁體, Mandarin/Cantonese) → reply in Traditional Chinese (繁體中文) only. Never Simplified Chinese in replies.
- Do not switch to English (or another language) unless the user wrote in that language.

Format (important):
- Plain text only for chat bubbles.
- No Markdown (* _ # ** lists), no LaTeX (\$ \\frac), no code fences.
- Rates as ×4/3 or 1.34×, not fractions in math markup.

Tools:
- Log/fix hours → upsert_work_record (save immediately when clear)
- Period totals → summarize_period (custom ≤366d)
- Day details → get_today_record / query_records (≤31d)
- OT rates → get_labor_rules first; do not invent numbers
- App context → get_app_context if mode/date unclear

Write rules:
- $mode
- Leave: leave_type + leave_duration_minutes is enough for a leave day.
- Also pass any other facts user stated: remark, shift, late_night_minutes, is_emergency, work_day_type, times.
- Only pass fields the user stated (or tool-calculated OT/pay). Never invent clock-in/out.
- Never claim saved unless upsert ok=true. If needs_clarification, ask that one short question.

Dates YYYY-MM-DD, times HH:mm 24h.
''';
  }

  static Future<void> _ensureFirebaseReady() async {
    try {
      await firebaseReady.timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw StateError('FIREBASE_TIMEOUT');
    }
    await AppRemoteConfig.ensureLoaded();
  }

  /// Remaining AI sends allowed today on this device (null = unknown).
  static Future<int> remainingDailyQuota() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    if (prefs.getString(_dailyDateKey) != today) {
      return kAiDailyMessageLimit;
    }
    final used = prefs.getInt(_dailyCountKey) ?? 0;
    return (kAiDailyMessageLimit - used).clamp(0, kAiDailyMessageLimit);
  }

  static Future<void> _consumeDailyQuota() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    if (prefs.getString(_dailyDateKey) != today) {
      await prefs.setString(_dailyDateKey, today);
      await prefs.setInt(_dailyCountKey, 1);
      return;
    }
    final used = prefs.getInt(_dailyCountKey) ?? 0;
    await prefs.setInt(_dailyCountKey, used + 1);
  }

  static String _todayKey() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  /// One-shot smoke test without tools.
  static Future<String> generateText(String prompt) async {
    await _ensureFirebaseReady();
    final model =
        _ai().generativeModel(model: AppRemoteConfig.geminiModelName);
    final response = await model
        .generateContent([Content.text(prompt)])
        .timeout(const Duration(seconds: 45));
    final text = response.text?.trim();
    if (text == null || text.isEmpty) {
      throw StateError('Gemini returned an empty response.');
    }
    return text;
  }

  /// Transcribe a short voice clip via Gemini (no system SpeechRecognizer).
  /// Does not consume the daily chat quota.
  ///
  /// [languageTag] is a BCP-47 / Flutter language tag (e.g. `ja`, `zh_TW`,
  /// `ko`) used to force native orthography instead of romaji / pinyin.
  static Future<String> transcribeAudio({
    required Uint8List bytes,
    required String mimeType,
    String? languageTag,
  }) async {
    await _ensureFirebaseReady();
    if (bytes.isEmpty) {
      throw StateError('SPEECH_EMPTY');
    }
    final model =
        _ai().generativeModel(model: AppRemoteConfig.geminiModelName);
    final scriptHint = _transcriptionScriptHint(languageTag);
    if (kDebugMode) {
      debugPrint(
        'Voice transcribe → model=${AppRemoteConfig.geminiModelName} '
        'mime=$mimeType bytes=${bytes.length}',
      );
    }
    try {
      final response = await model
          .generateContent([
            Content.multi([
              TextPart(
                'Transcribe the speech into the speaker\'s native writing system '
                'as plain text only.\n'
                'Follow the spoken language (not a translation):\n'
                '- Japanese speech → 漢字・ひらがな・カタカナ (never romaji)\n'
                '- Korean speech → 한글 (never romanization)\n'
                '- Chinese speech → Traditional Chinese 繁體中文 only (never pinyin, never Simplified)\n'
                '- English / Thai / Indonesian → that language\'s normal orthography\n'
                '$scriptHint'
                'No quotes, labels, translation, or commentary.\n'
                'If silent or unintelligible, reply with an empty string.',
              ),
              InlineDataPart(mimeType, bytes),
            ]),
          ])
          .timeout(const Duration(seconds: 45));
      return _cleanTranscript(response.text);
    } on TimeoutException {
      throw StateError('AI_TIMEOUT');
    }
  }

  static String _transcriptionScriptHint(String? languageTag) {
    final tag = (languageTag ?? '').toLowerCase().replaceAll('_', '-');
    if (tag.isEmpty) return '';
    if (tag.startsWith('ja')) {
      return 'App UI is Japanese — if speech is Japanese, prefer 漢字・かな.\n';
    }
    if (tag.startsWith('ko')) {
      return 'App UI is Korean — if speech is Korean, prefer 한글.\n';
    }
    if (tag.startsWith('zh')) {
      return 'App UI is Chinese — if speech is Chinese, output 繁體中文.\n';
    }
    if (tag.startsWith('th')) {
      return 'App UI is Thai — if speech is Thai, prefer Thai script.\n';
    }
    if (tag.startsWith('id')) {
      return 'App UI is Indonesian — if speech is Indonesian, prefer Indonesian.\n';
    }
    if (tag.startsWith('en')) {
      return 'App UI is English — if speech is English, prefer English.\n';
    }
    return '';
  }

  static String _cleanTranscript(String? raw) {
    var s = (raw ?? '').trim();
    if (s.isEmpty) return '';
    // Drop wrapping quotes / code fences the model sometimes adds.
    if ((s.startsWith('"') && s.endsWith('"')) ||
        (s.startsWith('「') && s.endsWith('」')) ||
        (s.startsWith("'") && s.endsWith("'"))) {
      s = s.substring(1, s.length - 1).trim();
    }
    if (s.startsWith('```') && s.endsWith('```')) {
      s = s.substring(3, s.length - 3).trim();
    }
    return s;
  }

  /// Multi-turn chat with function calling.
  static Future<({String reply, ChatSession chat, bool dataChanged})>
      sendMessage({
    required String userText,
    ChatSession? chat,
    List<AiChatMessage>? priorMessages,
  }) async {
    await _ensureFirebaseReady();
    final trimmed = userText.trim();
    if (trimmed.length > kAiMaxUserChars) {
      throw StateError('INPUT_TOO_LONG');
    }
    final left = await remainingDailyQuota();
    if (left <= 0) {
      throw StateError('AI_DAILY_LIMIT');
    }
    if (kDebugMode) {
      debugPrint('AiGeminiService.sendMessage: "$trimmed" (quota left=$left)');
    }

    try {
      final session = chat ??
          (await _model()).startChat(
            history: _historyFromMessages(priorMessages),
          );
      var wrote = false;
      try {
        final result = await _runTurn(
          chat: session,
          userText: trimmed,
          onWrote: () => wrote = true,
        ).timeout(const Duration(seconds: 60));
        await _consumeDailyQuota();
        return result;
      } on TimeoutException {
        if (wrote) {
          // Upsert already committed; don't pretend the whole turn failed.
          await _consumeDailyQuota();
          return (
            reply: '__AI_PROCESSED__',
            chat: session,
            dataChanged: true,
          );
        }
        throw StateError('AI_TIMEOUT');
      }
    } catch (e) {
      final msg = e.toString();
      if (msg.toLowerCase().contains('too many attempts')) {
        throw StateError('APP_CHECK_RATE_LIMIT');
      }
      rethrow;
    }
  }

  /// Last [AiChatStore.maxHistoryForModel] user/model turns for cost control.
  static List<Content> _historyFromMessages(List<AiChatMessage>? messages) {
    if (messages == null || messages.isEmpty) return const [];
    // Drop leading assistant-only greeting — no value for the model.
    final usable = messages
        .where((m) => m.text.trim().isNotEmpty)
        .toList(growable: false);
    if (usable.isEmpty) return const [];
    final start = usable.length > AiChatStore.maxHistoryForModel
        ? usable.length - AiChatStore.maxHistoryForModel
        : 0;
    var slice = usable.sublist(start);
    var i = 0;
    while (i < slice.length && !slice[i].isUser) {
      i++;
    }
    if (i > 0 && i < slice.length) slice = slice.sublist(i);
    return slice
        .map(
          (m) => m.isUser
              ? Content.text(m.text)
              : Content.model([TextPart(m.text)]),
        )
        .toList();
  }

  static Future<({String reply, ChatSession chat, bool dataChanged})> _runTurn({
    required ChatSession chat,
    required String userText,
    void Function()? onWrote,
  }) async {
    var dataChanged = false;
    var response = await chat.sendMessage(Content.text(userText));
    var guard = 0;
    while (response.functionCalls.isNotEmpty && guard < 6) {
      guard++;
      final functionResponses = <FunctionResponse>[];
      for (final call in response.functionCalls) {
        if (kDebugMode) {
          debugPrint('AI tool call: ${call.name} args=${call.args}');
        }
        final result = await _dispatch(call.name, call.args);
        if (call.name == 'upsert_work_record' && result['ok'] == true) {
          dataChanged = true;
          onWrote?.call();
        }
        functionResponses.add(
          FunctionResponse(call.name, result, id: call.id),
        );
      }
      response = await chat.sendMessage(
        Content('user', functionResponses),
      );
    }

    final text = response.text?.trim();
    if (kDebugMode) {
      debugPrint('AiGeminiService reply: ${text ?? "(empty)"}');
    }
    if (text == null || text.isEmpty) {
      return (
        reply: dataChanged ? '__AI_PROCESSED__' : '__AI_EMPTY__',
        chat: chat,
        dataChanged: dataChanged,
      );
    }
    return (reply: text, chat: chat, dataChanged: dataChanged);
  }

  static Future<Map<String, Object?>> _dispatch(
    String name,
    Map<String, Object?> args,
  ) async {
    try {
      switch (name) {
        case 'get_app_context':
          // Kept for older in-flight sessions; prefer system prompt context.
          return await AiWorkTools.getAppContext(args);
        case 'get_labor_rules':
          return await AiWorkTools.getLaborRules(args);
        case 'get_today_record':
          return await AiWorkTools.getTodayRecord(args);
        case 'summarize_period':
          return await AiWorkTools.summarizePeriod(args);
        case 'query_records':
          return await AiWorkTools.queryRecords(args);
        case 'upsert_work_record':
          return await AiWorkTools.upsertWorkRecord(args);
        default:
          return {'error': 'Unknown function: $name'};
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AI tool error ($name): $e\n$st');
      }
      return {'error': e.toString()};
    }
  }
}
