import 'package:flutter/material.dart';

import 'ai_assistant_sheet.dart';
import 'ai_chat_list_page.dart';
import 'ai_chat_store.dart';

/// Floating pet icon clinging to the left or right screen edge.
/// Tap: continue active / last chat. Long-press: conversation list.
/// Drag: move vertically; release snaps to the nearer horizontal edge.
class AiEdgeEntry extends StatefulWidget {
  const AiEdgeEntry({
    super.key,
    this.onDataChanged,
  });

  /// Called when AI saved/updated a work record (refresh home list).
  final VoidCallback? onDataChanged;

  @override
  State<AiEdgeEntry> createState() => _AiEdgeEntryState();
}

class _AiEdgeEntryState extends State<AiEdgeEntry> {
  static const _iconSize = 64.0;
  static const _hitW = 68.0;
  static const _hitH = 72.0;

  double? _top;
  /// `true` = stick to right edge; `false` = left edge.
  bool _alignRight = true;
  /// Non-null while the user is dragging (free X).
  double? _dragLeft;

  Future<void> _openChat() async {
    final activeId = await AiChatStore.getActiveId();
    if (!mounted) return;
    await AiAssistantSheet.show(
      context,
      onDataChanged: widget.onDataChanged,
      conversationId: activeId,
    );
  }

  void _openList() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AiChatListPage(onDataChanged: widget.onDataChanged),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final minTop = padding.top + 80;
    final maxTop = size.height - padding.bottom - 140;
    final top = (_top ?? size.height * 0.58).clamp(minTop, maxTop);
    final minLeft = padding.left;
    final maxLeft = size.width - padding.right - _hitW;

    final dragging = _dragLeft != null;
    final left = dragging
        ? _dragLeft!.clamp(minLeft, maxLeft)
        : (_alignRight ? null : minLeft);
    final right = dragging ? null : (_alignRight ? 0.0 : null);

    return Positioned(
      left: left,
      right: right,
      top: top,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _top = (top + details.delta.dy).clamp(minTop, maxTop);
            final currentLeft = _dragLeft ??
                (_alignRight ? maxLeft : minLeft);
            _dragLeft =
                (currentLeft + details.delta.dx).clamp(minLeft, maxLeft);
          });
        },
        onPanEnd: (_) {
          setState(() {
            final x = _dragLeft ?? (_alignRight ? maxLeft : minLeft);
            _alignRight = (x + _hitW / 2) >= size.width / 2;
            _dragLeft = null;
          });
        },
        onPanCancel: () {
          setState(() => _dragLeft = null);
        },
        onTap: _openChat,
        onLongPress: _openList,
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: _hitW,
            height: _hitH,
            child: Align(
              alignment:
                  _alignRight ? Alignment.centerRight : Alignment.centerLeft,
              child: Image.asset(
                'assets/icon/ai_icon.png',
                width: _iconSize,
                height: _iconSize,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
