import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../utils/toast_helper.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/share_app_helper.dart';

class AboutAppPage extends StatefulWidget {
  const AboutAppPage({super.key});

  @override
  State<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends State<AboutAppPage> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        final buildNumber = info.buildNumber.trim();
        _version = buildNumber.isNotEmpty
            ? info.version
            : info.version;
      });
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      final ok = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) {
        ToastHelper.showError(
          context,
          AppLocalizations.of(context)!.msgUrlLaunchFailed(url),
        );
      }
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          AppLocalizations.of(context)!.msgUrlLaunchFailed(url),
        );
      }
    }
  }

  Future<void> _checkUpdate() async {
    // Simulate update check
    ToastHelper.show(context, AppLocalizations.of(context)!.msgCheckingUpdate);

    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.backgroundWhite,
          title: Text(AppLocalizations.of(context)!.dialogCheckUpdateTitle),
          content: Text(AppLocalizations.of(context)!.msgAppIsLatest),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.btnConfirm),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = AppLocalizations.of(context)!.appTitle;
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context)!.appBarTitleAbout,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 40),
          // Logo
          Center(
            child: Image.asset(
              'assets/icon/launcher_mini.png',
              width: 100,
              height: 100,
            ),
          ),
          const SizedBox(height: 16),
          // App Name
          Text(
            displayName,
            style: AppText.sectionTitle.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 8),
          // Version
          Text(
            _version.isNotEmpty ? 'Version $_version' : 'Version --',
            style: AppText.body.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 40),

          // Menu Items
          Expanded(
            child: ListView(
              children: [
                _buildMenuItem(
                  title: AppLocalizations.of(context)!.menuCheckUpdate,
                  onTap: _checkUpdate,
                ),
                _buildDivider(),
                _buildMenuItem(
                  title: AppLocalizations.of(context)!.menuShareApp,
                  onTap: () => ShareAppHelper.share(
                    AppLocalizations.of(context)!.msgShareApp,
                  ),
                ),
                _buildDivider(),
                _buildMenuItem(
                  title: AppLocalizations.of(context)!.menuTerms,
                  onTap: () => _launchUrl(
                      'https://easysalary.app/terms/'),
                ),
                _buildDivider(),
                _buildMenuItem(
                  title: AppLocalizations.of(context)!.menuPrivacy,
                  onTap: () => _launchUrl(
                      'https://easysalary.app/privacy/'),
                ),
                _buildDivider(),
                _buildMenuItem(
                  title: AppLocalizations.of(context)!.menuContact,
                  subtitle: 'easysalary03@gmail.com',
                  onTap: () {
                    final emailLaunchUri = Uri(
                      scheme: 'mailto',
                      path: 'easysalary03@gmail.com',
                      queryParameters: {'subject': 'App Feedback'},
                    );
                    _launchUrl(emailLaunchUri.toString());
                  },
                ),
              ],
            ),
          ),

          // Copyright
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              'Copyright © ${DateTime.now().year} EasySalary. All rights reserved.',
              style: AppText.caption.copyWith(color: Colors.grey[500]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      title: Text(
        title,
        style: AppText.listTitle,
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: AppText.caption.copyWith(color: AppColors.textTertiary),
            )
          : null,
      trailing: const Icon(
        Icons.chevron_right,
        color: Color(0xFF9CA3AF),
        size: 20,
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 0.5,
      indent: 20,
      endIndent: 0,
      color: AppColors.divider,
    );
  }
}
