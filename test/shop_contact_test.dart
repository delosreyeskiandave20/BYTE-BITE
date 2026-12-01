import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/chat.dart';
import 'package:flutter_application_1/data/shop_store.dart';
import 'package:flutter_application_1/screens/shop_item_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_owner_auth.dart';

const _product = ShopProduct(
  id: 'p1',
  name: 'Rear shock',
  category: 'Suspension',
  description: '',
  price: 250,
  quantity: 200,
);

Shop _shopWith(String contact) => Shop(
  id: 'seller-uid',
  ownerEmailHash: '',
  ownerName: 'Seller',
  name: 'TEST_SHOP',
  location: 'ORO',
  description: '',
  products: const [],
  contact: contact,
  isVerified: true,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('an old saved contact never blocks saving the shop', () async {
    final store = ShopStore(ownerAuth: FakeOwnerAuth());
    addTearDown(store.dispose);
    const owner = 'fb-owner@example.com';
    await store.createOwner(
      name: 'Owner',
      email: owner,
      password: 'temporary123',
    );
    await store.saveShop(
      ownerEmail: owner,
      name: 'TEST_SHOP',
      location: 'ORO',
      description: '',
    );
    await store.saveShop(
      ownerEmail: owner,
      name: 'TEST_SHOP 2',
      location: 'ORO',
      description: 'Updated',
    );
    expect(store.shopForOwner(owner)!.name, 'TEST_SHOP 2');
  });

  testWidgets('items offer only in-app chat, even if a link was saved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final contact in [
      'https://www.facebook.com/testshop.oro',
      '09708738338',
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: ShopItemPage(
            key: ValueKey(contact),
            shop: _shopWith(contact),
            product: _product,
            chatService: ChatService(InMemoryChatBackend()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('message-seller')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('message-seller')), findsOneWidget);
      expect(find.byKey(const ValueKey('message-on-facebook')), findsNothing);
      expect(find.byKey(const ValueKey('view-facebook-page')), findsNothing);
      expect(find.textContaining('Call or text'), findsNothing);
    }
  });
}
