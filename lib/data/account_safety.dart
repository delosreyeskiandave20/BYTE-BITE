import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// The kinds of account activity that are recorded, with the words shown
/// for each (English; also the translation keys).
const activityKinds = {
  'account-created': 'Account created',
  'name-changed': 'Name changed',
  'password-changed': 'Password changed',
  'signed-out': 'Logged out',
  'device-logged-out': 'Another device logged out',
  'shop-saved': 'Shop details saved',
  'item-added': 'Item added',
  'item-edited': 'Item edited',
  'item-deleted': 'Item deleted',
};

/// One important change to a seller account or its shop: what, and when.
@immutable
class ActivityRecord {
  const ActivityRecord({
    required this.kind,
    required this.at,
    this.detail = '',
  });

  factory ActivityRecord.fromMap(Map<String, dynamic> map) {
    final at = map['at'];
    return ActivityRecord(
      kind: map['kind'] as String? ?? '',
      at: at is Timestamp ? at.toDate() : DateTime.now(),
      detail: map['detail'] as String? ?? '',
    );
  }

  /// One of the keys of [activityKinds].
  final String kind;
  final DateTime at;

  /// What it was about, e.g. the item's name. Never a password.
  final String detail;

  /// The words for [kind]; unknown kinds show as they are.
  String get label => activityKinds[kind] ?? kind;
}

/// Where account activity is kept: Firestore in the app, memory in tests
/// and previews without Firebase.
abstract class ActivityLog {
  /// Adds an entry for [uid]; the server sets its time.
  Future<void> record(String uid, String kind, {String detail = ''});

  /// The newest entries for [uid] first.
  Stream<List<ActivityRecord>> watch(String uid);
}

/// Entries under owners/{uid}/activity. Only the seller (and an admin) can
/// read them, and nobody can change or remove one (see firestore.rules).
class FirestoreActivityLog implements ActivityLog {
  FirestoreActivityLog(this._firestore);

  final FirebaseFirestore _firestore;

  /// How many of the latest entries are shown.
  static const shown = 100;

  CollectionReference<Map<String, dynamic>> _activity(String uid) =>
      _firestore.collection('owners').doc(uid).collection('activity');

  @override
  Future<void> record(String uid, String kind, {String detail = ''}) =>
      _activity(uid).add({
        'at': FieldValue.serverTimestamp(),
        'kind': kind,
        'detail': detail.length > 200 ? detail.substring(0, 200) : detail,
      });

  @override
  Stream<List<ActivityRecord>> watch(String uid) => _activity(uid)
      .orderBy('at', descending: true)
      .limit(shown)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs) ActivityRecord.fromMap(doc.data()),
        ],
      );
}

class InMemoryActivityLog implements ActivityLog {
  final _records = <String, List<ActivityRecord>>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Future<void> record(String uid, String kind, {String detail = ''}) async {
    (_records[uid] ??= []).insert(
      0,
      ActivityRecord(kind: kind, at: DateTime.now(), detail: detail),
    );
    _changes.add(null);
  }

  @override
  Stream<List<ActivityRecord>> watch(String uid) async* {
    yield List.unmodifiable(_records[uid] ?? const []);
    yield* _changes.stream.map(
      (_) => List.unmodifiable(_records[uid] ?? const []),
    );
  }
}

/// A problem report as the admin reads it.
@immutable
class AdminReport {
  const AdminReport({
    required this.category,
    required this.message,
    required this.at,
    this.device = '',
    this.appVersion = '',
  });

  final String category;
  final String message;
  final DateTime at;
  final String device;
  final String appVersion;
}

/// A seller, as the admin lists them.
@immutable
class AdminSeller {
  const AdminSeller({
    required this.uid,
    required this.shopName,
    required this.ownerName,
    required this.verified,
  });

  final String uid;
  final String shopName;
  final String ownerName;
  final bool verified;
}

/// Who is an admin, which seller accounts are switched off, and what only
/// an admin may read. Firestore in the app; memory in tests.
///
/// An admin is an account with a document at `admins/{uid}`, which can only
/// be created in the Firebase console. A switched-off seller has a document
/// at `disabledSellers/{uid}`, written by an admin; the security rules then
/// refuse that seller's changes and the app signs them out.
abstract class AdminAccess {
  /// Whether [uid] is an admin, now and as it changes.
  Stream<bool> watchAdmin(String uid);

  /// Whether the seller [uid] is switched off, now and as it changes.
  Stream<bool> watchDisabled(String uid);

  /// Whether the seller [uid] is switched off right now.
  Future<bool> isDisabled(String uid);

  /// Switches the seller [uid] off or back on. [adminUid] is recorded.
  Future<void> setDisabled(
    String uid, {
    required bool disabled,
    required String adminUid,
  });

  /// The UIDs of every switched-off seller.
  Stream<Set<String>> watchDisabledSellers();

  /// The newest problem reports first.
  Stream<List<AdminReport>> watchReports();

  /// Every shop's owner, verified or not, by shop name.
  Stream<List<AdminSeller>> watchSellers();
}

class FirestoreAdminAccess implements AdminAccess {
  FirestoreAdminAccess(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _disabled =>
      _firestore.collection('disabledSellers');

  @override
  Stream<bool> watchAdmin(String uid) => _firestore
      .collection('admins')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists);

  @override
  Stream<bool> watchDisabled(String uid) =>
      _disabled.doc(uid).snapshots().map((doc) => doc.exists);

  @override
  Future<bool> isDisabled(String uid) async =>
      (await _disabled.doc(uid).get()).exists;

  @override
  Future<void> setDisabled(
    String uid, {
    required bool disabled,
    required String adminUid,
  }) {
    final doc = _disabled.doc(uid);
    return disabled
        ? doc.set({'at': FieldValue.serverTimestamp(), 'by': adminUid})
        : doc.delete();
  }

  @override
  Stream<Set<String>> watchDisabledSellers() => _disabled.snapshots().map(
    (snapshot) => {for (final doc in snapshot.docs) doc.id},
  );

  @override
  Stream<List<AdminReport>> watchReports() => _firestore
      .collection('reports')
      .orderBy('at', descending: true)
      .limit(100)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            AdminReport(
              category: doc.data()['category'] as String? ?? '',
              message: doc.data()['message'] as String? ?? '',
              at: switch (doc.data()['at']) {
                final Timestamp at => at.toDate(),
                _ => DateTime.now(),
              },
              device: doc.data()['device'] as String? ?? '',
              appVersion: doc.data()['appVersion'] as String? ?? '',
            ),
        ],
      );

  @override
  Stream<List<AdminSeller>> watchSellers() =>
      _firestore.collection('shops').snapshots().map((snapshot) {
        final sellers = [
          for (final doc in snapshot.docs)
            AdminSeller(
              uid: doc.id,
              shopName: doc.data()['name'] as String? ?? '',
              ownerName: doc.data()['ownerName'] as String? ?? '',
              verified: doc.data()['verified'] == true,
            ),
        ];
        sellers.sort(
          (a, b) =>
              a.shopName.toLowerCase().compareTo(b.shopName.toLowerCase()),
        );
        return sellers;
      });
}

class InMemoryAdminAccess implements AdminAccess {
  InMemoryAdminAccess({Set<String>? admins, List<AdminSeller>? sellers})
    : admins = admins ?? {},
      sellers = sellers ?? [];

  /// UIDs that are admins.
  final Set<String> admins;
  final List<AdminSeller> sellers;
  final reports = <AdminReport>[];
  final _disabled = <String>{};
  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<bool> watchAdmin(String uid) => _watch(() => admins.contains(uid));

  @override
  Stream<bool> watchDisabled(String uid) =>
      _watch(() => _disabled.contains(uid));

  @override
  Future<bool> isDisabled(String uid) async => _disabled.contains(uid);

  @override
  Future<void> setDisabled(
    String uid, {
    required bool disabled,
    required String adminUid,
  }) async {
    disabled ? _disabled.add(uid) : _disabled.remove(uid);
    _changes.add(null);
  }

  @override
  Stream<Set<String>> watchDisabledSellers() => _watch(() => {..._disabled});

  @override
  Stream<List<AdminReport>> watchReports() =>
      _watch(() => List.unmodifiable(reports));

  @override
  Stream<List<AdminSeller>> watchSellers() =>
      _watch(() => List.unmodifiable(sellers));
}
