import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/saved_shop.dart';
import 'package:flutter_application_1/data/shop_store.dart';
import 'package:flutter_application_1/screens/shop_browse_pages.dart';
import 'package:flutter_application_1/screens/shop_owner_dashboard_page.dart';
import 'package:flutter_application_1/widgets/shop_map.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_owner_auth.dart';

const _owner = 'pin@motoscan.test';
const _shopSpot = LatLng(8.4851, 123.8048);

Future<ShopStore> _storeWithShop() async {
  final store = ShopStore(ownerAuth: FakeOwnerAuth());
  addTearDown(store.dispose);
  await store.createOwner(
    name: 'Owner',
    email: _owner,
    password: 'temporary123',
  );
  await store.saveShop(
    ownerEmail: _owner,
    name: 'Pinned Moto Parts',
    location: 'Oroquieta City',
    description: '',
  );
  await store.addProduct(
    ownerEmail: _owner,
    name: 'Brake pads',
    price: 450,
    quantity: 3,
  );
  return store;
}

void main() {
  setUp(() {
    // No map pictures are downloaded in tests.
    ShopMaps.loadTiles = false;
    SharedPreferences.setMockInitialValues({});
  });

  test('the owner sets, keeps and removes the shop location', () async {
    final store = await _storeWithShop();
    expect(store.shopForOwner(_owner)!.hasLocation, isFalse);

    await store.setShopLocation(
      ownerEmail: _owner,
      latitude: _shopSpot.latitude,
      longitude: _shopSpot.longitude,
    );
    var shop = store.shopForOwner(_owner)!;
    expect(shop.latitude, _shopSpot.latitude);
    expect(shop.longitude, _shopSpot.longitude);

    // Editing the shop details keeps the pin.
    await store.saveShop(
      ownerEmail: _owner,
      name: 'Pinned Moto Parts',
      location: 'Oroquieta City, Misamis Occidental',
      description: 'Open daily',
    );
    expect(store.shopForOwner(_owner)!.hasLocation, isTrue);

    await expectLater(
      store.setShopLocation(ownerEmail: _owner, latitude: 95, longitude: 0),
      throwsArgumentError,
    );

    await store.setShopLocation(ownerEmail: _owner);
    shop = store.shopForOwner(_owner)!;
    expect(shop.hasLocation, isFalse);
  });

  test('the saved shop keeps its location for offline use', () async {
    final store = await _storeWithShop();
    await store.setShopLocation(
      ownerEmail: _owner,
      latitude: _shopSpot.latitude,
      longitude: _shopSpot.longitude,
    );
    final saved = SavedShopStore(download: (_) async => null)..enableForTest();
    saved.remember(store.shopForOwner(_owner)!);
    await saved.pendingSave;
    final reopened = SavedShopStore();
    await reopened.start();
    expect(reopened.saved!.shop.latitude, _shopSpot.latitude);
    expect(reopened.saved!.shop.longitude, _shopSpot.longitude);
  });

  testWidgets('buyers see only the shop pin, and can open the full map', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = await _storeWithShop();
    final shop = store.shopForOwner(_owner)!;

    // No location yet: no map.
    await tester.pumpWidget(
      MaterialApp(
        home: ShopDetailPage(store: store, shopId: shop.id),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-location-card')), findsNothing);

    await store.setShopLocation(
      ownerEmail: _owner,
      latitude: _shopSpot.latitude,
      longitude: _shopSpot.longitude,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-location-card')), findsOneWidget);
    // Exactly one pin: the shop's. Nothing about the buyer.
    expect(find.byKey(const ValueKey('shop-map-pin')), findsOneWidget);
    expect(find.text('Oroquieta City'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('view-shop-map')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-map-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-map-pin')), findsOneWidget);
  });

  testWidgets('the seller pins the shop with "Use my current location"', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = await _storeWithShop();
    var asked = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: ShopOwnerDashboardPage(
          store: store,
          ownerEmail: _owner,
          onDone: () {},
          locate: () async {
            asked++;
            return _shopSpot;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final setButton = find.byKey(const ValueKey('set-shop-location'));
    await tester.ensureVisible(setButton);
    await tester.tap(setButton);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-location-picker')), findsOneWidget);

    // The phone's location is found as soon as the picker opens: no tap.
    expect(asked, 1);
    expect(find.byKey(const ValueKey('finding-location')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('save-shop-location')));
    await tester.pumpAndSettle();

    final shop = store.shopForOwner(_owner)!;
    expect(shop.latitude, closeTo(_shopSpot.latitude, 0.0001));
    expect(shop.longitude, closeTo(_shopSpot.longitude, 0.0001));
    expect(find.text('Shop location saved.'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-location-preview')), findsOneWidget);
    expect(find.text('Change location'), findsOneWidget);
  });

  testWidgets('if Location is off, the picker offers to turn it on', (
    tester,
  ) async {
    var tries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ShopLocationPicker(
          locate: () async {
            tries++;
            if (tries == 1) {
              throw const LocationException(
                'Location is off. Turn it on so the app can pin your shop.',
                LocationProblem.serviceOff,
              );
            }
            return _shopSpot;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tries, 1);
    expect(find.byKey(const ValueKey('location-error')), findsOneWidget);
    expect(find.text('Turn on Location'), findsOneWidget);

    // Coming back from Android's Location settings tries again.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(tries, 2);
    expect(find.byKey(const ValueKey('location-error')), findsNothing);
    expect(find.text('Find my location again'), findsOneWidget);
  });

  testWidgets('shop maps open about 50 meters across', (tester) async {
    for (final size in [const Size(390, 300), const Size(800, 600)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      final controller = MapController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShopPinMap(
              key: ValueKey(size),
              point: _shopSpot,
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bounds = controller.camera.visibleBounds;
      const distance = Distance();
      final across = distance(
        bounds.west == bounds.east
            ? bounds.northWest
            : LatLng(_shopSpot.latitude, bounds.west),
        LatLng(_shopSpot.latitude, bounds.east),
      );
      final tall = distance(
        LatLng(bounds.south, _shopSpot.longitude),
        LatLng(bounds.north, _shopSpot.longitude),
      );
      // The shorter side shows about 50 m; the pin is in the middle.
      final shorter = across < tall ? across : tall;
      expect(shorter, inInclusiveRange(45, 60), reason: '$size');
      expect(
        controller.camera.center.latitude,
        closeTo(_shopSpot.latitude, 1e-5),
      );
    }
    addTearDown(tester.view.reset);
  });
}
