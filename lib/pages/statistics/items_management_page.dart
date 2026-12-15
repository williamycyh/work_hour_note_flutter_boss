import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../db/database_helper.dart';
import '../../db/pref_helper.dart';
import '../../utils/constants.dart';
import '../../utils/app_colors.dart';
import '../../utils/salary_checklist_helper.dart';
import '../../utils/toast_helper.dart';

enum ItemType { deduction, allowance }

class ItemsManagementPage extends StatefulWidget {
  final ItemType type;
  final String title;

  const ItemsManagementPage({
    super.key,
    required this.type,
    required this.title,
  });

  @override
  State<ItemsManagementPage> createState() => _ItemsManagementPageState();
}

class _ItemsManagementPageState extends State<ItemsManagementPage> {
  List<Map<String, dynamic>> _allItems = [];
  bool _isLoading = true;
  Set<String> _leaveNames = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoading) _loadItems();
  }

  bool _isCustomItem(Map<String, dynamic> item) {
    final name = item['name'] as String? ?? '';
    switch (widget.type) {
      case ItemType.allowance:
        return SalaryChecklistHelper.isCustomAllowanceName(name);
      case ItemType.deduction:
        return SalaryChecklistHelper.isCustomDeductionName(
          name,
          leaveDeductionNames: _leaveNames,
        );
    }
  }

  Future<void> _loadItems() async {
    final l10n = AppLocalizations.of(context)!;
    _leaveNames = Constants.leaveTypeNames(l10n).toSet();
    List<Map<String, dynamic>> items;
    switch (widget.type) {
      case ItemType.deduction:
        items = await PrefHelper().getAllDeductionItems(
          leaveDeductionNames: Constants.leaveTypeNames(l10n),
        );
        break;
      case ItemType.allowance:
        items = await PrefHelper().getAllAllowanceItems();
        break;
    }
    setState(() {
      _allItems = items;
      _isLoading = false;
    });
  }

  Future<void> _saveItems() async {
    switch (widget.type) {
      case ItemType.deduction:
        await PrefHelper().saveAllDeductionItems(_allItems);
        break;
      case ItemType.allowance:
        await PrefHelper().saveAllAllowanceItems(_allItems);
        break;
    }
  }

  Future<void> _confirmDeleteCustom(int index) async {
    final item = _allItems[index];
    if (!_isCustomItem(item)) return;
    final name = item['name'] as String;
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.dialogDeleteTitle),
        content: Text(
          widget.type == ItemType.deduction
              ? l10n.dialogDeleteContentDeductionItem(name)
              : l10n.dialogDeleteContentAllowanceItem(name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.btnDelete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _allItems.removeAt(index);
    });
    await _saveItems();
    final itemType = widget.type == ItemType.allowance ? 0 : 1;
    await DatabaseHelper.instance.deleteAllowanceItemsByName(
      itemType: itemType,
      name: name,
    );
    if (!mounted) return;
    ToastHelper.showSuccess(context, l10n.msgItemDeleted);
  }

  void _showAddCustomDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          AppLocalizations.of(context)!.dialogAddTitle(widget.title),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.labelItemName,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                    width: 1,
                  ),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.primary,
                    width: 1.2,
                  ),
                ),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.btnCancel,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              setState(() {
                _allItems.add({
                  'name': nameController.text.trim(),
                  'amount': '0.0',
                  'selected': true,
                });
              });
              Navigator.pop(context);
            },
            child: Text(
              AppLocalizations.of(context)!.btnConfirm,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundWhite,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            )),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showAddCustomDialog,
            icon: const Icon(Icons.add, color: Colors.white, size: 26),
            tooltip: AppLocalizations.of(context)!.btnAddCustomItem,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: AppColors.backgroundWhite,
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
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.btnAddCustomItem,
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.primary,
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
                  final isCustom = _isCustomItem(item);
                  return InkWell(
                    onTap: () => setState(
                        () => _allItems[index]['selected'] = !isSelected),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item['name'],
                              style: TextStyle(
                                fontSize: 16,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isCustom)
                            IconButton(
                              tooltip:
                                  AppLocalizations.of(context)!.btnDeleteItem,
                              onPressed: () => _confirmDeleteCustom(index),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                                size: 22,
                              ),
                            ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  isSelected ? AppColors.primary : Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textTertiary,
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                        ],
                      ),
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
                onPressed: () async {
                  await _saveItems();
                  if (mounted) Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonPrimary,
                  foregroundColor: AppColors.buttonPrimaryText,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: Text(AppLocalizations.of(context)!.btnSave),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
