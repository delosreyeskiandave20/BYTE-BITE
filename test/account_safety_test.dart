import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/account_safety.dart';
import 'package:flutter_application_1/data/login_history.dart';
import 'package:flutter_application_1/data/shop_store.dart';
import 'package:flutter_application_1/screens/security_pages.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_owner_auth.dart';

const _seller = 'seller@example.com';
const _admin = 'admin@example.com';
const _password = 'temporary123';

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('important account and shop changes are recorded', () async {
    final log = InMemoryActivityLog();
    final store = ShopStore(ownerAuth: FakeOwnerAuth(), activityLog: log);
    addTearDown(store.dispose);
    await store.createOwner(name: 'Seller', email: _seller, password: _password);
    final uid = store.signedInAccount!.uid;
    await store.updateFullName('New Name');
    await store.changePassword(
      currentPassword: _password,
      newPassword: 'another12345',
    );
    await store.saveShop(
      ownerEmail: _seller,
      name: 'My Shop',
      location: 'Oroquieta City',
      description: '',
    );
    await store.addProduct(
      ownerEmail: _seller,
      name: 'Spark plug',
      category: 'Engine',
      description: '',
      price: 80,
      quantity: 3,
    );
    await store.signOut();
    await pumpEventQueue();

    final kinds = [for (final r in await log.watch(uid).first) r.kind];
    expect(
      kinds,
      containsAll([
        'account-created',
        'name-changed',
        'password-changed',
        'shop-saved',
        'item-added',
        'signed-out',
      ]),
    );
    // Passwords are never written to the log.
    final details = [for (final r in await log.watch(uid).first) r.detail];
    expect(details.join(' '), isNot(contains('another12345')));
  });

  test('a switched-off seller is signed out and cannot sign in', () async {
    final access = InMemoryAdminAccess();
    final store = ShopStore(ownerAuth: FakeOwnerAuth(), adminAccess: access);
    addTearDown(store.dispose);
    await store.createOwner(name: 'Seller', email: _seller, password: _password);
    final uid = store.signedInAccount!.uid;
    await pumpEventQueue();

    await access.setDisabled(uid, disabled: true, adminUid: 'admin');
    await pumpEventQueue();
    expect(store.signedInAccount, isNull);
    expect(store.takeAccountDisabled(), isTrue);

    await expectLater(
      store.signIn(email: _seller, password: _password),
      throwsA(isA<StateError>()),
    );
    expect(store.signedInAccount, isNull);

    // Switched back on: they can sign in again.
    await access.setDisabled(uid, disabled: false, adminUid: 'admin');
    await store.signIn(email: _seller, password: _password);
    expect(store.signedInAccount, isNotNull);
  });

  test('only an admin can switch a seller off', () async {
    final store = ShopStore(
      ownerAuth: FakeOwnerAuth(),
      adminAccess: InMemoryAdminAccess(),
    );
    addTearDown(store.dispose);
    await store.createOwner(name: 'Seller', email: _seller, password: _password);
    await pumpEventQueue();
    expect(store.isAdmin, isFalse);
    await expectLater(
      store.setSellerDisabled('someone', disabled: true),
      throwsA(isA<StateError>()),
    );
  });

  testWidgets('the admin reads reports and switches a seller off', (
    tester,
  ) async {
    _tallScreen(tester);
    final auth = FakeOwnerAuth();
    final access = InMemoryAdminAccess(
      sellers: [
        const AdminSeller(
          uid: 'seller-uid',
          shopName: 'Risky Parts',
          ownerName: 'Someone',
          verified: true,
        ),
      ],
    );
    access.reports.add(
      AdminReport(
        category: 'security',
        message: 'Someone else used my account.',
        at: DateTime(2026, 12, 8, 9),
      ),
    );
    final logins = InMemoryLoginHistory();
    await logins.record('seller-uid', place: 'Cebu City, Cebu', device: 'Web');
    final store = ShopStore(
      ownerAuth: auth,
      adminAccess: access,
      loginHistory: logins,
    );
    addTearDown(store.dispose);
    await store.createOwner(name: 'Admin', email: _admin, password: _password);

    // Not an admin yet: the page stays closed.
    await tester.pumpWidget(MaterialApp(home: AdminPage(store: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-denied')), findsOneWidget);

    access.admins.add(store.signedInAccount!.uid);
    await access.setDisabled('nobody', disabled: false, adminUid: 'x');
    await tester.pumpAndSettle();
    expect(store.isAdmin, isTrue);
    expect(find.text('Someone else used my account.'), findsOneWidget);
    expect(find.text('Security or account problem'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('admin-tab-sellers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin-seller-seller-uid')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cebu City, Cebu'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('admin-disable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin-disable-confirm')));
    await tester.pumpAndSettle();
    expect(await access.isDisabled('seller-uid'), isTrue);
    expect(find.byKey(const ValueKey('admin-enable')), findsOneWidget);
  });

  testWidgets('Privacy & security explains what users should do', (
    tester,
  ) async {
    _tallScreen(tester);
    var reported = false;
    await tester.pumpWidget(
      MaterialApp(home: PrivacySecurityPage(onReport: () => reported = true)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Your part in keeping your account safe'),
      findsOneWidget,
    );
    expect(find.textContaining('never your exact location'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('privacy-report')));
    await tester.tap(find.byKey(const ValueKey('privacy-report')));
    expect(reported, isTrue);
  });

  testWidgets('Account activity lists what changed', (tester) async {
    _tallScreen(tester);
    final store = ShopStore(
      ownerAuth: FakeOwnerAuth(),
      activityLog: InMemoryActivityLog(),
    );
    addTearDown(store.dispose);
    await store.createOwner(name: 'Seller', email: _seller, password: _password);
    await store.updateFullName('Renamed');
    await tester.pumpWidget(
      MaterialApp(home: AccountActivityPage(store: store)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('activity-list')), findsOneWidget);
    expect(find.text('Name changed'), findsOneWidget);
    expect(find.text('Renamed'), findsOneWidget);
  });
}
