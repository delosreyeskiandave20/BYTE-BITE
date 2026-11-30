import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<void>? _loading;

/// Website: adds Google's map script to the page once, with [apiKey].
Future<void> loadGoogleMaps(String apiKey) {
  return _loading ??= () {
    final done = Completer<void>();
    final script = web.HTMLScriptElement()
      ..src =
          'https://maps.googleapis.com/maps/api/js?key='
          '${Uri.encodeQueryComponent(apiKey)}&loading=async'
      ..async = true;
    script.onload = ((web.Event _) => done.complete()).toJS;
    script.onerror = ((web.Event _) {
      _loading = null; // let a later map try again
      done.completeError(StateError('Google Maps could not load.'));
    }).toJS;
    web.document.head!.append(script);
    return done.future;
  }();
}
