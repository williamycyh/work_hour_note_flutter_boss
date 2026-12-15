import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// One bubble in an AI conversation (UI + resume history).
class AiChatMessage {
  AiChatMessage({
    required this.text,
    required this.isUser,
    int? createdAtMs,
  }) : createdAtMs = createdAtMs ?? DateTime.now().millisecondsSinceEpoch;

  final String text;
  final bool isUser;
  final int createdAtMs;

  Map<String, dynamic> toJson() => {
        'text': text,
        'isUser': isUser,
        'createdAtMs': createdAtMs,
      };

  factory AiChatMessage.fromJson(Map<String, dynamic> json) => AiChatMessage(
        text: (json['text'] as String?) ?? '',
        isUser: json['isUser'] == true,
        createdAtMs: (json['createdAtMs'] as num?)?.toInt(),
      );
}

class AiConversation {
  AiConversation({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAtMs,
    required this.updatedAtMs,
    int? messageCount,
  }) : messageCount = messageCount ?? messages.length;

  final String id;
  String title;
  final List<AiChatMessage> messages;
  final int createdAtMs;
  int updatedAtMs;

  /// For list rows loaded from index (messages may be empty).
  int messageCount;

  bool get hasUserMessage => messages.any((m) => m.isUser);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'messages': messages.map((m) => m.toJson()).toList(),
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };

  Map<String, dynamic> toIndexJson() => {
        'id': id,
        'title': title,
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
        'messageCount': messageCount,
      };

  factory AiConversation.fromJson(Map<String, dynamic> json) {
    final raw = json['messages'];
    final list = <AiChatMessage>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          list.add(AiChatMessage.fromJson(item));
        } else if (item is Map) {
          list.add(AiChatMessage.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return AiConversation(
      id: (json['id'] as String?) ?? const Uuid().v4(),
      title: (json['title'] as String?) ?? '',
      messages: list,
      createdAtMs: (json['createdAtMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
      updatedAtMs: (json['updatedAtMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
      messageCount: list.length,
    );
  }

  factory AiConversation.fromIndexJson(Map<String, dynamic> json) {
    return AiConversation(
      id: (json['id'] as String?) ?? const Uuid().v4(),
      title: (json['title'] as String?) ?? '',
      messages: const [],
      createdAtMs: (json['createdAtMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
      updatedAtMs: (json['updatedAtMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
      messageCount: (json['messageCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Local chat history: one SharedPreferences key per conversation.
/// Index key only holds lightweight metadata for the list page.
class AiChatStore {
  AiChatStore._();

  static const _legacyAllKey = 'ai_chat_conversations_v1';
  static const _indexKey = 'ai_chat_index_v2';
  static const _activeKey = 'ai_chat_active_id_v1';
  static const _convoKeyPrefix = 'ai_chat_convo_v2_';

  /// Soft caps for disk size when a single chat grows very long.
  static const maxMessagesPerChat = 80;
  /// Keep short — each resume re-sends history tokens.
  static const maxHistoryForModel = 6;
  /// When opening AI from the edge entry, start a new chat if the latest
  /// conversation already has this many messages. Does not block chatting
  /// in an existing long thread opened from history.
  static const autoNewChatMessageThreshold = 30;

  static const _uuid = Uuid();

  static String _convoKey(String id) => '$_convoKeyPrefix$id';

  /// List metadata only — does not load message bodies.
  /// Empty drafts (greeting only, no user turn) are pruned and omitted.
  static Future<List<AiConversation>> listConversations() async {
    await _migrateLegacyIfNeeded();
    await pruneEmptyConversations();
    final index = await _loadIndex();
    index.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
    return index;
  }

  /// Load a single full conversation by id.
  static Future<AiConversation?> get(String id) async {
    await _migrateLegacyIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_convoKey(id));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AiConversation.fromJson(decoded);
      }
      if (decoded is Map) {
        return AiConversation.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {}
    return null;
  }

  static Future<String?> getActiveId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeKey);
  }

  static Future<void> setActiveId(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null || id.isEmpty) {
      await prefs.remove(_activeKey);
    } else {
      await prefs.setString(_activeKey, id);
    }
  }

  /// In-memory draft only — not written until the user sends a message.
  static AiConversation draft({String? greeting}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return AiConversation(
      id: _uuid.v4(),
      title: '',
      messages: [
        if (greeting != null && greeting.trim().isNotEmpty)
          AiChatMessage(text: greeting.trim(), isUser: false, createdAtMs: now),
      ],
      createdAtMs: now,
      updatedAtMs: now,
    );
  }

  /// Kept for call sites that expect async; same as [draft] (no disk write).
  static Future<AiConversation> create({String? greeting}) async {
    await _migrateLegacyIfNeeded();
    return draft(greeting: greeting);
  }

  /// Persist only after at least one user message; otherwise discard.
  static Future<void> save(AiConversation convo) async {
    await _migrateLegacyIfNeeded();
    if (!convo.hasUserMessage) {
      await discardIfEmpty(convo);
      return;
    }
    if (convo.messages.length > maxMessagesPerChat) {
      final drop = convo.messages.length - maxMessagesPerChat;
      convo.messages.removeRange(0, drop);
    }
    if (convo.title.trim().isEmpty) {
      for (final m in convo.messages) {
        if (!m.isUser) continue;
        final t = m.text.trim();
        if (t.isEmpty) continue;
        convo.title = t.length > 36 ? '${t.substring(0, 36)}…' : t;
        break;
      }
    }
    convo.updatedAtMs = DateTime.now().millisecondsSinceEpoch;
    convo.messageCount = convo.messages.length;

    await _writeConversation(convo);
    await _upsertIndex(convo);
    await setActiveId(convo.id);
  }

  /// Remove a draft that never got a user message (from disk if present).
  static Future<void> discardIfEmpty(AiConversation convo) async {
    if (convo.hasUserMessage) return;
    await delete(convo.id);
  }

  /// Delete conversations with no user turn (greeting-only leftovers).
  static Future<void> pruneEmptyConversations() async {
    await _migrateLegacyIfNeeded();
    final index = await _loadIndex();
    if (index.isEmpty) return;
    final kept = <AiConversation>[];
    final prefs = await SharedPreferences.getInstance();
    for (final meta in index) {
      final full = await get(meta.id);
      if (full != null && full.hasUserMessage) {
        kept.add(
          AiConversation(
            id: full.id,
            title: full.title,
            messages: const [],
            createdAtMs: full.createdAtMs,
            updatedAtMs: full.updatedAtMs,
            messageCount: full.messages.length,
          ),
        );
      } else {
        await prefs.remove(_convoKey(meta.id));
      }
    }
    await _saveIndex(kept);
    final active = await getActiveId();
    if (active != null && kept.every((c) => c.id != active)) {
      await setActiveId(kept.isEmpty ? null : kept.first.id);
    }
  }

  static Future<void> delete(String id) async {
    await _migrateLegacyIfNeeded();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_convoKey(id));

    final index = await _loadIndex();
    index.removeWhere((c) => c.id == id);
    await _saveIndex(index);

    final active = await getActiveId();
    if (active == id) {
      await setActiveId(index.isEmpty ? null : index.first.id);
    }
  }

  static Future<void> _writeConversation(AiConversation convo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_convoKey(convo.id), jsonEncode(convo.toJson()));
  }

  static Future<void> _upsertIndex(AiConversation convo) async {
    final index = await _loadIndex();
    final meta = AiConversation(
      id: convo.id,
      title: convo.title,
      messages: const [],
      createdAtMs: convo.createdAtMs,
      updatedAtMs: convo.updatedAtMs,
      messageCount: convo.messageCount,
    );
    final idx = index.indexWhere((c) => c.id == convo.id);
    if (idx >= 0) {
      index[idx] = meta;
    } else {
      index.insert(0, meta);
    }
    index.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
    await _saveIndex(index);
  }

  static Future<List<AiConversation>> _loadIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_indexKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final list = <AiConversation>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          list.add(AiConversation.fromIndexJson(item));
        } else if (item is Map) {
          list.add(
            AiConversation.fromIndexJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveIndex(List<AiConversation> index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _indexKey,
      jsonEncode(index.map((c) => c.toIndexJson()).toList()),
    );
  }

  /// One-shot move from the old single-blob key into per-conversation keys.
  static Future<void> _migrateLegacyIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(_legacyAllKey);
    if (legacy == null || legacy.isEmpty) return;

    try {
      final decoded = jsonDecode(legacy);
      if (decoded is List) {
        final index = <AiConversation>[];
        for (final item in decoded) {
          Map<String, dynamic>? map;
          if (item is Map<String, dynamic>) {
            map = item;
          } else if (item is Map) {
            map = Map<String, dynamic>.from(item);
          }
          if (map == null) continue;
          final convo = AiConversation.fromJson(map);
          if (!convo.hasUserMessage) continue;
          await prefs.setString(_convoKey(convo.id), jsonEncode(convo.toJson()));
          index.add(
            AiConversation(
              id: convo.id,
              title: convo.title,
              messages: const [],
              createdAtMs: convo.createdAtMs,
              updatedAtMs: convo.updatedAtMs,
              messageCount: convo.messages.length,
            ),
          );
        }
        index.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
        await _saveIndex(index);
      }
    } catch (_) {
      // Keep legacy key if parse fails so we can retry later.
      return;
    }
    await prefs.remove(_legacyAllKey);
  }
}
