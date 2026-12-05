import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'pin_address.dart';

/// One sign-in to a seller account: when, roughly where, and on what.
@immutable
class LoginRecord {
  const LoginRecord({required this.at, this.place = '', this.device = ''});

  factory LoginRecord.fromMap(Map<String, dynamic> map) {
    final at = map['at'];
    return LoginRecord(
      at: at is Timestamp ? at.toDate() : DateTime.now(),
      place: map['place'] as String? ?? '',
      device: map['device'] as String? ?? '',
    );
  }

  final DateTime at;

  /// The town or city, e.g. "Oroquieta City, Misamis Occidental"; empty when
  /// the location could not be found. Exact coordinates are never kept.
  final String place;

  /// "Android", "iPhone" or "Web".
  final String device;
}

/// Where sign-ins are kept: Firestore in the app, memory in tests and
/// previews without Firebase.
abstract class LoginHistory {
  /// Adds a sign-in for [uid]; the server sets its time.
  Future<void> record(
    String uid, {
    required String place,
    required String device,
  });

  /// The newest sign-ins for [uid] first.
  Stream<List<LoginRecord>> watch(String uid);
}

/// Sign-ins under owners/{uid}/logins. Only the owner can read them, and
/// nobody can change or remove one (see firestore.rules).
class FirestoreLoginHistory implements LoginHistory {
  FirestoreLoginHistory(this._firestore);

  final FirebaseFirestore _firestore;

  /// How many of the latest sign-ins are shown.
  static const shown = 50;

  CollectionReference<Map<String, dynamic>> _logins(String uid) =>
      _firestore.collection('owners').doc(uid).collection('logins');

  @override
  Future<void> record(
    String uid, {
    required String place,
    required String device,
  }) => _logins(
    uid,
  ).add({'at': FieldValue.serverTimestamp(), 'place': place, 'device': device});

  @override
  Stream<List<LoginRecord>> watch(String uid) => _logins(uid)
      .orderBy('at', descending: true)
      .limit(shown)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs) LoginRecord.fromMap(doc.data()),
        ],
      );
}

class InMemoryLoginHistory implements LoginHistory {
  final _records = <String, List<LoginRecord>>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Future<void> record(
    String uid, {
    required String place,
    required String device,
  }) async {
    (_records[uid] ??= []).insert(
      0,
      LoginRecord(at: DateTime.now(), place: place, device: device),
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
