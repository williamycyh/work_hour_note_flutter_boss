import 'package:flutter/material.dart';

import '../utils/number_format_helper.dart';

/// 金额输入框：聚焦时纯数字便于编辑，失焦后按 Region 格式化千分位。
class MoneyAmountTextField extends StatefulWidget {
  const MoneyAmountTextField({
    super.key,
    required this.controller,
    this.decoration,
    this.style,
    this.onChanged,
    this.autofocus = false,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.readOnly = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final InputDecoration? decoration;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;
  final bool readOnly;
  final bool enabled;

  @override
  State<MoneyAmountTextField> createState() => _MoneyAmountTextFieldState();
}

class _MoneyAmountTextFieldState extends State<MoneyAmountTextField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _applyPlainInput();
    } else {
      _applyFormattedDisplay();
      widget.onChanged?.call(widget.controller.text);
    }
  }

  void _applyPlainInput() {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return;

    final parsed = NumberFormatHelper.parseAmountInput(text);
    if (parsed == null) return;

    final plain = NumberFormatHelper.formatAmountForInput(parsed);
    if (widget.controller.text == plain) return;

    widget.controller.value = TextEditingValue(
      text: plain,
      selection: TextSelection.collapsed(offset: plain.length),
    );
  }

  void _applyFormattedDisplay() {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return;

    final parsed = NumberFormatHelper.parseAmountInput(text);
    if (parsed == null) return;

    final display = NumberFormatHelper.formatAmountDisplayField(parsed);
    if (widget.controller.text == display) return;

    widget.controller.text = display;
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      decoration: widget.decoration,
      style: widget.style,
      keyboardType: TextInputType.numberWithOptions(
        decimal: NumberFormatHelper.amountAllowsDecimal,
      ),
      inputFormatters: NumberFormatHelper.amountInputFormatters,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      textAlign: widget.textAlign,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      onTapOutside: (_) => _focusNode.unfocus(),
      onChanged: widget.onChanged,
    );
  }
}
