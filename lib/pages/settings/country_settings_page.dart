import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../utils/country_provider.dart';
import '../../utils/language_provider.dart';

// class CountrySettingsPage extends StatefulWidget {
//   const CountrySettingsPage({super.key});
//
//   @override
//   State<CountrySettingsPage> createState() => _CountrySettingsPageState();
// }
//
// class _CountrySettingsPageState extends State<CountrySettingsPage> {
//   AppCountry? _currentCountry;
//
//   @override
//   void initState() {
//     super.initState();
//     _currentCountry = CountryProvider.instance.country;
//   }
//
//   void _handleCountryChanged(AppCountry? country) async {
//     setState(() {
//       _currentCountry = country;
//     });
//     await CountryProvider.instance.setCountry(country);
//     // 当国家改变时，如果用户没有手动设置语言，自动更新语言
//     await LanguageProvider.instance.updateLanguageByCountry();
//     Future.delayed(const Duration(milliseconds: 100), () {
//       if (mounted) Navigator.pop(context);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalizations.of(context)!;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(l10n.appBarTitleCountry),
//         centerTitle: true,
//       ),
//       body: ListView(
//         children: [
//           _buildCountryItem(
//             title: '台湾',
//             country: AppCountry.taiwan,
//             isSelected: _currentCountry == AppCountry.taiwan,
//           ),
//           const Divider(height: 1),
//           _buildCountryItem(
//             title: '香港',
//             country: AppCountry.hongkong,
//             isSelected: _currentCountry == AppCountry.hongkong,
//           ),
//           const Divider(height: 1),
//           _buildCountryItem(
//             title: '日本',
//             country: AppCountry.japan,
//             isSelected: _currentCountry == AppCountry.japan,
//           ),
//           const Divider(height: 1),
//           _buildCountryItem(
//             title: '韩国',
//             country: AppCountry.korea,
//             isSelected: _currentCountry == AppCountry.korea,
//           ),
//           const Divider(height: 1),
//           _buildCountryItem(
//             title: '其他国家',
//             country: AppCountry.other,
//             isSelected: _currentCountry == AppCountry.other,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCountryItem({
//     required String title,
//     required AppCountry country,
//     required bool isSelected,
//   }) {
//     return ListTile(
//       title: Text(
//         title,
//         style: TextStyle(
//           color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
//           fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//         ),
//       ),
//       trailing: isSelected
//           ? Icon(Icons.check, color: Theme.of(context).primaryColor)
//           : null,
//       onTap: () {
//         _handleCountryChanged(country);
//       },
//     );
//   }
// }
