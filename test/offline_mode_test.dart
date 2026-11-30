import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/connectivity.dart';
import 'package:flutter_application_1/data/shop_store.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/chat_pages.dart';
import 'package:flutter_application_1/screens/identify_page.dart';
import 'package:flutter_application_1/screens/search_page.dart';
import 'package:flutter_application_1/screens/shop_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_owner_auth.dart';

const _owner = 'offline@motoscan.test';

Future<ShopStore> _storeWithItem() async {
  final store = ShopStore(ownerAuth: FakeOwnerAuth());
  await store.createOwner(
    name: 'Owner',
    email: _owner,
    password: 'temporary123',
  );
  await store.saveShop(
    ownerEmail: _owner,
    name: 'Online Parts Shop',
    location: 'Cebu City',
    description: '',
  );
  await store.addProduct(
    ownerEmail: _owner,
    name: 'Ceramic brake pad',
    price: 750,
    quantity: 4,
  );
  addTearDown(store.dispose);
  return store;
}

void _goOffline() {
  connectivity.setOnline(false);
  addTearDown(() => connectivity.setOnline(true));
}

void main() {
  group('Connectivity', () {
    test('a failed check switches to offline and a good one back', () async {
      var reachable = false;
      final watcher = Connectivity(probe: () async => reachable);
      addTearDown(watcher.dispose);
      var changes = 0;
      watcher.addListener(() => changes++);

      expect(watcher.isOnline, isTrue);
      expect(await watcher.check(), isFalse);
      expect(watcher.isOnline, isFalse);

      reachable = true;
      expect(await watcher.check(), isTrue);
      expect(watcher.hasInternet, isTrue);
      watcher.finishReconnecting();
      expect(watcher.isOnline, isTrue);
      expect(changes, 3);
    });

    test('coming back online waits for the shop before online mode', () async {
      var reachable = false;
      final watcher = Connectivity(probe: () async => reachable);
      addTearDown(watcher.dispose);
      await watcher.check();

      reachable = true;
      await watcher.check();
      expect(watcher.hasInternet, isTrue);
      expect(watcher.isReconnecting, isTrue);
      expect(watcher.isOnline, isFalse);

      watcher.finishReconnecting();
      expect(watcher.isReconnecting, isFalse);
      expect(watcher.isOnline, isTrue);
    });

    test('a probe that throws counts as offline', () async {
      final watcher = Connectivity(probe: () => throw StateError('no route'));
      addTearDown(watcher.dispose);
      expect(await watcher.check(), isFalse);
      expect(watcher.isOnline, isFalse);
    });
  });

  testWidgets('offline mode hides the Shop tab; going online shows a loading '
      'step, then the Shop', (tester) async {
    _goOffline();
    await tester.pumpWidget(const MotoScanApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('offline-banner')), findsOneWidget);
    expect(find.text('Shop'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);

    // Internet comes back: "Back online · Loading the shop…" first.
    connectivity.setOnline(true, reconnect: true);
    await tester.pump();
    expect(find.byKey(const ValueKey('reconnecting-banner')), findsOneWidget);
    expect(find.byKey(const ValueKey('offline-banner')), findsNothing);
    expect(find.text('Shop'), findsNothing);

    // Once the shop has refreshed, online mode turns on.
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reconnecting-banner')), findsNothing);
    expect(connectivity.isOnline, isTrue);
    expect(find.text('Shop'), findsOneWidget);
  });

  testWidgets('going offline while on the Shop tab returns to Home', (
    tester,
  ) async {
    addTearDown(() => connectivity.setOnline(true));
    await tester.pumpWidget(const MotoScanApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('MotoScan Shop'), findsOneWidget);

    connectivity.setOnline(false);
    await tester.pumpAndSettle();
    expect(find.text('Shop'), findsNothing);
    expect(find.text('Browse parts'), findsOneWidget);
  });

  testWidgets('offline: Home still works and shows the offline bar', (
    tester,
  ) async {
    _goOffline();
    await tester.pumpWidget(const MotoScanApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('offline-banner')), findsOneWidget);
    expect(find.text('Browse parts'), findsOneWidget);

    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('offline-banner')), findsNothing);
  });

  testWidgets('offline: the shop says it needs internet, then comes back', (
    tester,
  ) async {
    final store = await _storeWithItem();
    _goOffline();
    await tester.pumpWidget(MaterialApp(home: ShopPage(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('The shop needs internet'), findsOneWidget);
    expect(find.byKey(const ValueKey('offline-try-again')), findsOneWidget);
    expect(find.text('Ceramic brake pad'), findsNothing);

    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.text('The shop needs internet'), findsNothing);
    expect(find.byKey(const ValueKey('shop-content')), findsOneWidget);
  });

  testWidgets('offline: search still finds parts but hides shop listings', (
    tester,
  ) async {
    final store = await _storeWithItem();
    _goOffline();
    await tester.pumpWidget(MaterialApp(home: SearchPage(shopStore: store)));
    await tester.enterText(find.byType(TextField), 'ceramic');
    await tester.pumpAndSettle();

    // Online-only parts are hidden, not shown as errors.
    expect(find.text('Shop listings'), findsNothing);
    expect(find.byKey(const ValueKey('search-no-shop-items')), findsNothing);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsNothing);

    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.text('Shop listings'), findsOneWidget);
  });

  testWidgets('offline: scan explains AI needs internet and offers search', (
    tester,
  ) async {
    _goOffline();
    var searched = false;
    await tester.pumpWidget(
      MaterialApp(home: IdentifyPage(onSearchParts: () => searched = true)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('scan-offline-note')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('scan-offline-search')));
    expect(searched, isTrue);
  });

  testWidgets('offline: messages say they need internet', (tester) async {
    _goOffline();
    await tester.pumpWidget(const MaterialApp(home: ChatInboxPage()));
    await tester.pumpAndSettle();
    expect(find.text('Messages need internet'), findsOneWidget);
  });
}
