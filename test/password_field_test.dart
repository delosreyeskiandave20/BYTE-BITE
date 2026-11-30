import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/auth_page.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpSignIn(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MotoScanAuthPage(onLogin: (_, _) async {}),
      ),
    );
    await tester.pumpAndSettle();
  }

  EditableText passwordText(WidgetTester tester) => tester.widget<EditableText>(
    find.descendant(
      of: find.ancestor(
        of: find.byKey(const ValueKey('toggle-password')),
        matching: find.byType(TextField),
      ),
      matching: find.byType(EditableText),
    ),
  );

  testWidgets('hidden password shows a crossed eye; tapping reveals it', (
    tester,
  ) async {
    await pumpSignIn(tester);
    final eye = find.byKey(const ValueKey('toggle-password'));

    expect(passwordText(tester).obscureText, isTrue);
    expect(
      find.descendant(
        of: eye,
        matching: find.byIcon(Icons.visibility_off_outlined),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);
    // No pop-up tooltip that could be cut off at the screen edge.
    expect(
      find.descendant(of: eye, matching: find.byType(Tooltip)),
      findsNothing,
    );

    await tester.tap(eye);
    await tester.pumpAndSettle();
    expect(passwordText(tester).obscureText, isFalse);
    expect(
      find.descendant(
        of: eye,
        matching: find.byIcon(Icons.visibility_outlined),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
  });

  testWidgets('the eye button sits inside the password field', (tester) async {
    await pumpSignIn(tester);
    final field = tester.getRect(
      find.ancestor(
        of: find.byKey(const ValueKey('toggle-password')),
        matching: find.byType(InputDecorator),
      ),
    );
    final button = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('toggle-password')),
        matching: find.byType(IconButton),
      ),
    );
    expect(button.right, lessThanOrEqualTo(field.right - 4));
    expect(button.top, greaterThanOrEqualTo(field.top));
    expect(button.bottom, lessThanOrEqualTo(field.bottom));
  });
}
