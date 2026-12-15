import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../utils/language_provider.dart';
import '../../utils/language_display_names.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';

class LanguageSettingsPage extends StatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage> {
  late Locale _currentLocale;

  @override
  void initState() {
    super.initState();
    _currentLocale = LanguageProvider.instance.locale;
  }

  void _handleLanguageChanged(Locale locale) {
    setState(() {
      _currentLocale = locale;
    });
    LanguageProvider.instance.setLanguage(locale);
    // Give it a moment to update before popping, though not strictly necessary
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.appBarTitleLanguage,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.dividerNav,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                _buildSection([
                  for (var i = 0; i < LanguageDisplayNames.options.length; i++) ...[
                    if (i > 0) _buildDivider(),
                    _buildLanguageItem(
                      title: LanguageDisplayNames.options[i].displayName,
                      locale: LanguageDisplayNames.options[i].locale,
                      isSelected:
                          LanguageDisplayNames.options[i].matches(_currentLocale),
                    ),
                  ],
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageItem({
    required String title,
    required Locale locale,
    required bool isSelected,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      title: Text(
        title,
        style: AppText.listTitle.copyWith(
          color: isSelected ? AppColors.primary : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.primary, size: 28)
          : null,
      onTap: () {
        _handleLanguageChanged(locale);
      },
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 0.5,
      indent: 20,
      endIndent: 0,
      color: Color(0xFFEEEEEE),
    );
  }
}
