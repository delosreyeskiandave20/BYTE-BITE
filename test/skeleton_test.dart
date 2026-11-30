import 'package:flutter/material.dart';
import 'package:flutter_application_1/widgets/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget skeleton) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: skeleton)));
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final (name, skeleton) in [
    ('list', const SkeletonList()),
    ('round list', const SkeletonList(roundLeading: true, card: false)),
    ('lines', const SkeletonLines()),
    ('shop page', const SkeletonShopPage()),
    ('chat', const SkeletonChat()),
    ('catalog', const SkeletonCatalog()),
    ('result rows', const SingleChildScrollView(child: SkeletonResultRows())),
    ('dashboard', const SkeletonDashboard()),
  ]) {
    testWidgets('$name skeleton lays out without errors and shimmers', (
      tester,
    ) async {
      await show(tester, skeleton);
      expect(tester.takeException(), isNull);
      expect(find.byType(SkeletonBox), findsWidgets);
      expect(find.byType(ShaderMask), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  }
}
