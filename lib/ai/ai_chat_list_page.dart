import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../utils/app_colors.dart';
import 'ai_assistant_sheet.dart';
import 'ai_chat_store.dart';

/// Local AI conversation list — reopen to continue chatting.
class AiChatListPage extends StatefulWidget {
  const AiChatListPage({super.key, this.onDataChanged});

  final VoidCallback? onDataChanged;

  @override
  State<AiChatListPage> createState() => _AiChatListPageState();
}

class _AiChatListPageState extends State<AiChatListPage> {
  List<AiConversation> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final list = await AiChatStore.listConversations();
    if (!mounted) return;
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  Future<void> _newChat() async {
    if (!mounted) return;
    await AiAssistantSheet.show(
      context,
      onDataChanged: widget.onDataChanged,
      openedFromList: true,
    );
    await _reload();
  }

  Future<void> _open(AiConversation convo) async {
    await AiChatStore.setActiveId(convo.id);
    if (!mounted) return;
    await AiAssistantSheet.show(
      context,
      onDataChanged: widget.onDataChanged,
      conversationId: convo.id,
      openedFromList: true,
    );
    await _reload();
  }

  Future<void> _confirmDelete(AiConversation convo) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiChatDeleteTitle),
        content: Text(l10n.aiChatDeleteContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.btnDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AiChatStore.delete(convo.id);
    await _reload();
  }

  String _subtitle(AiConversation c, AppLocalizations l10n) {
    final dt = DateTime.fromMillisecondsSinceEpoch(c.updatedAtMs);
    final when = DateFormat.yMMMd().add_Hm().format(dt);
    final count = c.messageCount;
    return '$when · ${l10n.aiChatMessageCount(count)}';
  }

  String _title(AiConversation c, AppLocalizations l10n) {
    final t = c.title.trim();
    if (t.isNotEmpty) return t;
    return l10n.aiChatUntitled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(l10n.aiChatHistory),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newChat,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(l10n.aiChatNew),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : _items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      l10n.aiChatEmpty,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 88),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final c = _items[index];
                    return Dismissible(
                      key: ValueKey(c.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.redAccent,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (_) async {
                        await _confirmDelete(c);
                        return false;
                      },
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFEEF2FF),
                          child: Icon(
                            Icons.auto_awesome,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          _title(c, l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          _subtitle(c, l10n),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: AppColors.textTertiary,
                        ),
                        onTap: () => _open(c),
                        onLongPress: () => _confirmDelete(c),
                      ),
                    );
                  },
                ),
    );
  }
}
