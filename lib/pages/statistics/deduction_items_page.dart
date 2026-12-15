import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../widgets/money_amount_text_field.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/toast_helper.dart';
import '../../db/pref_helper.dart';
import '../../utils/constants.dart';
import '../../utils/app_colors.dart';

class DeductionItemsPage extends StatefulWidget {
  const DeductionItemsPage({super.key});

  @override
  State<DeductionItemsPage> createState() => _DeductionItemsPageState();
}

class _DeductionItemsPageState extends State<DeductionItemsPage> {
  // 所有的扣款项列表，包含选中状态
  List<Map<String, dynamic>> _allItems = [];
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoading) _loadItems();
  }

  Future<void> _loadItems() async {
    final l10n = AppLocalizations.of(context)!;
    final items = await PrefHelper().getAllDeductionItems(
      leaveDeductionNames: Constants.leaveTypeNames(l10n),
    );
    setState(() {
      _allItems = items;
      _isLoading = false;
    });
  }

  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(AppLocalizations.of(context)!.dialogConfirmSaveTitle),
        content: Text(AppLocalizations.of(context)!.msgConfirmSaveDeduction),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.btnCancel)),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await PrefHelper().saveAllDeductionItems(_allItems);
              if (mounted) {
                Navigator.pop(context, true);
              }
            },
            child: Text(AppLocalizations.of(context)!.btnConfirm),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(AppLocalizations.of(context)!.dialogDeleteTitle),
        content: Text(AppLocalizations.of(context)!
            .dialogDeleteContentDeductionItem(item['name'])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.btnCancel)),
          TextButton(
            onPressed: () {
              setState(() {
                _allItems.removeWhere((e) => e['name'] == item['name']);
              });
              Navigator.pop(context); // 关闭确认弹窗
              Navigator.pop(context); // 关闭编辑弹窗
            },
            child: Text(AppLocalizations.of(context)!.btnDelete,
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(int index) {
    final item = _allItems[index];
    String name = item['name'] ?? '';
    final rawAmount =
        NumberFormatHelper.parseAmountInput(item['amount']?.toString());
    final amountController = TextEditingController(
      text: rawAmount != null && rawAmount > 0
          ? NumberFormatHelper.formatAmountDisplayField(rawAmount)
          : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(AppLocalizations.of(context)!.dialogEditTitle(name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.labelItemName,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(name,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            MoneyAmountTextField(
              controller: amountController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.labelDeductionAmount,
                border: const OutlineInputBorder(),
                suffixText: AppLocalizations.of(context)!.suffixYuan,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showDeleteConfirmDialog(item),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: Text(AppLocalizations.of(context)!.btnDeleteItem,
                    style: const TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.btnCancel)),
          TextButton(
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              final text = amountController.text.trim();
              if (text.isNotEmpty &&
                  NumberFormatHelper.parseAmountInput(text) == null) {
                ToastHelper.showWarning(
                  context,
                  AppLocalizations.of(context)!.msgInputValidAmount,
                );
                return;
              }
              setState(() {
                _allItems[index]['amount'] =
                    NumberFormatHelper.serializeAmountInput(text);
              });
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context)!.btnConfirm),
          ),
        ],
      ),
    );
  }

  void _showAddCustomDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(AppLocalizations.of(context)!.dialogTitleAddCustomItem),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.labelItemName,
                  hintText: AppLocalizations.of(context)!.hintEnterItemName),
            ),
            const SizedBox(height: 16),
            MoneyAmountTextField(
              controller: amountController,
              decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.labelDeductionAmount,
                  hintText: AppLocalizations.of(context)!.hintEnterAmount),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.btnCancel)),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              FocusManager.instance.primaryFocus?.unfocus();
              final text = amountController.text.trim();
              if (text.isNotEmpty &&
                  NumberFormatHelper.parseAmountInput(text) == null) {
                ToastHelper.showWarning(
                  context,
                  AppLocalizations.of(context)!.msgInputValidAmount,
                );
                return;
              }
              setState(() {
                _allItems.add({
                  'name': nameController.text.trim(),
                  'amount': NumberFormatHelper.serializeAmountInput(text),
                  'selected': true, // 新增项默认选中
                });
              });
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context)!.btnConfirm),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.appBarTitleDeductionItems,
          style: const TextStyle(
              color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showAddCustomDialog,
            icon: const Icon(Icons.add, color: Color(0xFF2196F3), size: 26),
            tooltip: AppLocalizations.of(context)!.btnAddCustomItem,
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              color: Colors.white,
              child: ListView.separated(
                itemCount: _allItems.length + 1,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1, indent: 16),
                itemBuilder: (context, index) {
                  if (index == _allItems.length) {
                    final l10n = AppLocalizations.of(context)!;
                    return InkWell(
                      onTap: _showAddCustomDialog,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_circle_outline,
                              color: Color(0xFF2196F3),
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.btnAddCustomItem,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF2196F3),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final item = _allItems[index];
                  final isSelected = item['selected'] == true;

                  return ListTile(
                    onTap: () {
                      setState(() {
                        _allItems[index]['selected'] = !isSelected;
                      });
                    },
                    title: Text(
                      item['name'],
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF2196F3)
                            : Colors.black87,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                        AppLocalizations.of(context)!
                            .labelAmountMoney(item['amount']),
                        style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.blue : Colors.grey)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit,
                              size: 20, color: Colors.grey),
                          onPressed: () => _showEditDialog(index),
                        ),
                        Icon(Icons.check_circle,
                            color: isSelected
                                ? const Color(0xFF2196F3)
                                : Colors.grey.shade200),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _showConfirmDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.btnSave,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
