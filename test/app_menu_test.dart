import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/connectivity.dart';
import 'package:flutter_application_1/data/login_history.dart';
import 'package:flutter_application_1/data/pin_address.dart';
import 'package:flutter_application_1/data/problem_report.dart';
import 'package:flutter_application_1/data/scan_history.dart';
import 'package:flutter_application_1/data/shop_store.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/menu_pages.dart';
import 'package:flutter_application_1/widgets/app_menu_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_owner_auth.dart';

const _owner = 'menu-owner@example.com';

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openMenu(WidgetTester tester) async {
  _tallScreen(tester);
  await tester.pumpWidget(const MotoScanApp());
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('menu-button')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'MotoScan',
      packageName: 'com.example.motoscan',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('the menu slides in from the left with every item', (
    tester,
  ) async {
    connectivity.setOnline(true);
    await _openMenu(tester);

    final menu = find.byKey(const ValueKey('app-menu'));
    expect(menu, findsOneWidget);
    expect(tester.getTopLeft(menu).dx, 0);
    for (final key in [
      'menu-mode-online',
      'menu-seller-dashboard',
      'menu-scan-history',
      'menu-report',
      'menu-help',
      'menu-about',
      'menu-language',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    expect(find.byKey(const ValueKey('menu-dark-mode')), findsNothing);
    // Nobody is signed in: no Login history and no Log out.
    expect(find.byKey(const ValueKey('menu-login-history')), findsNothing);
    expect(find.byKey(const ValueKey('menu-log-out')), findsNothing);
    // The translate button moved into the menu.
    expect(find.byKey(const ValueKey('language-button')), findsNothing);
  });

  testWidgets('offline, the menu shows Offline and hides the dashboard', (
    tester,
  ) async {
    connectivity.setOnline(false);
    addTearDown(() => connectivity.setOnline(true));
    await _openMenu(tester);
    expect(find.byKey(const ValueKey('menu-mode-offline')), findsOneWidget);
    expect(find.byKey(const ValueKey('menu-seller-dashboard')), findsNothing);
    expect(find.byKey(const ValueKey('menu-scan-history')), findsOneWidget);
  });

  testWidgets('a signed-in seller sees who is signed in and Log out', (
    tester,
  ) async {
    _tallScreen(tester);
    var loggedOut = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          drawer: AppMenuDrawer(
            onSellerDashboard: () {},
            onScanHistory: () {},
            onLoginHistory: () {},
            onAccountSecurity: () {},
            onReport: () {},
            onHelp: () {},
            onAbout: () {},
            sellerName: 'Kian',
            onLogOut: () => loggedOut = true,
          ),
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Signed in as Kian'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
    // Signed in: Login history is there.
    expect(find.byKey(const ValueKey('menu-login-history')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-log-out')));
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });

  testWidgets('scan history lists scans, searches them, and clears', (
    tester,
  ) async {
    final history = ScanHistory();
    await history.add(
      ScanRecord(
        partName: 'Spark plug',
        searchTerm: 'Spark plug',
        at: DateTime(2026, 12, 5, 15, 42),
      ),
    );
    String? searched;
    await tester.pumpWidget(
      MaterialApp(
        home: ScanHistoryPage(
          history: history,
          onSearch: (query) => searched = query,
        ),
      ),
    );
    expect(find.text('Spark plug'), findsOneWidget);
    expect(find.text('Sat, Dec 5, 2026 · 3:42 PM'), findsOneWidget);
    await tester.tap(find.text('Spark plug'));
    expect(searched, 'Spark plug');

    await tester.tap(find.byKey(const ValueKey('scan-history-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scan-history-clear-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('scan-history-empty')), findsOneWidget);

    // Saved on the phone.
    final reloaded = ScanHistory();
    await reloaded.load();
    expect(reloaded.records, isEmpty);
  });

  test('scan history keeps the newest scans and survives a restart', () async {
    final history = ScanHistory();
    for (var i = 0; i < ScanHistory.kept + 5; i++) {
      await history.add(ScanRecord(partName: 'Part $i', at: DateTime(2026)));
    }
    final reloaded = ScanHistory();
    await reloaded.load();
    expect(reloaded.records, hasLength(ScanHistory.kept));
    expect(reloaded.records.first.partName, 'Part ${ScanHistory.kept + 4}');
  });

  test('signing in records the time, town and device', () async {
    final history = InMemoryLoginHistory();
    final store = ShopStore(
      ownerAuth: FakeOwnerAuth(),
      loginHistory: history,
      findLoginPlace: () async => 'Oroquieta City, Misamis Occidental',
    );
    addTearDown(store.dispose);
    await store.createOwner(
      name: 'Owner',
      email: _owner,
      password: 'temporary123',
    );
    await store.signOut();
    await store.signIn(email: _owner, password: 'temporary123');
    await pumpEventQueue();
    final records = await history.watch(store.signedInAccount!.uid).first;
    expect(records, hasLength(2));
    expect(records.first.place, 'Oroquieta City, Misamis Occidental');
    expect(records.first.device, isNotEmpty);
  });

  test('the town name is read from map data, anywhere', () {
    expect(
      placeNameFromOsm({'city': 'Oroquieta', 'state': 'Misamis Occidental'}),
      'Oroquieta City, Misamis Occidental',
    );
    expect(
      placeNameFromOsm({'city': 'Cebu City', 'state': 'Cebu'}),
      'Cebu City, Cebu',
    );
    expect(placeNameFromOsm({}), isNull);
  });

  testWidgets('login history shows date, time, place and device', (
    tester,
  ) async {
    final store = ShopStore(
      ownerAuth: FakeOwnerAuth(),
      loginHistory: InMemoryLoginHistory(),
      findLoginPlace: () async => 'Ozamiz City, Misamis Occidental',
    );
    addTearDown(store.dispose);
    await store.createOwner(
      name: 'Owner',
      email: _owner,
      password: 'temporary123',
    );
    await tester.pumpWidget(MaterialApp(home: LoginHistoryPage(store: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-history')), findsOneWidget);
    expect(
      find.textContaining('Ozamiz City, Misamis Occidental'),
      findsOneWidget,
    );
    expect(find.text('Latest'), findsOneWidget);
  });

  test('a sign-in logged out from another device signs this one out', () async {
    final history = InMemoryLoginHistory();
    final store = ShopStore(ownerAuth: FakeOwnerAuth(), loginHistory: history);
    addTearDown(store.dispose);
    await store.createOwner(
      name: 'Owner',
      email: _owner,
      password: 'temporary123',
    );
    await pumpEventQueue();
    final uid = store.signedInAccount!.uid;
    final sessionId = store.loginSessionId;
    expect(sessionId, isNotNull);

    // Another device of the same seller logs this one out.
    await history.end(uid, sessionId!);
    await pumpEventQueue();
    expect(store.signedInAccount, isNull);
    expect(store.takeLoggedOutRemotely(), isTrue);
    expect(store.takeLoggedOutRemotely(), isFalse);
  });

  test('logging out marks the sign-in as logged out', () async {
    final history = InMemoryLoginHistory();
    final store = ShopStore(ownerAuth: FakeOwnerAuth(), loginHistory: history);
    addTearDown(store.dispose);
    await store.createOwner(
      name: 'Owner',
      email: _owner,
      password: 'temporary123',
    );
    await pumpEventQueue();
    final uid = store.signedInAccount!.uid;
    await store.signOut();
    expect((await history.watch(uid).first).single.isEnded, isTrue);
    expect(store.takeLoggedOutRemotely(), isFalse);
  });

  testWidgets('login history logs out another device', (tester) async {
    _tallScreen(tester);
    final history = InMemoryLoginHistory();
    final store = ShopStore(ownerAuth: FakeOwnerAuth(), loginHistory: history);
    addTearDown(store.dispose);
    await tester.runAsync(() async {
      await store.createOwner(
        name: 'Owner',
        email: _owner,
        password: 'temporary123',
      );
      await pumpEventQueue();
      // A sign-in from some other phone.
      await history.record(
        store.signedInAccount!.uid,
        place: 'Cebu City, Cebu',
        device: 'Android',
      );
    });
    await tester.pumpWidget(MaterialApp(home: LoginHistoryPage(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('This device'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('login-log-out-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Logged out'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-log-out-others')), findsNothing);
    // This device is still signed in.
    expect(store.signedInAccount, isNotNull);
  });

  testWidgets('login history asks a signed-out user to sign in', (
    tester,
  ) async {
    final store = ShopStore(ownerAuth: FakeOwnerAuth());
    addTearDown(store.dispose);
    await tester.pumpWidget(MaterialApp(home: LoginHistoryPage(store: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('login-history-signed-out')),
      findsOneWidget,
    );
  });

  testWidgets('a report needs a message, then is sent', (tester) async {
    _tallScreen(tester);
    final sent = <ProblemReport>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ReportPage(send: (r) async => sent.add(r)),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Too short: not sent.
    await tester.tap(find.byKey(const ValueKey('report-send')));
    await tester.pumpAndSettle();
    expect(sent, isEmpty);

    await tester.tap(find.byKey(const ValueKey('report-wrong-info')));
    await tester.enterText(
      find.byKey(const ValueKey('report-message')),
      'The tire size for the Click 125 is wrong.',
    );
    await tester.tap(find.byKey(const ValueKey('report-send')));
    await tester.pumpAndSettle();
    expect(sent.single.category, 'wrong-info');
    expect(sent.single.message, 'The tire size for the Click 125 is wrong.');
    expect(sent.single.appVersion, '1.0.0');
    // Back where it was opened from.
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('About shows the version and the developers', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutPage()));
    await tester.pumpAndSettle();
    expect(find.text('1.0.0 (1)'), findsOneWidget);
    expect(find.textContaining('Kian Dave F. De Los Reyes'), findsOneWidget);
  });

  testWidgets('Help answers questions', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HelpPage()));
    await tester.tap(find.text('What works offline?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('saved shop still work'), findsOneWidget);
    // Every answer comes with a screenshot.
    expect(find.text('Tap the picture to zoom'), findsOneWidget);
  });

  testWidgets('Settings and Support group their items', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          drawer: AppMenuDrawer(
            onSellerDashboard: () {},
            onScanHistory: () {},
            onLoginHistory: () {},
            onAccountSecurity: () {},
            onReport: () {},
            onHelp: () {},
            onAbout: () {},
            sellerName: 'Kian',
            onLogOut: () {},
          ),
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    double y(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    final settings = tester.getTopLeft(find.text('Settings')).dy;
    final support = tester.getTopLeft(find.text('Support')).dy;
    // Under Settings: language, account & security, login history.
    for (final key in [
      'menu-language',
      'menu-account-security',
      'menu-login-history',
    ]) {
      expect(y(key), greaterThan(settings), reason: key);
      expect(y(key), lessThan(support), reason: key);
    }
    // Under Support: help, report, about.
    for (final key in ['menu-help', 'menu-report', 'menu-about']) {
      expect(y(key), greaterThan(support), reason: key);
    }
  });

  Future<ShopStore> signedInStore() async {
    final store = ShopStore(
      ownerAuth: FakeOwnerAuth(),
      loginHistory: InMemoryLoginHistory(),
      findLoginPlace: () async => null,
    );
    addTearDown(store.dispose);
    await store.createOwner(
      name: 'Kian Dave',
      email: _owner,
      password: 'temporary123',
    );
    await store.saveShop(
      ownerEmail: _owner,
      name: 'Kian Moto',
      location: 'Oroquieta City, Misamis Occidental',
      description: '',
    );
    return store;
  }

  Future<void> fillForm(WidgetTester tester, Map<String, String> fields) async {
    for (final entry in fields.entries) {
      await tester.enterText(find.byKey(ValueKey(entry.key)), entry.value);
    }
    await tester.tap(find.byKey(const ValueKey('account-form-save')));
    await tester.pumpAndSettle();
  }

  testWidgets('account: name (nickname) and password', (tester) async {
    _tallScreen(tester);
    final store = await signedInStore();
    await tester.pumpWidget(
      MaterialApp(home: AccountSecurityPage(store: store)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await fillForm(tester, {'account-full-name': 'Kian'});
    // The name is the nickname: one value.
    expect(store.signedInAccount!.displayName, 'Kian');
    expect(find.text('Change nickname'), findsNothing);

    // Wrong current password: not changed.
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    await fillForm(tester, {
      'account-current-password': 'wrong-pass',
      'account-new-password': 'newpassword1',
      'account-confirm-password': 'newpassword1',
    });
    expect(find.text('The password is wrong.'), findsOneWidget);

    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    await fillForm(tester, {
      'account-current-password': 'temporary123',
      'account-new-password': 'newpassword1',
      'account-confirm-password': 'newpassword1',
    });
    await store.signOut();
    await store.signIn(email: _owner, password: 'newpassword1');
    expect(store.signedInAccount, isNotNull);
  });

  testWidgets('deleting the account needs the password', (tester) async {
    _tallScreen(tester);
    final store = await signedInStore();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AccountSecurityPage(store: store),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // A wrong password deletes nothing.
    await tester.tap(find.byKey(const ValueKey('account-delete')));
    await tester.pumpAndSettle();
    await fillForm(tester, {'account-delete-password': 'wrong-pass'});
    expect(store.signedInAccount, isNotNull);
    expect(store.shopForOwner(_owner), isNotNull);

    await tester.tap(find.byKey(const ValueKey('account-delete')));
    await tester.pumpAndSettle();
    await fillForm(tester, {'account-delete-password': 'temporary123'});
    expect(store.signedInAccount, isNull);
    expect(store.shopForOwner(_owner), isNull);
    // Back where it was opened from.
    expect(find.text('open'), findsOneWidget);
  });
}
