import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/connectivity.dart';
import 'data/saved_shop.dart';
import 'data/scan_history.dart';
import 'firebase_bootstrap.dart';
import 'l10n/app_language.dart';

export 'app.dart' show MotoScanApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Online / offline mode: the shop needs internet, everything else works
  // offline.
  connectivity.start();
  // English, Filipino or Cebuano, as the user last chose.
  await appLanguage.load();
  // Parts scanned before, kept on the phone.
  await scanHistory.load();
  // The last-viewed shop, kept for showing at the counter without signal.
  unawaited(savedShop.start());
  await FirebaseBootstrap.initialize();
  runApp(const MotoScanApp(showWelcome: true));
}
