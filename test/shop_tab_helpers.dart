import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Shop tab lists one shop at a time; tap that shop's "Visit a shop"
/// chip to show it. Does nothing when only one shop is listed (no chips).
Future<void> pickShopOnTab(WidgetTester tester, String shopId) async {
  final chip = find.byKey(ValueKey('visit-shop-$shopId'));
  if (chip.evaluate().isEmpty) return;
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}
