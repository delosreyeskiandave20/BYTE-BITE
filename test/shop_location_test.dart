import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/pin_address.dart';
import 'package:flutter_application_1/data/saved_shop.dart';
import 'package:flutter_application_1/data/shop_address.dart';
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

/// The address found at any pin in these tests.
Future<PinAddress> _foundAddress(LatLng _) async => const PinAddress.found(
  ShopAddress(barangay: 'Poblacion I', city: 'Oroquieta City'),
);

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
          lookUpAddress: _foundAddress,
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

  testWidgets('dragging the map does not move a found pin', (tester) async {
    PickedShopLocation? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<PickedShopLocation>(
                    MaterialPageRoute(
                      builder: (_) => ShopLocationPicker(
                        locate: () async => _shopSpot,
                        lookUpAddress: _foundAddress,
                      ),
                    ),
                  );
                },
                child: const Text('Open picker'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-map-pin')), findsOneWidget);

    // Drag the map far away: the pin stays on the shop's spot.
    await tester.drag(
      find.byKey(const ValueKey('shop-location-picker')),
      const Offset(-250, 180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('save-shop-location')));
    await tester.pumpAndSettle();
    expect(saved!.point, _shopSpot);
  });

  testWidgets('without GPS the seller taps the map to place the pin', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ShopLocationPicker(
          lookUpAddress: _foundAddress,
          locate: () async => throw const LocationException(
            'Could not find your location. Move the map to your shop instead.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-map-pin')), findsNothing);
    FilledButton save() =>
        tester.widget(find.byKey(const ValueKey('save-shop-location')));
    expect(save().onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('shop-location-picker')));
    // The map waits briefly to tell a tap from a double-tap.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-map-pin')), findsOneWidget);
    expect(save().onPressed, isNotNull);
  });

  testWidgets(
    'shop maps open at the sharpest street zoom, centred on the pin',
    (tester) async {
      final controller = MapController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShopPinMap(
              point: _shopSpot,
              controller: ShopMapController(osm: controller),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.camera.zoom, ShopMaps.shopZoom);
      expect(
        controller.camera.center.latitude,
        closeTo(_shopSpot.latitude, 1e-6),
      );
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      // No satellite switch any more.
      expect(find.text('Satellite'), findsNothing);

      // Zooming in further than the sharp street map is not allowed.
      controller.move(_shopSpot, 21);
      await tester.pumpAndSettle();
      expect(controller.camera.zoom, lessThanOrEqualTo(ShopMaps.maxZoom));
    },
  );
}
