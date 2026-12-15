import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../db/pref_helper.dart';
import '../utils/work_system_title_helper.dart';
import '../utils/work_system_constants.dart';
import '../utils/app_colors.dart';
import '../utils/toast_helper.dart';
import '../region/region_factory.dart';
import 'work_system_info_card.dart';

Future<void> showSwitchWorkSystemDialog(BuildContext parentContext) {
  final size = MediaQuery.sizeOf(parentContext);
  final dialogW = math.min(560.0, size.width - 40);
  final maxH = math.min(size.height * 0.88, size.height - 48);

  return showDialog<void>(
    context: parentContext,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: dialogW, maxHeight: maxH),
          child: SingleChildScrollView(
            child: _SwitchWorkSystemDialogBody(parentContext: parentContext),
          ),
        ),
      );
    },
  );
}

class _SwitchWorkSystemDialogBody extends StatefulWidget {
  const _SwitchWorkSystemDialogBody({required this.parentContext});

  final BuildContext parentContext;

  @override
  State<_SwitchWorkSystemDialogBody> createState() =>
      _SwitchWorkSystemDialogBodyState();
}

class _SwitchWorkSystemDialogBodyState
    extends State<_SwitchWorkSystemDialogBody> {
  final PrefHelper _prefHelper = PrefHelper();
  int _selectedIndex = WorkSystemConstants.monthlySalaryOvertimeOnly;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentSystem();
  }

  Future<void> _loadCurrentSystem() async {
    final type = await _prefHelper.getWorkSystemType();
    if (mounted) {
      setState(() {
        _selectedIndex = type;
        _isLoading = false;
      });
    }
  }

  void _confirmSelection(int systemType, String title) {
    if (_selectedIndex == systemType) return;

    showDialog(
      context: context,
      builder: (confirmContext) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          AppLocalizations.of(context)!.dialogSwitchSystemTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.msgSwitchSystemConfirm(title),
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(confirmContext),
            child: Text(
              AppLocalizations.of(context)!.btnCancel,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _prefHelper.setWorkSystemType(systemType);
              if (!mounted) return;
              setState(() {
                _selectedIndex = systemType;
              });
              Navigator.pop(confirmContext);
              Navigator.pop(context);
              if (widget.parentContext.mounted) {
                ToastHelper.showSuccess(
                  widget.parentContext,
                  AppLocalizations.of(widget.parentContext)!
                      .msgSwitchSuccess(title),
                );
              }
            },
            child: Text(
              AppLocalizations.of(context)!.btnConfirm,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 4, 4),
          child: Row(
            children: [
              const SizedBox(width: 40),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.appBarTitleSwitchWorkSystem,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Builder(
              builder: (context) {
                final supportedTypes =
                    RegionFactory.current.supportedWorkSystemTypes;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < supportedTypes.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      _buildOptionCard(
                        systemType: supportedTypes[i],
                        title: WorkSystemTitleHelper.getFullTitle(
                          context,
                          supportedTypes[i],
                        ),
                        formula: WorkSystemTitleHelper.getFormula(
                          context,
                          supportedTypes[i],
                        ),
                        description: WorkSystemTitleHelper.getDescription(
                          context,
                          supportedTypes[i],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildOptionCard({
    required int systemType,
    required String title,
    required String formula,
    required String description,
  }) {
    final isSelected = _selectedIndex == systemType;
    return WorkSystemInfoCard(
      title: title,
      formula: formula,
      description: description,
      selected: isSelected,
      onTap: () => _confirmSelection(systemType, title),
    );
  }
}
