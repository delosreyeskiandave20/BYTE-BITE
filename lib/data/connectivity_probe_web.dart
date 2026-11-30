import 'dart:js_interop';

@JS('navigator.onLine')
external bool get _navigatorOnLine;

/// Web: the browser's own online flag. (A request to another site would be
/// blocked by the browser's cross-site rules, so the flag is used instead.)
Future<bool> hasInternet() async => _navigatorOnLine;
