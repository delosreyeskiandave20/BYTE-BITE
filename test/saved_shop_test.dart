import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/connectivity.dart';
import 'package:flutter_application_1/data/saved_photos_io.dart';
import 'package:flutter_application_1/data/saved_shop.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/shop.dart';
import 'package:flutter_application_1/screens/saved_shop_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Photos kept in memory instead of the phone's storage.
class _MemoryPhotos implements SavedPhotos {
  final files = <String, List<int>>{};

  @override
  Future<Set<String>> savedNames() async => files.keys.toSet();

  @override
  Future<void> write(String name, List<int> bytes) async => files[name] = bytes;

  @override
  Future<void> prune(Set<String> keep) async =>
      files.removeWhere((name, _) => !keep.contains(name));

  @override
  Future<ImageProvider?> image(String name) async {
    final bytes = files[name];
    return bytes == null ? null : MemoryImage(Uint8List.fromList(bytes));
  }
}

const _photoUrl =
    'https://res.cloudinary.com/demo/image/upload/v1/motoscan/pads.jpg';

Shop _shop({double price = 450, int quantity = 3}) => Shop(
  id: 'shop-1',
  ownerEmailHash: '',
  ownerName: 'Owner',
  name: 'Counter Moto Parts',
  location: 'Oroquieta City',
  description: '',
  contact: '0917 000 0000',
  isVerified: true,
  products: [
    ShopProduct(
      id: 'p1',
      name: 'Brake pads',
      category: 'Brakes',
      description: 'Front pads',
      price: price,
      quantity: quantity,
      imageUrl: _photoUrl,
      fitsAll: true,
    ),
    const ShopProduct(
      id: 'p2',
      name: 'Spark plug',
      category: 'Engine',
      description: '',
      price: 180,
      quantity: 0,
    ),
  ],
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a viewed shop is saved with small photo copies and reloads', () async {
    final photos = _MemoryPhotos();
    final downloaded = <Uri>[];
    final store = SavedShopStore(
      photos: photos,
      download: (url) async {
        downloaded.add(url);
        return [1, 2, 3];
      },
    )..enableForTest();

    store.remember(_shop());
    await store.pendingSave;

    expect(store.saved?.shop.name, 'Counter Moto Parts');
    // Cloudinary photos are fetched small.
    expect(downloaded.single.path, contains('/upload/w_480,c_limit'));
    expect(photos.files, hasLength(1));
    expect(await store.photo(_photoUrl), isNotNull);

    // The same shop again: nothing new to save or download.
    store.remember(_shop());
    await store.pendingSave;
    expect(downloaded, hasLength(1));

    // After restarting the app it is still there.
    final reopened = SavedShopStore(photos: photos);
    await reopened.start();
    final shop = reopened.saved!.shop;
    expect(shop.name, 'Counter Moto Parts');
    expect(shop.products.map((p) => p.name), ['Brake pads', 'Spark plug']);
    expect(shop.products.first.price, 450);
    expect(shop.contact, '0917 000 0000');
  });

  test('a changed price is saved again', () async {
    final store = SavedShopStore(
      photos: _MemoryPhotos(),
      download: (_) async => [1],
    )..enableForTest();
    store.remember(_shop());
    await store.pendingSave;
    store.remember(_shop(price: 500));
    await store.pendingSave;
    expect(store.saved!.shop.products.first.price, 500);
  });

  test('nothing is saved until the app starts saving', () async {
    final store = SavedShopStore(photos: _MemoryPhotos());
    store.remember(_shop());
    await store.pendingSave;
    expect(store.saved, isNull);
  });

  testWidgets('the saved shop shows items, prices and the save time', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final photos = _MemoryPhotos();
    final store = SavedShopStore(photos: photos, download: (_) async => null)
      ..enableForTest();
    // Saved on the real clock (storage is real async work).
    await tester.runAsync(() {
      store.remember(_shop());
      return store.pendingSave;
    });

    await tester.pumpWidget(
      MaterialApp(
        home: SavedShopPage(saved: store.saved!, store: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Prices and stock may have changed'),
      findsOneWidget,
    );
    expect(find.text('Brake pads'), findsOneWidget);
    expect(find.text('Out of stock'), findsOneWidget);

    await tester.tap(find.text('Brake pads'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('saved-item-sheet')), findsOneWidget);
    expect(find.text('In stock: 3 (when saved)'), findsOneWidget);
    expect(find.text('Fits all motorcycles'), findsOneWidget);
  });

  testWidgets('offline Home offers the saved shop', (tester) async {
    savedShop.enableForTest();
    // No photo links, so the app-wide store needs no downloads here.
    final shop = _shop();
    await tester.runAsync(() {
      savedShop.remember(
        shop.copyWith(
          products: [
            for (final product in shop.products) product.copyWith(imageUrl: ''),
          ],
        ),
      );
      return savedShop.pendingSave;
    });
    connectivity.setOnline(false);
    addTearDown(() => connectivity.setOnline(true));

    await tester.pumpWidget(const MotoScanApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('saved-shop-card')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('saved-shop-card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('saved-shop-page')), findsOneWidget);

    // Online, the live Shop is used instead, so the card is not shown.
    await tester.pageBack();
    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('saved-shop-card')), findsNothing);
  });

  test('time labels read like "30 Nov, 2:05 PM"', () {
    expect(savedTimeLabel(DateTime(2026, 11, 30, 14, 5)), '30 Nov, 2:05 PM');
    expect(savedTimeLabel(DateTime(2026, 1, 2, 0, 9)), '2 Jan, 12:09 AM');
  });
}
