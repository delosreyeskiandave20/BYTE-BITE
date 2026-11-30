import 'dart:async';

import 'package:flutter/foundation.dart';

import 'connectivity_probe_io.dart'
    if (dart.library.js_interop) 'connectivity_probe_web.dart'
    as probe;

/// Online / offline mode.
///
/// MotoScan's parts library, catalogs and motorcycle specs are bundled in the
/// app, so they work offline. Only the shop (live stock, prices, chat, the
/// seller dashboard) and AI scanning need the internet. This watches the
/// connection so those screens can say "you're offline" instead of spinning
/// or showing a confusing error.
class Connectivity extends ChangeNotifier {
  Connectivity({
    Future<bool> Function()? probe,
    this.onlineInterval = const Duration(seconds: 20),
    this.offlineInterval = const Duration(seconds: 5),
  }) : _probe = probe ?? _defaultProbe;

  static Future<bool> _defaultProbe() => probe.hasInternet();

  final Future<bool> Function() _probe;

  /// How often the connection is re-checked while online / offline. Offline
  /// checks run more often so the shop comes back quickly.
  final Duration onlineInterval;
  final Duration offlineInterval;

  /// Longest the "Back online · Loading…" step may last before online mode
  /// shows anyway.
  static const maxReconnectTime = Duration(seconds: 10);

  bool _hasInternet = true;
  bool _isReconnecting = false;
  Timer? _timer;
  Timer? _reconnectTimer;
  bool _started = false;
  Future<bool>? _checking;

  /// Whether the device can reach the internet right now. Starts true so
  /// nothing shows "offline" before the first check has finished.
  bool get hasInternet => _hasInternet;

  /// Online mode is on: internet is back AND the shop has finished
  /// refreshing. Online-only features (the Shop tab, Buy and Find in shop
  /// buttons) show only then.
  bool get isOnline => _hasInternet && !_isReconnecting;

  /// The internet just came back and the app is refreshing the shop before
  /// switching to online mode.
  bool get isReconnecting => _isReconnecting;

  /// Starts watching the connection. Called once from `main()`; widget tests
  /// never start it, so they stay online without touching the network.
  void start() {
    if (_started) return;
    _started = true;
    check();
  }

  /// Checks the connection now (e.g. from a "Try again" button) and returns
  /// whether the device is online.
  Future<bool> check() {
    return _checking ??= _runCheck().whenComplete(() => _checking = null);
  }

  Future<bool> _runCheck() async {
    bool online;
    try {
      online = await _probe();
    } catch (_) {
      online = false;
    }
    _set(online, reconnect: true);
    if (_started) {
      _timer?.cancel();
      _timer = Timer(online ? onlineInterval : offlineInterval, check);
    }
    return online;
  }

  /// Ends the "Back online · Loading…" step and turns online mode on. The
  /// app calls this once the shop has refreshed.
  void finishReconnecting() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    if (!_isReconnecting) return;
    _isReconnecting = false;
    notifyListeners();
  }

  /// Sets the mode directly. For widget tests; [reconnect] also runs the
  /// "Back online · Loading…" step when going online.
  @visibleForTesting
  void setOnline(bool online, {bool reconnect = false}) =>
      _set(online, reconnect: reconnect);

  void _set(bool online, {required bool reconnect}) {
    if (online == _hasInternet) return;
    if (online && reconnect) {
      _isReconnecting = true;
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(maxReconnectTime, finishReconnecting);
    } else {
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _isReconnecting = false;
    }
    _hasInternet = online;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _reconnectTimer?.cancel();
    super.dispose();
  }
}

/// The app-wide connection watcher.
final connectivity = Connectivity();
