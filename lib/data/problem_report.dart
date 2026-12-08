import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_bootstrap.dart';
import 'chat.dart';
import 'login_history.dart' show currentDeviceName;

/// The kinds of problem a user can report.
const reportCategories = {
  'bug': 'Something is not working',
  'wrong-info': 'Wrong part or size information',
  'shop': 'A problem with a shop',
  'security': 'Security or account problem',
  'other': 'Something else',
};

/// A problem report from a user.
@immutable
class ProblemReport {
  const ProblemReport({
    required this.category,
    required this.message,
    this.appVersion = '',
  });

  /// One of the keys of [reportCategories].
  final String category;
  final String message;
  final String appVersion;
}

/// Sends a report; swappable for tests.
typedef ReportSender = Future<void> Function(ProblemReport report);

/// Saves [report] to the `reports` list in Firebase, where the team reads it
/// in the Firebase console. Signs in the anonymous guest account first (the
/// one buyers use for chat), so reports need no account.
Future<void> sendProblemReport(ProblemReport report) async {
  if (!FirebaseBootstrap.isInitialized) {
    throw StateError('Reports need the online app.');
  }
  final uid = await ChatService.shared.backend.signInAsGuest();
  final app = FirebaseBootstrap.chatApp ?? Firebase.app();
  await FirebaseFirestore.instanceFor(app: app).collection('reports').add({
    'category': report.category,
    'message': report.message.trim(),
    'at': FieldValue.serverTimestamp(),
    'uid': uid,
    'device': currentDeviceName(),
    'appVersion': report.appVersion,
  });
}
