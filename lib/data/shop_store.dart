import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/shop.dart';
import 'cloudinary_photo_storage.dart';
import 'account_safety.dart';
import 'item_specs.dart';
import 'login_history.dart';
import 'owner_auth.dart';
import 'product_photo_storage.dart';
import 'owner_email_hash.dart';

export '../models/shop.dart';
export 'product_photo_storage.dart' show PickedPhoto, ProductPhotoStorage;
export 'shop_search.dart';

/// Product categories offered by the owner dashboard.
const shopProductCategories = itemCategories;

/// Stores shop profiles and shop products.
///
/// When Firebase is initialized the data is kept in Cloud Firestore and owner
/// accounts are managed exclusively by Firebase Authentication. If Firebase is
/// not configured (for example during a local preview without credentials),
/// the store falls back to read-only in-memory demo shop data; owner
/// authentication stays unavailable.
class ShopStore extends ChangeNotifier {
  ShopStore({
    OwnerAuth? ownerAuth,
    ProductPhotoStorage? photoStorage,
    LoginHistory? loginHistory,
    Future<String?> Function()? findLoginPlace,
    ActivityLog? activityLog,
    AdminAccess? adminAccess,
  }) {
    this.activityLog =
        activityLog ??
        (Firebase.apps.isNotEmpty
            ? FirestoreActivityLog(FirebaseFirestore.instance)
            : InMemoryActivityLog());
    this.adminAccess =
        adminAccess ??
        (Firebase.apps.isNotEmpty
            ? FirestoreAdminAccess(FirebaseFirestore.instance)
            : InMemoryAdminAccess());
    _ownerAuth = ownerAuth ?? createOwnerAuth();
    _photoStorage = photoStorage;
    _findLoginPlace = findLoginPlace;
    this.loginHistory =
        loginHistory ??
        (Firebase.apps.isNotEmpty
            ? FirestoreLoginHistory(FirebaseFirestore.instance)
            : InMemoryLoginHistory());
    _listenToAuthState();
    if (Firebase.apps.isNotEmpty) {
      _firestore = FirebaseFirestore.instance;
      // Free Cloudinary storage when it is set up; Firebase Storage otherwise.
      _photoStorage ??= isCloudinaryConfigured
          ? CloudinaryProductPhotoStorage(
              cloudName: cloudinaryCloudName,
              uploadPreset: cloudinaryUploadPreset,
            )
          : FirebaseProductPhotoStorage(FirebaseStorage.instance);
      _isLoading = true;
      _subscribeToShops();
      purgeStaleShops();
    } else {
      _seedDemoData();
      purgeStaleShops();
    }
  }

  /// The seller's sign-ins: when, the town, and the device.
  late final LoginHistory loginHistory;

  /// Important changes to the seller's account and shop.
  late final ActivityLog activityLog;

  /// Who is an admin, and which seller accounts are switched off.
  late final AdminAccess adminAccess;

  /// Finds the town for a sign-in; swappable for tests. The app asks the
  /// phone's location (with permission) and keeps only the town's name.
  Future<String?> Function()? _findLoginPlace;

  static const _shopsCollection = 'shops';
  static const _productsCollection = 'products';
  static const _maxProductsPerShop = 500;

  /// How long a save waits for the server before the screen moves on.
  /// Firestore shows the change on this device right away and keeps
  /// syncing it in the background, so a slow connection must not leave the
  /// owner stuck on a spinner.
  static const serverAckWait = Duration(seconds: 6);

  Object? _syncError;

  /// A save that the server rejected after the screen had moved on.
  Object? get syncError => _syncError;

  void clearSyncError() {
    if (_syncError == null) return;
    _syncError = null;
    notifyListeners();
  }

  /// Waits up to [serverAckWait] for [write]; after that it finishes in the
  /// background and a later failure is reported through [syncError].
  Future<void> _commit(Future<void> write) async {
    try {
      await write.timeout(serverAckWait);
    } on TimeoutException {
      unawaited(
        write.catchError((Object error) {
          _syncError = error;
          notifyListeners();
        }),
      );
    }
  }

  static const _maxNameLength = 120;
  static const _maxLocationLength = 120;
  static const _maxShopDescriptionLength = 2000;
  static const _maxCategoryLength = 60;
  static const _maxProductDescriptionLength = 1000;
  static const _maxMotorcyclesPerProduct = 100;

  /// Photos after the cover; with the cover that makes 8 at most.
  static const _maxPhotosPerProduct = 7;

  /// Trims per-motorcycle spec values, drops blank ones and enforces the
  /// Firestore limit of one entry per checked motorcycle.
  static List<FitSpec> _validateSpecs(List<FitSpec> specs) {
    final clean = [
      for (final spec in specs)
        if (spec.motorcycle.trim().isNotEmpty && spec.value.trim().isNotEmpty)
          FitSpec(motorcycle: spec.motorcycle.trim(), value: spec.value.trim()),
    ];
    if (clean.length > _maxMotorcyclesPerProduct) {
      throw ArgumentError('Too many motorcycle specs.');
    }
    if (clean.any((s) => s.motorcycle.length > 120 || s.value.length > 200)) {
      throw ArgumentError('A spec value is too long.');
    }
    return List.unmodifiable(clean);
  }

  /// Empty (older listings) or one of [productConditions].
  static String _validateCondition(String condition) {
    final trimmed = condition.trim();
    if (trimmed.isNotEmpty && !productConditions.contains(trimmed)) {
      throw ArgumentError('Choose New, Used or Surplus.');
    }
    return trimmed;
  }

  /// Trims names, drops blanks and duplicates, and enforces the Firestore
  /// limits on the motorcycles an item fits.
  static List<String> _validateMotorcycles(List<String> motorcycles) {
    final clean = <String>{
      for (final motorcycle in motorcycles)
        if (motorcycle.trim().isNotEmpty) motorcycle.trim(),
    }.toList();
    if (clean.length > _maxMotorcyclesPerProduct) {
      throw ArgumentError(
        'Pick $_maxMotorcyclesPerProduct motorcycles or fewer.',
      );
    }
    if (clean.any((motorcycle) => motorcycle.length > _maxNameLength)) {
      throw ArgumentError('A motorcycle name is too long.');
    }
    return List.unmodifiable(clean);
  }

  static const _staleShopMaxAge = Duration(days: 30);
  static const _firestoreBatchLimit = 400;

  static CollectionReference<Map<String, dynamic>> _shopsRef(
    FirebaseFirestore firestore,
  ) => firestore.collection(_shopsCollection);

  static DocumentReference<Map<String, dynamic>> _shopRef(
    FirebaseFirestore firestore,
    String shopId,
  ) => _shopsRef(firestore).doc(shopId);

  static CollectionReference<Map<String, dynamic>> _productsRef(
    FirebaseFirestore firestore,
    String shopId,
  ) => _shopRef(firestore, shopId).collection(_productsCollection);

  static ShopStore? _sharedInstance;

  /// A process-wide fallback used by screens that are opened without an
  /// explicitly injected store (for example in widget tests). Production code
  /// passes the single store owned by the app shell.
  static ShopStore get shared => _sharedInstance ??= ShopStore();

  FirebaseFirestore? _firestore;
  OwnerAuth? _ownerAuth;
  ProductPhotoStorage? _photoStorage;

  /// Whether item photos can be uploaded. Without it, sellers can still paste
  /// an image URL.
  bool get canUploadPhotos => _photoStorage != null;

  /// Uploads one item photo for [ownerEmail]'s shop and returns its URL.
  Future<String> uploadProductPhoto({
    required String ownerEmail,
    required PickedPhoto photo,
  }) {
    final storage = _photoStorage;
    if (storage == null) {
      throw StateError(
        'Photo uploads need the online shop. Paste an image URL instead.',
      );
    }
    final shop = _requireOwnerShop(ownerEmail);
    // A stalled upload should fail with a message, not spin forever.
    return storage
        .upload(shopId: shop.id, photo: photo)
        .timeout(
          const Duration(seconds: 90),
          onTimeout: () => throw StateError(
            'The photo upload is taking too long. Check your connection, '
            'or paste an image URL instead.',
          ),
        );
  }

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _shopsSubscription;
  StreamSubscription<OwnerAccount?>? _authStateSubscription;

  /// Live product listeners, one per shop. Products live in a subcollection so
  /// Firestore rules can validate each product document.
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _productSubscriptions = {};

  final Map<String, Shop> _shopDocuments = {};
  final Map<String, List<ShopProduct>> _productsByShop = {};
  Object? _lastError;
  bool _isLoading = false;

  final List<Shop> _shops = [];
  int _nextProductId = 0;

  /// Whether shop data is backed by Cloud Firestore.
  bool get isCloudConnected => _firestore != null;

  /// Whether Firebase Authentication is available for owner accounts.
  bool get isOwnerAuthAvailable => _ownerAuth != null;

  /// True while the first Firestore snapshot is still being fetched, or while a
  /// manual retry is in flight.
  bool get isLoading => _isLoading;

  /// A short, user-facing error description.
  String? get lastErrorMessage {
    final error = _lastError;
    if (error == null) return null;
    if (error is FirebaseException) {
      return error.message ?? error.code;
    }
    return error.toString();
  }

  /// Publicly visible shops. Unverified shops are hidden until the owner
  /// confirms their email address.
  List<Shop> get shops =>
      List.unmodifiable(_shops.where((shop) => shop.isVerified));

  /// Shops buyers see in the shop lists: verified and with at least one item
  /// listed. A shop with no items yet stays hidden until its owner adds one.
  List<Shop> get shopsWithItems =>
      List.unmodifiable(shops.where((shop) => shop.products.isNotEmpty));

  /// The signed-in owner account, or null when signed out.
  OwnerAccount? get signedInAccount => _ownerAuth?.currentAccount;

  String? get signedInEmail {
    final email = signedInAccount?.email;
    return email == null || email.isEmpty ? null : email;
  }

  /// Whether the signed-in owner has confirmed their email address.
  bool get isEmailVerified => signedInAccount?.emailVerified ?? false;

  void _listenToAuthState() {
    _authStateSubscription = _ownerAuth?.authStateChanges().listen((account) {
      // Firebase also emits when ownership changes outside this device, so the
      // dashboard reacts instead of keeping a stale session.
      _watchAccountSafety();
      notifyListeners();
    });
    // A seller still signed in from last time: keep watching for a log-out
    // sent from another device.
    unawaited(_resumeLoginSession());
    _watchAccountSafety();
  }

  // ---- Admin role, switched-off accounts and the activity log ----

  /// Shown when a switched-off seller tries to sign in.
  static const accountDisabledMessage =
      'This seller account has been switched off. Contact the MotoScan team.';

  String? _safetyUid;
  StreamSubscription<bool>? _adminSubscription;
  StreamSubscription<bool>? _disabledSubscription;
  bool _isAdmin = false;
  bool _wasDisabled = false;

  /// Whether the signed-in account is an admin (see [AdminAccess]).
  bool get isAdmin => _isAdmin;

  /// True once after an admin switched this account off while it was
  /// signed in, so the screen can say so. Reading it clears it.
  bool takeAccountDisabled() {
    final value = _wasDisabled;
    _wasDisabled = false;
    return value;
  }

  /// Follows the signed-in account: is it an admin, and is it switched off.
  void _watchAccountSafety() {
    final uid = signedInAccount?.uid;
    if (uid == _safetyUid) return;
    _safetyUid = uid;
    unawaited(_adminSubscription?.cancel());
    unawaited(_disabledSubscription?.cancel());
    _adminSubscription = null;
    _disabledSubscription = null;
    _isAdmin = false;
    if (uid == null) return;
    _adminSubscription = adminAccess.watchAdmin(uid).listen((isAdmin) {
      if (_isAdmin == isAdmin || _safetyUid != uid) return;
      _isAdmin = isAdmin;
      notifyListeners();
    }, onError: (_) {});
    _disabledSubscription = adminAccess.watchDisabled(uid).listen((disabled) {
      if (!disabled || signedInAccount?.uid != uid) return;
      // An admin switched this account off.
      _wasDisabled = true;
      unawaited(signOut(markEnded: false));
    }, onError: (_) {});
  }

  Future<bool> _isSwitchedOff(String uid) async {
    try {
      return await adminAccess
          .isDisabled(uid)
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Unknown (no internet): the security rules still refuse a
      // switched-off account's changes.
      return false;
    }
  }

  /// Admin only: switches the seller [uid] off (signed out everywhere and
  /// unable to change anything) or back on.
  Future<void> setSellerDisabled(String uid, {required bool disabled}) async {
    final admin = signedInAccount;
    if (admin == null || !_isAdmin) {
      throw StateError('Only an admin can do this.');
    }
    if (uid == admin.uid) {
      throw StateError('You cannot switch off your own account.');
    }
    await adminAccess.setDisabled(uid, disabled: disabled, adminUid: admin.uid);
  }

  /// Adds an entry to the signed-in seller's activity log. Never blocks or
  /// fails what the seller was doing.
  void _logActivity(String kind, [String detail = '']) {
    final uid = signedInAccount?.uid;
    if (uid == null) return;
    unawaited(
      activityLog.record(uid, kind, detail: detail).catchError((Object error) {
        debugPrint('Activity not recorded: $error');
      }),
    );
  }

  // ---- This device's sign-in, and logging out other devices ----

  static const _loginSessionKey = 'seller_login_session';

  String? _loginSessionId;
  StreamSubscription<bool>? _loginSessionSubscription;
  bool _wasLoggedOutRemotely = false;

  /// The id of this device's own sign-in in [loginHistory]; null when
  /// signed out or when the sign-in could not be recorded.
  String? get loginSessionId => _loginSessionId;

  /// True once after another device logged this one out, so the screen can
  /// say so. Reading it clears it.
  bool takeLoggedOutRemotely() {
    final value = _wasLoggedOutRemotely;
    _wasLoggedOutRemotely = false;
    return value;
  }

  /// Logs out one other sign-in of this seller account.
  Future<void> logOutLogin(String id) async {
    final uid = signedInAccount?.uid;
    if (uid == null) throw StateError('Sign in first.');
    if (id == _loginSessionId) {
      await signOut();
      return;
    }
    await loginHistory.end(uid, id);
    _logActivity('device-logged-out');
  }

  /// Logs out every sign-in in [records] except this device's own. Returns
  /// how many were logged out.
  Future<int> logOutOtherLogins(List<LoginRecord> records) async {
    final uid = signedInAccount?.uid;
    if (uid == null) throw StateError('Sign in first.');
    final others = [
      for (final record in records)
        if (record.id.isNotEmpty &&
            !record.isEnded &&
            record.id != _loginSessionId)
          record.id,
    ];
    await Future.wait([for (final id in others) loginHistory.end(uid, id)]);
    if (others.isNotEmpty) {
      _logActivity('device-logged-out', '${others.length}');
    }
    return others.length;
  }

  Future<void> _resumeLoginSession() async {
    final uid = signedInAccount?.uid;
    if (uid == null) return;
    try {
      final saved = (await SharedPreferences.getInstance()).getString(
        _loginSessionKey,
      );
      if (saved == null || !saved.startsWith('$uid|')) return;
      // Signed out, or signed in again, while the phone's storage was read.
      if (signedInAccount?.uid != uid || _loginSessionId != null) return;
      _watchLoginSession(uid, saved.substring(uid.length + 1));
    } catch (_) {
      // No saved sign-in: this device cannot be logged out remotely until
      // the seller signs in again.
    }
  }

  void _watchLoginSession(String uid, String id) {
    _loginSessionSubscription?.cancel();
    _loginSessionId = id;
    _loginSessionSubscription = loginHistory.watchEnded(uid, id).listen((
      ended,
    ) {
      if (!ended || _loginSessionId != id) return;
      // Another device logged this one out.
      _wasLoggedOutRemotely = true;
      unawaited(signOut(markEnded: false));
    }, onError: (_) {});
    notifyListeners();
  }

  Future<void> _saveLoginSession(String uid, String id) async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _loginSessionKey,
        '$uid|$id',
      );
    } catch (_) {
      // Still watched until the app closes.
    }
  }

  /// Stops watching this device's sign-in. Nothing here is waited for, so
  /// signing out is never held up by the phone's storage.
  void _forgetLoginSession() {
    // This can run from inside the subscription's own listener, where
    // waiting for the cancel would never finish.
    unawaited(_loginSessionSubscription?.cancel());
    _loginSessionSubscription = null;
    _loginSessionId = null;
    unawaited(
      SharedPreferences.getInstance()
          .then((prefs) => prefs.remove(_loginSessionKey))
          .catchError((Object _) => false),
    );
  }

  void _subscribeToShops() {
    // Public marketplace access is limited to verified shops by Firestore rules.
    _shopsSubscription = _shopsRef(_firestore!)
        .where('verified', isEqualTo: true)
        .snapshots()
        .listen(
          (snapshot) {
            _lastError = null;
            _isLoading = false;
            _shopDocuments
              ..clear()
              ..addEntries(
                snapshot.docs.map((doc) => MapEntry(doc.id, Shop.fromDoc(doc))),
              );
            _syncProductSubscriptions(
              snapshot.docs.map((doc) => doc.id).toSet(),
            );
            _rebuildShops();
          },
          onError: (Object error) {
            _lastError = error;
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  /// Starts product listeners for new shops and stops them for removed shops.
  void _syncProductSubscriptions(Set<String> shopIds) {
    for (final shopId in _productSubscriptions.keys.toList()) {
      if (shopIds.contains(shopId)) continue;
      _productSubscriptions.remove(shopId)?.cancel();
      _productsByShop.remove(shopId);
    }

    for (final shopId in shopIds) {
      if (_productSubscriptions.containsKey(shopId)) continue;
      _productSubscriptions[shopId] = _productsRef(_firestore!, shopId)
          .snapshots()
          .listen(
            (snapshot) {
              _productsByShop[shopId] = snapshot.docs
                  .map((doc) => ShopProduct.fromMap(doc.id, doc.data()))
                  .toList(growable: false);
              _rebuildShops();
            },
            onError: (Object error) {
              _lastError = error;
              _isLoading = false;
              notifyListeners();
            },
          );
    }
  }

  /// Rebuilds the public shop list from the shop documents plus live products.
  void _rebuildShops() {
    _shops
      ..clear()
      ..addAll(
        _shopDocuments.values.map(
          (shop) => shop.copyWith(
            products: _productsByShop[shop.id] ?? const <ShopProduct>[],
          ),
        ),
      );
    notifyListeners();
  }

  /// Cancels the live Firestore listener and subscribes again. The public shop
  /// page calls this from its Retry action.
  void retry() {
    final firestore = _firestore;
    if (firestore == null) return;
    _shopsSubscription?.cancel();
    for (final subscription in _productSubscriptions.values) {
      subscription.cancel();
    }
    _productSubscriptions.clear();
    _shopDocuments.clear();
    _productsByShop.clear();
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    _subscribeToShops();
  }

  /// Creates a Firebase Authentication account for a shop owner.
  ///
  /// The account is signed in immediately and a verification email is sent.
  Future<void> createOwner({
    required String name,
    required String email,
    required String password,
  }) async {
    final ownerAuth = _requireOwnerAuth();
    final normalizedEmail = _normalizeEmail(email);
    _validateEmail(normalizedEmail);
    final displayName = _requiredText(
      name,
      'Name',
      maxLength: ownerDisplayNameMaxLength,
    );
    if (password.length < ownerPasswordMinLength) {
      throw StateError(
        'Choose a password with at least $ownerPasswordMinLength characters.',
      );
    }
    await ownerAuth.createAccount(
      name: displayName,
      email: normalizedEmail,
      password: password,
    );
    _watchAccountSafety();
    notifyListeners();
    unawaited(_recordLogin());
    _logActivity('account-created');
  }

  Future<void> signIn({required String email, required String password}) async {
    final ownerAuth = _requireOwnerAuth();
    final normalizedEmail = _normalizeEmail(email);
    _validateEmail(normalizedEmail);
    if (password.isEmpty) {
      throw StateError('Password is required.');
    }
    await ownerAuth.signIn(email: normalizedEmail, password: password);
    final uid = signedInAccount?.uid;
    if (uid != null && await _isSwitchedOff(uid)) {
      await ownerAuth.signOut();
      notifyListeners();
      throw StateError(accountDisabledMessage);
    }
    _watchAccountSafety();
    notifyListeners();
    unawaited(_recordLogin());
  }

  /// Changes the seller's name, which is also their nickname in the menu.
  Future<void> updateFullName(String name) async {
    final displayName = _requiredText(
      name,
      'Name',
      maxLength: ownerDisplayNameMaxLength,
    );
    await _requireOwnerAuth().updateDisplayName(displayName);
    notifyListeners();
    _logActivity('name-changed', displayName);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < ownerPasswordMinLength) {
      throw StateError(
        'Choose a password with at least $ownerPasswordMinLength characters.',
      );
    }
    await _requireOwnerAuth().changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    _logActivity('password-changed');
  }

  /// Deletes the seller's shop and items, and their account. The
  /// password is checked first, so nothing is deleted when it is wrong.
  Future<void> deleteAccount({required String password}) async {
    final ownerAuth = _requireOwnerAuth();
    final account = ownerAuth.currentAccount;
    if (account == null) throw StateError('Sign in first.');
    // Check the password before deleting anything.
    await ownerAuth.changePassword(
      currentPassword: password,
      newPassword: password,
    );
    if (shopForOwner(account.email) != null) {
      await deleteShop(ownerEmail: account.email);
    }
    await ownerAuth.deleteAccount(password: password);
    _forgetLoginSession();
    notifyListeners();
  }

  /// Adds this sign-in to the seller's login history, with the town when
  /// the phone's location is allowed. Never blocks or fails the sign-in.
  Future<void> _recordLogin() async {
    final uid = signedInAccount?.uid;
    if (uid == null) return;
    try {
      final findPlace =
          _findLoginPlace ??
          (Firebase.apps.isNotEmpty ? currentLoginPlace : null);
      final place = await findPlace?.call() ?? '';
      final id = await loginHistory.record(
        uid,
        place: place.length > 120 ? place.substring(0, 120) : place,
        device: currentDeviceName(),
      );
      // Signed out while the town was being found.
      if (signedInAccount?.uid != uid) return;
      _watchLoginSession(uid, id);
      await _saveLoginSession(uid, id);
    } catch (error) {
      debugPrint('Login not added to the history: $error');
    }
  }

  /// Signs the seller out. [markEnded] also shows this sign-in as logged
  /// out in the login history; it is off when another device already did.
  Future<void> signOut({bool markEnded = true}) async {
    final uid = signedInAccount?.uid;
    final sessionId = _loginSessionId;
    _forgetLoginSession();
    if (markEnded && uid != null && sessionId != null) {
      // Must run while still signed in; never holds up the sign-out.
      try {
        await loginHistory
            .end(uid, sessionId)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    if (markEnded && uid != null) {
      try {
        await activityLog
            .record(uid, 'signed-out')
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    await _ownerAuth?.signOut();
    _watchAccountSafety();
    notifyListeners();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final ownerAuth = _requireOwnerAuth();
    final normalizedEmail = _normalizeEmail(email);
    _validateEmail(normalizedEmail);
    await ownerAuth.sendPasswordResetEmail(normalizedEmail);
  }

  /// Sends (or resends) the Firebase email-verification message.
  Future<void> sendEmailVerification() async {
    final ownerAuth = _requireOwnerAuth();
    await ownerAuth.sendEmailVerification();
  }

  /// Refreshes the cached account after the owner follows the verification
  /// link, so [isEmailVerified] reflects the change without signing in again.
  Future<void> refreshOwnerAccount() async {
    final ownerAuth = _ownerAuth;
    if (ownerAuth == null) return;
    await ownerAuth.reloadAccount();
    await _syncVerifiedStatus();
    notifyListeners();
  }

  /// Publishes the owner's verified status to their shop once confirmed.
  Future<void> _syncVerifiedStatus() async {
    final account = _ownerAuth?.currentAccount;
    if (account == null || !account.emailVerified) return;

    final shop = shopForOwner(account.email);
    if (shop == null || shop.isVerified) return;

    final verifiedShop = shop.copyWith(isVerified: true);
    final firestore = _firestore;
    if (firestore == null) {
      _replaceShop(verifiedShop);
      return;
    }

    // Firestore rules only accept verified=true when the auth token carries the
    // verified-email claim, so refresh it after the owner confirms their email.
    await _ownerAuth?.refreshIdToken();
    await _shopRef(
      firestore,
      shop.id,
    ).set({'verified': true}, SetOptions(merge: true));
    _shopDocuments[shop.id] = verifiedShop;
    _rebuildShops();
  }

  OwnerAuth _requireOwnerAuth() {
    final ownerAuth = _ownerAuth;
    if (ownerAuth == null) throw const OwnerAuthUnavailableException();
    return ownerAuth;
  }

  /// Ensures the signed-in owner matches [normalizedEmail].
  OwnerAccount _requireSignedInOwner(String normalizedEmail) {
    final account = _ownerAuth?.currentAccount;
    if (account == null) {
      throw StateError('Sign in with your shop owner account first.');
    }
    if (account.email != normalizedEmail) {
      throw StateError('You can only edit the shop for the signed-in account.');
    }
    return account;
  }

  Shop? shopForOwner(String email) {
    final hash = ownerEmailHash(_normalizeEmail(email));
    for (final shop in _shops) {
      if (shop.ownerEmailHash == hash) return shop;
    }
    return null;
  }

  /// Returns the owner's shop, reading it from Firestore when it is not in the
  /// live cache yet (for example right after a cold start and sign-in).
  Future<Shop?> loadShopForOwner(String email) async {
    final cached = shopForOwner(email);
    if (cached != null) return cached;

    final firestore = _firestore;
    if (firestore == null) return null;

    final normalizedEmail = _normalizeEmail(email);
    final account = _ownerAuth?.currentAccount;
    if (account != null && account.email == normalizedEmail) {
      // Owners can read their own unverified shop; direct UID reads also avoid
      // querying by email hash in public data.
      final shop = await _readShop(firestore, account.uid);
      if (shop == null) return null;
      _shopDocuments[shop.id] = shop;
      _productsByShop[shop.id] = shop.products;
      _rebuildShops();
      return shop;
    }

    final snapshot = await _shopsRef(firestore)
        .where('verified', isEqualTo: true)
        .where('ownerEmailHash', isEqualTo: ownerEmailHash(normalizedEmail))
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    final products = await _readProducts(firestore, doc.id);
    final shop = Shop.fromDoc(doc).copyWith(products: products);
    _shopDocuments[doc.id] = shop;
    _productsByShop[doc.id] = products;
    _rebuildShops();
    return shop;
  }

  Future<List<ShopProduct>> _readProducts(
    FirebaseFirestore firestore,
    String shopId,
  ) async {
    final snapshot = await _productsRef(firestore, shopId).get();
    return snapshot.docs
        .map((doc) => ShopProduct.fromMap(doc.id, doc.data()))
        .toList(growable: false);
  }

  Future<void> saveShop({
    required String ownerEmail,
    required String name,
    required String location,
    required String description,
    bool? hasMechanic,
  }) async {
    final normalizedEmail = _normalizeEmail(ownerEmail);
    _validateEmail(normalizedEmail);
    final trimmedName = _requiredText(
      name,
      'Shop name',
      maxLength: _maxNameLength,
    );
    final trimmedLocation = _requiredText(
      location,
      'Location',
      maxLength: _maxLocationLength,
    );
    final trimmedDescription = _optionalText(
      description,
      'Shop information',
      maxLength: _maxShopDescriptionLength,
    );
    final account = _requireSignedInOwner(normalizedEmail);
    final firestore = _firestore;
    final shopId = firestore == null ? normalizedEmail : account.uid;
    final existing =
        shopForOwner(normalizedEmail) ??
        (firestore == null ? null : await _readShop(firestore, account.uid));
    final shop = Shop(
      id: shopId,
      ownerEmailHash: ownerEmailHash(normalizedEmail),
      ownerName: account.displayName.isEmpty
          ? (existing?.ownerName ?? normalizedEmail)
          : account.displayName,
      name: trimmedName,
      location: trimmedLocation,
      description: trimmedDescription,
      products: existing?.products ?? const <ShopProduct>[],
      isVerified: account.emailVerified || (existing?.isVerified ?? false),
      lastEditedAt: DateTime.now().millisecondsSinceEpoch,
      // Saved separately by [setShopBanner]; kept as it is here.
      bannerUrl: existing?.bannerUrl ?? '',
      // Saved separately by [setShopLocation]; kept as it is here.
      latitude: existing?.latitude,
      longitude: existing?.longitude,
      // Kept as it is unless the owner changed the switch.
      hasMechanic: hasMechanic ?? existing?.hasMechanic ?? false,
    );

    _logActivity('shop-saved', shop.name);
    if (firestore == null) {
      _replaceShop(shop);
      return;
    }

    // The rules only accept verified=true when the login token already says
    // the email is verified; refresh it in case it was verified just now.
    if (shop.isVerified) await _ownerAuth?.refreshIdToken();
    await _commit(
      _shopRef(firestore, account.uid).set({
        ...shop.toMap(),
        // Written only when it changes, so every other save stays the same.
        if (shop.hasMechanic != (existing?.hasMechanic ?? false))
          'hasMechanic': shop.hasMechanic,
      }, SetOptions(merge: true)),
    );
    _shopDocuments[account.uid] = shop;
    _productsByShop[account.uid] ??= shop.products;
    _rebuildShops();
  }

  /// Sets the shop picture shown on the shop list and the shop page: uploads
  /// [photo] and saves its link, or removes the picture when [photo] is null.
  /// The shop must already be saved.
  Future<void> setShopBanner({
    required String ownerEmail,
    PickedPhoto? photo,
  }) async {
    final shop = _requireOwnerShop(ownerEmail);
    final url = photo == null
        ? ''
        : _validateImageUrl(
            await uploadProductPhoto(ownerEmail: ownerEmail, photo: photo),
          );
    final editedAt = DateTime.now().millisecondsSinceEpoch;
    final updated = shop.copyWith(bannerUrl: url, lastEditedAt: editedAt);

    final firestore = _firestore;
    if (firestore == null) {
      _replaceShop(updated);
      return;
    }
    await _commit(
      _shopRef(
        firestore,
        shop.id,
      ).update({'bannerUrl': url, 'lastEditedAt': editedAt}),
    );
    _shopDocuments[shop.id] = updated;
    _rebuildShops();
  }

  /// Sets (or, with nulls, removes) the shop's exact spot on the map. Only
  /// the shop's location is saved.
  Future<void> setShopLocation({
    required String ownerEmail,
    double? latitude,
    double? longitude,
  }) async {
    final shop = _requireOwnerShop(ownerEmail);
    final clear = latitude == null || longitude == null;
    if (!clear &&
        (latitude < -90 ||
            latitude > 90 ||
            longitude < -180 ||
            longitude > 180)) {
      throw ArgumentError('That location is not valid.');
    }
    final editedAt = DateTime.now().millisecondsSinceEpoch;
    final updated = clear
        ? shop.copyWith(clearLocation: true, lastEditedAt: editedAt)
        : shop.copyWith(
            latitude: latitude,
            longitude: longitude,
            lastEditedAt: editedAt,
          );

    final firestore = _firestore;
    if (firestore == null) {
      _replaceShop(updated);
      return;
    }
    await _commit(
      _shopRef(firestore, shop.id).update({
        'latitude': clear ? FieldValue.delete() : latitude,
        'longitude': clear ? FieldValue.delete() : longitude,
        'lastEditedAt': editedAt,
      }),
    );
    _shopDocuments[shop.id] = updated;
    _rebuildShops();
  }

  Future<Shop?> _readShop(FirebaseFirestore firestore, String shopId) async {
    final snapshot = await _shopRef(firestore, shopId).get();
    if (!snapshot.exists) return null;
    return Shop.fromDoc(snapshot)
        .copyWith(products: await _readProducts(firestore, shopId));
  }

  Future<void> addProduct({
    required String ownerEmail,
    required String name,
    String category = defaultShopProductCategory,
    String description = '',
    double price = 0,
    int quantity = 0,
    String imageUrl = '',
    List<String> motorcycles = const [],
    List<String> photoUrls = const [],
    String part = '',
    bool isCustomPart = false,
    String brand = '',
    String condition = '',
    bool fitsAll = false,
    String specLabel = '',
    List<FitSpec> specs = const [],
  }) async {
    final shop = _requireOwnerShop(ownerEmail);
    if (shop.products.length >= _maxProductsPerShop) {
      throw StateError(
        'This shop has reached the $_maxProductsPerShop product limit.',
      );
    }
    final trimmedName = _requiredText(
      name,
      'Product name',
      maxLength: _maxNameLength,
    );
    final trimmedCategory = _requiredText(
      category,
      'Category',
      maxLength: _maxCategoryLength,
    );
    final trimmedDescription = _optionalText(
      description,
      'Product information',
      maxLength: _maxProductDescriptionLength,
    );
    _validatePrice(price);
    _validateQuantity(quantity);
    final normalizedImageUrl = _validateImageUrl(imageUrl);
    final cleanMotorcycles = _validateMotorcycles(motorcycles);
    if (photoUrls.length > _maxPhotosPerProduct) {
      throw ArgumentError('Add $_maxPhotosPerProduct photos or fewer.');
    }
    final cleanPhotoUrls = [
      for (final url in photoUrls)
        if (url.trim().isNotEmpty) _validateImageUrl(url),
    ];

    final firestore = _firestore;
    final productId = firestore == null
        ? 'product-${_nextProductId++}'
        : _shopsRef(firestore).doc().id;
    final product = ShopProduct(
      id: productId,
      name: trimmedName,
      category: trimmedCategory,
      description: trimmedDescription,
      price: price,
      quantity: quantity,
      imageUrl: normalizedImageUrl,
      motorcycles: cleanMotorcycles,
      photoUrls: cleanPhotoUrls,
      part: _optionalText(part, 'Part', maxLength: _maxCategoryLength),
      isCustomPart: isCustomPart,
      brand: _optionalText(brand, 'Brand', maxLength: _maxCategoryLength),
      condition: _validateCondition(condition),
      fitsAll: fitsAll,
      specLabel: _optionalText(
        specLabel,
        'Spec',
        maxLength: _maxCategoryLength,
      ),
      specs: _validateSpecs(specs),
    );

    _logActivity('item-added', product.name);
    if (firestore == null) {
      _replaceShop(
        shop.copyWith(
          products: [...shop.products, product],
          lastEditedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      return;
    }

    await _commit(
      _productsRef(firestore, shop.id).doc(productId).set(product.toMap()),
    );
  }

  Future<void> updateProduct({
    required String ownerEmail,
    required String productId,
    required String description,
    required double price,
    required int quantity,
    String? name,
    String? category,
    String? imageUrl,
    List<String>? motorcycles,
    String? brand,
    String? condition,
    bool? fitsAll,
    List<FitSpec>? specs,
  }) async {
    final shop = _requireOwnerShop(ownerEmail);
    final productIndex = shop.products.indexWhere(
      (product) => product.id == productId,
    );
    if (productIndex == -1) {
      throw StateError('This product no longer exists.');
    }

    _validatePrice(price);
    _validateQuantity(quantity);
    final products = [...shop.products];
    final updated = products[productIndex].copyWith(
      name: name == null
          ? null
          : _requiredText(name, 'Product name', maxLength: _maxNameLength),
      category: category == null
          ? null
          : _requiredText(category, 'Category', maxLength: _maxCategoryLength),
      description: _optionalText(
        description,
        'Product information',
        maxLength: _maxProductDescriptionLength,
      ),
      price: price,
      quantity: quantity,
      imageUrl: imageUrl == null ? null : _validateImageUrl(imageUrl),
      motorcycles: motorcycles == null
          ? null
          : _validateMotorcycles(motorcycles),
      brand: brand == null
          ? null
          : _optionalText(brand, 'Brand', maxLength: _maxCategoryLength),
      condition: condition == null ? null : _validateCondition(condition),
      fitsAll: fitsAll,
      specs: specs == null ? null : _validateSpecs(specs),
    );
    products[productIndex] = updated;
    _logActivity('item-edited', updated.name);

    final firestore = _firestore;
    if (firestore == null) {
      _replaceShop(
        shop.copyWith(
          products: products,
          lastEditedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      return;
    }

    await _commit(
      _productsRef(
        firestore,
        shop.id,
      ).doc(productId).set(updated.toMap(), SetOptions(merge: true)),
    );
  }

  Future<void> deleteProduct({
    required String ownerEmail,
    required String productId,
  }) async {
    final shop = _requireOwnerShop(ownerEmail);
    final products = shop.products
        .where((product) => product.id != productId)
        .toList(growable: false);
    if (products.length == shop.products.length) {
      throw StateError('This product no longer exists.');
    }
    _logActivity(
      'item-deleted',
      shop.products.firstWhere((product) => product.id == productId).name,
    );

    final firestore = _firestore;
    if (firestore == null) {
      _replaceShop(
        shop.copyWith(
          products: products,
          lastEditedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      return;
    }

    await _commit(_productsRef(firestore, shop.id).doc(productId).delete());
  }

  Future<void> deleteShop({required String ownerEmail}) async {
    final normalizedEmail = _normalizeEmail(ownerEmail);
    _requireSignedInOwner(normalizedEmail);
    final shop = shopForOwner(normalizedEmail);
    if (shop == null) {
      throw StateError('There is no shop profile to delete.');
    }

    final firestore = _firestore;
    if (firestore != null) {
      final products =
          _productsByShop[shop.id] ?? await _readProducts(firestore, shop.id);
      await _deleteShopDocuments(shop.id, products);
      _productSubscriptions.remove(shop.id)?.cancel();
      _shopDocuments.remove(shop.id);
      _productsByShop.remove(shop.id);
      _rebuildShops();
      return;
    }

    _shops.removeWhere((item) => item.id == shop.id);
    notifyListeners();
  }

  /// Deletes every product document in batches, then the shop document.
  Future<void> _deleteShopDocuments(
    String shopId,
    List<ShopProduct> products,
  ) async {
    final firestore = _firestore!;
    final shopRef = _shopRef(firestore, shopId);
    final productsRef = _productsRef(firestore, shopId);
    final batches = <WriteBatch>[];
    var batch = firestore.batch();
    var pending = 0;

    for (final product in products) {
      batch.delete(productsRef.doc(product.id));
      pending++;
      if (pending == _firestoreBatchLimit) {
        batches.add(batch);
        batch = firestore.batch();
        pending = 0;
      }
    }

    batch.delete(shopRef);
    batches.add(batch);

    for (final item in batches) {
      await item.commit();
    }
  }

  Shop _requireOwnerShop(String ownerEmail) {
    final normalizedEmail = _normalizeEmail(ownerEmail);
    _requireSignedInOwner(normalizedEmail);
    final shop = shopForOwner(normalizedEmail);
    if (shop == null) {
      throw StateError('Create your shop profile before adding products.');
    }
    return shop;
  }

  void purgeStaleShops() {
    final cutoff = DateTime.now()
        .subtract(_staleShopMaxAge)
        .millisecondsSinceEpoch;
    final firestore = _firestore;
    if (firestore == null) {
      final shopsBeforePurge = _shops.length;
      _shops.removeWhere((shop) => _isStale(shop, cutoff));
      if (_shops.length != shopsBeforePurge) notifyListeners();
      return;
    }
    final account = _ownerAuth?.currentAccount;
    if (account == null) return;
    final hash = ownerEmailHash(account.email);
    final stale = _shops
        .where((shop) => shop.ownerEmailHash == hash && _isStale(shop, cutoff))
        .toList(growable: false);
    if (stale.isNotEmpty) {
      // Purge runs in the background on launch, so failures are retried then.
      deleteShop(ownerEmail: account.email).catchError((_) {});
    }
  }

  static bool _isStale(Shop shop, int cutoff) {
    final lastEditedAt = shop.lastEditedAt ?? 0;
    return lastEditedAt > 0 && lastEditedAt < cutoff;
  }

  void _replaceShop(Shop shop) {
    final index = _shops.indexWhere((item) => item.id == shop.id);
    if (index == -1) {
      _shops.add(shop);
    } else {
      _shops[index] = shop;
    }
    notifyListeners();
  }

  void _seedDemoData() {
    _shops.add(
      Shop(
        id: 'demo@motoscan.test',
        ownerEmailHash: ownerEmailHash('demo@motoscan.test'),
        ownerName: 'MotoScan Demo Owner',
        name: 'MotoScan Demo Parts',
        location: 'Quezon City, Metro Manila',
        description: 'Sample motorcycle parts and accessories. Contact the shop to confirm fit and availability.',
        isVerified: true,
        products: const [
          ShopProduct(
            id: 'demo-phone-holder',
            name: 'Universal phone holder',
            category: 'Accessories',
            description:
                'Handlebar-mounted phone holder with an adjustable clamp.',
            price: 450,
            quantity: 8,
            imageAsset:
                'assets/accessories/phone_holder-handlebar_phone_holder.jpg',
          ),
          ShopProduct(
            id: 'demo-tire',
            name: 'Tubeless tire 90/90-17',
            category: defaultShopProductCategory,
            description: 'Everyday road tire. Confirm the size is compatible with your motorcycle.',
            price: 1850,
            quantity: 4,
            imageAsset: 'assets/maintenance/tires-tubeless_tire.jpg',
          ),
          ShopProduct(
            id: 'demo-engine-oil',
            name: 'Motorcycle engine oil 1 L',
            category: 'Maintenance',
            description: 'Sample listing. Check your motorcycle manual for the correct oil specification.',
            price: 320,
            quantity: 0,
            imageAsset: 'assets/maintenance/engine_oil-10w_40.jpg',
          ),
        ],
      ),
    );
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static void _validateEmail(String email) {
    if (!isValidOwnerEmail(email)) {
      throw StateError('Enter a valid email address.');
    }
  }

  static String _requiredText(
    String value,
    String label, {
    required int maxLength,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw StateError('$label is required.');
    }
    _validateLength(trimmed, label, maxLength);
    return trimmed;
  }

  static String _optionalText(
    String value,
    String label, {
    required int maxLength,
  }) {
    final trimmed = value.trim();
    _validateLength(trimmed, label, maxLength);
    return trimmed;
  }

  static void _validateLength(String value, String label, int maxLength) {
    if (value.length > maxLength) {
      throw StateError('$label must be $maxLength characters or fewer.');
    }
  }

  static void _validatePrice(double price) {
    if (!price.isFinite || price < 0) {
      throw StateError('Enter a valid price of zero or more.');
    }
  }

  static void _validateQuantity(int quantity) {
    if (quantity < 0) {
      throw StateError('Enter a quantity of zero or more.');
    }
  }

  static String _validateImageUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw StateError('Enter a valid http(s) image URL.');
    }
    return trimmed;
  }

  @override
  void dispose() {
    _shopsSubscription?.cancel();
    _authStateSubscription?.cancel();
    _loginSessionSubscription?.cancel();
    _adminSubscription?.cancel();
    _disabledSubscription?.cancel();
    for (final subscription in _productSubscriptions.values) {
      subscription.cancel();
    }
    _productSubscriptions.clear();
    super.dispose();
  }
}
