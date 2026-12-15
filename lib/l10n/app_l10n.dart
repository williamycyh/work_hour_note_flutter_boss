import 'app_localizations.dart';

/// Global l10n accessor for static/utility classes that have no BuildContext.
/// Updated automatically via MaterialApp's builder whenever locale changes.
/// Prefer AppLocalizations.of(context) where a context is available.
class AppL10n {
  static AppLocalizations? _instance;

  static AppLocalizations get i {
    assert(_instance != null, 'AppL10n not initialized — ensure MaterialApp builder calls AppL10n.update()');
    return _instance!;
  }

  static void update(AppLocalizations l10n) => _instance = l10n;
}
