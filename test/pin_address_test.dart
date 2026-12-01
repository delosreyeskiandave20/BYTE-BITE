import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/pin_address.dart';
import 'package:flutter_application_1/data/shop_address.dart';
import 'package:flutter_application_1/data/shop_store.dart';
import 'package:flutter_application_1/screens/shop_owner_dashboard_page.dart';
import 'package:flutter_application_1/widgets/shop_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_owner_auth.dart';

const _owner = 'pin-address@motoscan.test';
const _shopSpot = LatLng(8.4859, 123.8048);

void main() {
  setUp(() {
    ShopMaps.loadTiles = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('pinAddressFromOsm', () {
    test('matches the city and barangay to the official names', () {
      final oroquieta = pinAddressFromOsm({
        'road': 'V. Blanco Street',
        'quarter': 'Poblacion I',
        'city': 'Oroquieta',
        'state': 'Misamis Occidental',
      }).address!;
      expect(oroquieta.city, 'Oroquieta City');
      expect(oroquieta.barangay, 'Poblacion I');

      final ozamiz = pinAddressFromOsm({
        'neighbourhood': 'Mauswagon',
        'quarter': '50th District',
        'city': 'Ozamis',
        'state': 'Misamis Occidental',
      }).address!;
      expect(ozamiz.city, 'Ozamiz City');
      expect(ozamiz.barangay, '50th District (Pob.)');
    });

    test('reads the purok when the map has one', () {
      final address = pinAddressFromOsm({
        'neighbourhood': 'Purok 3',
        'village': 'Apil',
        'city': 'City of Oroquieta',
        'state': 'Misamis Occidental',
      }).address!;
      expect(address.purok, 'Purok 3');
      expect(address.barangay, 'Apil');
    });

    test('reads a Photon answer (used by the web app)', () {
      final address = pinAddressFromPhoton({
        'name': 'Ceniza Street',
        'locality': 'Purok 4',
        'district': 'Upper Loboc',
        'city': 'Oroquieta',
        'state': 'Misamis Occidental',
      }).address!;
      expect(address.city, 'Oroquieta City');
      // The map says "Upper Loboc"; the official name is "Loboc Upper".
      expect(address.barangay, 'Loboc Upper');
      expect(address.purok, 'Purok 4');
    });

    test('a pin outside the province or with no city is reported', () {
      expect(
        pinAddressFromOsm({'city': 'Cebu City', 'state': 'Cebu'})
            .outsideProvince,
        isTrue,
      );
      final countryside = pinAddressFromOsm({'state': 'Misamis Occidental'});
      expect(countryside.outsideProvince, isFalse);
      expect(countryside.address, isNull);
    });
  });

  testWidgets('setting the pin saves the address found there', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
      location: 'HIGHWAY',
      description: '',
    );
    LatLng? lookedUp;

    await tester.pumpWidget(
      MaterialApp(
        home: ShopOwnerDashboardPage(
          store: store,
          ownerEmail: _owner,
          onDone: () {},
          locate: () async => _shopSpot,
          lookUpAddress: (point) async {
            lookedUp = point;
            return const PinAddress.found(
              ShopAddress(
                purok: 'Purok 3',
                barangay: 'Poblacion I',
                city: 'Oroquieta City',
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final setButton = find.byKey(const ValueKey('set-shop-location'));
    await tester.ensureVisible(setButton);
    await tester.tap(setButton);
    await tester.pumpAndSettle();
    // The address at the pin shows on the map screen before saving.
    expect(
      find.text(
        'Purok 3, Brgy. Poblacion I, Oroquieta City, Misamis Occidental',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('save-shop-location')));
    await tester.pumpAndSettle();

    expect(lookedUp, _shopSpot);
    // The written address now matches the pin, and is saved.
    expect(
      store.shopForOwner(_owner)!.location,
      'Purok 3, Brgy. Poblacion I, Oroquieta City, Misamis Occidental',
    );
    // Shown on the shop location card; there is nothing to type.
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('shop-detected-address')))
          .data,
      'Purok 3, Brgy. Poblacion I, Oroquieta City, Misamis Occidental',
    );
    expect(find.byKey(const ValueKey('shop-purok')), findsNothing);
  });

  testWidgets('when the address is not found, the seller must choose it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    PickedShopLocation? picked;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked = await Navigator.of(context).push<PickedShopLocation>(
                  MaterialPageRoute(
                    builder: (_) => ShopLocationPicker(
                      locate: () async => _shopSpot,
                      // Only the city is known here.
                      lookUpAddress: (_) async => const PinAddress.found(
                        ShopAddress(city: 'Oroquieta City'),
                      ),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('manual-address')), findsOneWidget);
    FilledButton save() => tester.widget<FilledButton>(
      find.byKey(const ValueKey('save-shop-location')),
    );
    // The city is filled in; the barangay must still be chosen.
    expect(save().onPressed, isNull);

    await tester.tap(
      find.byKey(const ValueKey('manual-barangay-Oroquieta City-1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apil').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('manual-purok')),
      'Purok 2',
    );
    await tester.pumpAndSettle();
    expect(save().onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('save-shop-location')));
    await tester.pumpAndSettle();
    expect(picked!.point, _shopSpot);
    expect(
      picked!.address.format(),
      'Purok 2, Brgy. Apil, Oroquieta City, Misamis Occidental',
    );
  });

  testWidgets('a fully found address needs no typing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ShopLocationPicker(
          locate: () async => _shopSpot,
          lookUpAddress: (_) async => const PinAddress.found(
            ShopAddress(barangay: 'Apil', city: 'Oroquieta City'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('manual-address')), findsNothing);
    expect(
      find.text('Brgy. Apil, Oroquieta City, Misamis Occidental'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('save-shop-location')),
          )
          .onPressed,
      isNotNull,
    );
  });
}
