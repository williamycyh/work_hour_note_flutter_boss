import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/shift_reminder_config.dart';
import '../../utils/shift_reminder_scheduler.dart';
import '../../utils/shift_store.dart';
import 'shift_management_page.dart';
import 'shift_reminder_detail_page.dart';

class ShiftReminderSettingsPage extends StatefulWidget {
  const ShiftReminderSettingsPage({super.key});

  @override
  State<ShiftReminderSettingsPage> createState() =>
      _ShiftReminderSettingsPageState();
}

class _ShiftReminderSettingsPageState extends State<ShiftReminderSettingsPage> {
  ShiftConfig? _shiftConfig;
  Map<String, ShiftReminderSetting> _settings = {};
  bool _loading = true;
  bool _activatedOnce = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void activate() {
    super.activate();
    if (_activatedOnce) {
      _load();
    }
    _activatedOnce = true;
  }

  Future<void> _load() async {
    final shiftConfig = await ShiftStore.load(context);
    final settings = await ShiftReminderConfig.loadAll();
    if (!mounted) return;
    setState(() {
      _shiftConfig = shiftConfig;
      _settings = settings;
      _loading = false;
    });
  }

  List<String> _visibleShiftIds() {
    if (_shiftConfig == null) return [];
    return ShiftStore.enabledIdsInOrder(_shiftConfig!);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            l10n.shiftReminderSettingsTitle,
            style: AppText.pageTitle.copyWith(color: Colors.white),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: Column(
          children: [
            const Divider(height: 1, thickness: 1, color: AppColors.dividerNav),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      key: ValueKey(
                        _visibleShiftIds().join('|'),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      children: [
                        Container(
                          color: Colors.white,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            leading: const Icon(
                              Icons.calendar_view_week_outlined,
                              color: AppColors.primary,
                              size: 28,
                            ),
                            title: Text(
                              l10n.shiftManagementTitle,
                              style: AppText.listTitle,
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: Colors.black,
                              size: 28,
                            ),
                            onTap: () async {
                              await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ShiftManagementPage(),
                                ),
                              );
                              await _load();
                              await ShiftReminderScheduler.reschedule(context);
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                          child: Text(
                            l10n.shiftReminderSettingsHint,
                            style: AppText.bodySecondary.copyWith(
                              color: const Color(0xFF888888),
                              height: 1.4,
                            ),
                          ),
                        ),
                        ..._visibleShiftIds().map((shiftId) {
                          final name = ShiftStore.labelForId(
                            l10n,
                            _shiftConfig!,
                            shiftId,
                          );
                          final setting = _settings[shiftId];
                          final summary = ShiftReminderConfig.summaryLabel(
                            l10n,
                            setting,
                          );
                          final color = ShiftStore.colorForId(
                            _shiftConfig!,
                            shiftId,
                          );
                          final isRest = shiftId == ShiftStore.idRest;

                          return Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 4,
                                ),
                                leading: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                title: Text(
                                  name,
                                  style: AppText.listTitle,
                                ),
                                subtitle: Text(
                                  isRest
                                      ? l10n.shiftReminderRestHint
                                      : summary,
                                  style: AppText.bodySecondary.copyWith(
                                    color: const Color(0xFF888888),
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  color: Colors.black,
                                  size: 28,
                                ),
                                onTap: isRest
                                    ? null
                                    : () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                ShiftReminderDetailPage(
                                              shiftId: shiftId,
                                              shiftName: name,
                                            ),
                                          ),
                                        );
                                        await _load();
                                      },
                              ),
                              const Divider(
                                height: 1,
                                thickness: 0.5,
                                indent: 20,
                                endIndent: 0,
                                color: Color(0xFFEEEEEE),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
