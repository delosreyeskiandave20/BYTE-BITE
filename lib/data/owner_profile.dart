import 'package:cloud_firestore/cloud_firestore.dart';

/// The longest nickname allowed.
const ownerNicknameMaxLength = 30;

/// Where a seller's nickname is kept: owners/{uid} in Firestore, so it
/// follows the seller to other phones. In memory for tests and previews.
abstract class OwnerProfileStore {
  Future<String?> nickname(String uid);
  Future<void> setNickname(String uid, String nickname);

  /// Removes the profile, when the account is deleted.
  Future<void> delete(String uid);
}

class FirestoreOwnerProfileStore implements OwnerProfileStore {
  FirestoreOwnerProfileStore(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('owners').doc(uid);

  @override
  Future<String?> nickname(String uid) async {
    final snapshot = await _doc(uid).get();
    final value = snapshot.data()?['nickname'];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  @override
  Future<void> setNickname(String uid, String nickname) =>
      _doc(uid).set({'nickname': nickname});

  @override
  Future<void> delete(String uid) => _doc(uid).delete();
}

class InMemoryOwnerProfileStore implements OwnerProfileStore {
  final _nicknames = <String, String>{};

  @override
  Future<String?> nickname(String uid) async => _nicknames[uid];

  @override
  Future<void> setNickname(String uid, String nickname) async =>
      _nicknames[uid] = nickname;

  @override
  Future<void> delete(String uid) async => _nicknames.remove(uid);
}
