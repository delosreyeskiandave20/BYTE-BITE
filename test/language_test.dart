import 'package:flutter/material.dart';
import 'package:flutter_application_1/l10n/app_language.dart';
import 'package:flutter_application_1/l10n/translations.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => appLanguage.choose(AppLanguage.english));

  test('every translation has Filipino and Cebuano', () {
    for (final entry in translations.entries) {
      expect(entry.value.keys, containsAll(['fil', 'ceb']), reason: entry.key);
      for (final text in entry.value.values) {
        expect(text.trim(), isNotEmpty, reason: entry.key);
      }
      // Placeholders must survive translation.
      final placeholders = RegExp(r'\{\w+\}')
          .allMatches(entry.key)
          .map((m) => m.group(0));
      for (final placeholder in placeholders) {
        for (final text in entry.value.values) {
          expect(text, contains(placeholder), reason: entry.key);
        }
      }
    }
  });

  test('tr fills placeholders and falls back to English', () async {
    expect(tr('In stock: {count}', {'count': 3}), 'In stock: 3');
    await appLanguage.choose(AppLanguage.filipino);
    expect(tr('In stock: {count}', {'count': 3}), 'May stock: 3');
    expect(tr('A text with no translation'), 'A text with no translation');
    await appLanguage.choose(AppLanguage.cebuano);
    expect(tr('In stock: {count}', {'count': 3}), 'Naay stock: 3');
  });

  test('the chosen language is remembered', () async {
    await appLanguage.choose(AppLanguage.cebuano);
    final reopened = LanguageController();
    await reopened.load();
    expect(reopened.language, AppLanguage.cebuano);
  });

  testWidgets('picking Filipino translates the screen at once', (tester) async {
    // Tall enough to show the whole menu.
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MotoScanApp());
    await tester.pumpAndSettle();
    expect(find.text('Browse parts'), findsOneWidget);

    // Language is in the menu's Settings.
    await tester.tap(find.byKey(const ValueKey('menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-language')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('language-picker')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('language-fil')));
    await tester.pumpAndSettle();

    expect(find.text('Browse parts'), findsNothing);
    expect(find.text('Tingnan ang mga piyesa'), findsOneWidget);
    // Category tiles too (the Engine tile shows its short line).
    expect(find.text('Lakas at performance'), findsOneWidget);

    // And Cebuano, from the menu that is still open.
    await tester.tap(find.byKey(const ValueKey('menu-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-ceb')));
    await tester.pumpAndSettle();
    expect(find.text('Tan-awa ang mga piyesa'), findsOneWidget);
  });
}
