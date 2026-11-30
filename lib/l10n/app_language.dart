import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'translations.dart';

/// Languages the app speaks. Part names (e.g. "Spark plug") stay in English,
/// as mechanics and shops use them.
enum AppLanguage {
  english('en', 'English'),
  filipino('fil', 'Filipino'),
  cebuano('ceb', 'Cebuano (Bisaya)');

  const AppLanguage(this.code, this.label);

  final String code;

  /// The language's own name, shown in the picker.
  final String label;
}

/// The chosen language, remembered on the phone.
class LanguageController extends ChangeNotifier {
  static const _prefsKey = 'app_language';

  AppLanguage _language = AppLanguage.english;
  AppLanguage get language => _language;

  /// Reads the saved choice. Called once from `main()`.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsKey);
      final saved = AppLanguage.values.where((l) => l.code == code).firstOrNull;
      if (saved != null && saved != _language) {
        _language = saved;
        notifyListeners();
      }
    } catch (_) {
      // Stays in English.
    }
  }

  Future<void> choose(AppLanguage language) async {
    if (language == _language) return;
    _language = language;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, language.code);
    } catch (_) {
      // Used for this session only.
    }
  }

  /// [english] in the chosen language, with `{name}` placeholders filled
  /// from [args]. Falls back to English when there is no translation.
  String translate(String english, [Map<String, Object?> args = const {}]) {
    var text = english;
    if (_language != AppLanguage.english) {
      text = translations[english]?[_language.code] ?? english;
    }
    for (final entry in args.entries) {
      text = text.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return text;
  }
}

/// The app-wide language.
final appLanguage = LanguageController();

/// Shorthand for [LanguageController.translate] on [appLanguage].
///
/// Widgets that use it should sit under [LanguageScope] (the whole app does)
/// and call `LanguageScope.watch(context)` so they rebuild on a change;
/// [AppText] does this already.
String tr(String english, [Map<String, Object?> args = const {}]) =>
    appLanguage.translate(english, args);

/// Rebuilds every screen below it when the language changes, so all texts
/// (including hints, tooltips and labels passed as plain strings) switch at
/// once. Open pages and typed text are kept.
class LanguageScope extends StatefulWidget {
  const LanguageScope({required this.child, super.key});

  final Widget child;

  /// Makes [context] rebuild when the language changes.
  static void watch(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<_LanguageMarker>();
  }

  @override
  State<LanguageScope> createState() => _LanguageScopeState();
}

class _LanguageScopeState extends State<LanguageScope> {
  @override
  void initState() {
    super.initState();
    appLanguage.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    appLanguage.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;
    // Like a hot reload: every widget builds again with the new words.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) =>
      _LanguageMarker(language: appLanguage.language, child: widget.child);
}

class _LanguageMarker extends InheritedWidget {
  const _LanguageMarker({required this.language, required super.child});

  final AppLanguage language;

  @override
  bool updateShouldNotify(_LanguageMarker oldWidget) =>
      language != oldWidget.language;
}
