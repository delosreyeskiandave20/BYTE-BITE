import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'pin_address.dart';

/// One sign-in to a seller account: when, roughly where, and on what.
@immutable
class LoginRecord {
  const LoginRecord({
    required this.at,
    this.id = '',
    this.place = '',
    this.device = '',
    this.endedAt,
  });

  factory LoginRecord.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final at = map['at'];
    final endedAt = map['endedAt'];
    return LoginRecord(
      id: id,
      at: at is Timestamp ? at.toDate() : DateTime.now(),
      place: map['place'] as String? ?? '',
      device: map['device'] as String? ?? '',
      endedAt: endedAt is Timestamp ? endedAt.toDate() : null,
    );
  }

  /// Names this sign-in, so it can be logged out from another device.
  final String id;

  final DateTime at;

  /// When this sign-in was logged out; null while it may still be signed in.
  final DateTime? endedAt;

  bool get isEnded => endedAt != null;

  /// The town or city, e.g. "Oroquieta City, Misamis Occidental"; empty when
  /// the location could not be found. Exact coordinates are never kept.
  final String place;

  /// "Android", "iPhone" or "Web".
  final String device;
}

/// Where sign-ins are kept: Firestore in the app, memory in tests and
/// previews without Firebase.
abstract class LoginHistory {
  /// Adds a sign-in for [uid] and returns its id; the server sets its time.
  Future<String> record(
    String uid, {
    required String place,
    required String device,
  });

  /// The newest sign-ins for [uid] first.
  Stream<List<LoginRecord>> watch(String uid);

  /// Logs out the sign-in [id]: the device that made it signs itself out
  /// the next time the app is open there with internet.
  Future<void> end(String uid, String id);

  /// Whether the sign-in [id] has been logged out, now and as it changes.
  Stream<bool> watchEnded(String uid, String id);
}

/// Sign-ins under owners/{uid}/logins. Only the owner can read them; the
/// only change allowed is marking one logged out, once (see
/// firestore.rules).
class FirestoreLoginHistory implements LoginHistory {
  FirestoreLoginHistory(this._firestore);

  final FirebaseFirestore _firestore;

  /// How many of the latest sign-ins are shown.
  static const shown = 50;

  CollectionReference<Map<String, dynamic>> _logins(String uid) =>
      _firestore.collection('owners').doc(uid).collection('logins');

  @override
  Future<String> record(
    String uid, {
    required String place,
    required String device,
  }) async {
    final doc = await _logins(uid).add({
      'at': FieldValue.serverTimestamp(),
      'place': place,
      'device': device,
    });
    return doc.id;
  }

  @override
  Future<void> end(String uid, String id) =>
      _logins(uid).doc(id).update({'endedAt': FieldValue.serverTimestamp()});

  @override
  Stream<bool> watchEnded(String uid, String id) =>
      _logins(uid)
          .doc(id)
          .snapshots()
          // A pending local write has no server time yet but is still ended.
          .map((doc) => doc.data()?.containsKey('endedAt') ?? false);

  @override
  Stream<List<LoginRecord>> watch(String uid) =>
      _logins(uid)
          .orderBy('at', descending: true)
          .limit(shown)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                LoginRecord.fromMap(doc.data(), id: doc.id),
            ],
          );
}

class InMemoryLoginHistory implements LoginHistory {
  final _records = <String, List<LoginRecord>>{};
  final _changes = StreamController<void>.broadcast();
  var _nextId = 0;

  @override
  Future<String> record(
    String uid, {
    required String place,
    required String device,
  }) async {
    final id = 'login-${_nextId++}';
    (_records[uid] ??= []).insert(
      0,
      LoginRecord(id: id, at: DateTime.now(), place: place, device: device),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> end(String uid, String id) async {
    final records = _records[uid] ?? [];
    final index = records.indexWhere((r) => r.id == id && !r.isEnded);
    if (index < 0) return;
    final old = records[index];
    records[index] = LoginRecord(
      id: old.id,
      at: old.at,
      place: old.place,
      device: old.device,
      endedAt: DateTime.now(),
    );
    _changes.add(null);
  }

  @override
  Stream<List<LoginRecord>> watch(String uid) async* {
    yield List.unmodifiable(_records[uid] ?? const []);
    yield* _changes.stream.map(
      (_) => List.unmodifiable(_records[uid] ?? const []),
    );
  }

  @override
  Stream<bool> watchEnded(String uid, String id) =>
      watch(uid).map((records) => records.any((r) => r.id == id && r.isEnded));
}

/// The kind of device this app runs on, for the login list.
String currentDeviceName() {
  if (kIsWeb) return 'Web';
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => 'Android',
    TargetPlatform.iOS => 'iPhone',
    TargetPlatform.windows => 'Windows',
    TargetPlatform.macOS => 'Mac',
    _ => 'Device',
  };
}

/// The town where the phone is now, for the login history: asks for
/// location permission, finds the phone, and looks up only the town's name.
/// Null when location is off or not allowed, or the town is unknown.
Future<String?> currentLoginPlace() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        // A town is enough; this is quicker and kinder to the battery.
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return await lookUpPlaceName(LatLng(position.latitude, position.longitude));
  } catch (_) {
    return null;
  }
}
