import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'misamis_occidental_places.dart';
import 'shop_address.dart';

/// What the address lookup found at a shop's map pin.
class PinAddress {
  const PinAddress.found(ShopAddress this.address) : outsideProvince = false;
  const PinAddress.outsideProvince() : address = null, outsideProvince = true;
  const PinAddress.unknown() : address = null, outsideProvince = false;

  /// The city or municipality, and the barangay and purok when known.
  final ShopAddress? address;

  /// The pin is not in Misamis Occidental.
  final bool outsideProvince;
}

/// Finds the address at a map pin; swappable for tests.
typedef PinAddressLookup = Future<PinAddress> Function(LatLng point);

/// Looks up the address at [point] from OpenStreetMap data. Only the shop's
/// pin is sent. Apps ask Nominatim (the most detail); browsers cannot read
/// Nominatim's answers, so the web app, and apps when Nominatim fails, ask
/// Photon. Unknown when offline.
Future<PinAddress> lookUpPinAddress(LatLng point, {http.Client? client}) async {
  final cacheKey =
      '${point.latitude.toStringAsFixed(6)},${point.longitude.toStringAsFixed(6)}';
  if (_found[cacheKey] case final known?) return known;
  final httpClient = client ?? http.Client();
  try {
    var found = kIsWeb
        ? const PinAddress.unknown()
        : await _fromNominatim(httpClient, point);
    if (found.address == null && !found.outsideProvince) {
      found = await _fromPhoton(httpClient, point);
    }
    // Only answers are kept; a failed lookup is tried again next time.
    if (found.address != null || found.outsideProvince) {
      _found[cacheKey] = found;
    }
    return found;
  } finally {
    if (client == null) httpClient.close();
  }
}

Future<PinAddress> _fromNominatim(http.Client client, LatLng point) async {
  final address = await _nominatimAddress(client, point);
  return address == null
      ? const PinAddress.unknown()
      : pinAddressFromOsm(address);
}

Future<PinAddress> _fromPhoton(http.Client client, LatLng point) async {
  final properties = await _photonProperties(client, point);
  return properties == null
      ? const PinAddress.unknown()
      : pinAddressFromPhoton(properties);
}

/// Nominatim's address parts at [point], or null when it could not answer.
Future<Map<String, dynamic>?> _nominatimAddress(
  http.Client client,
  LatLng point,
) async {
  final body = await _getJson(
    client,
    Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': point.latitude.toStringAsFixed(6),
      'lon': point.longitude.toStringAsFixed(6),
      'zoom': '18',
      'addressdetails': '1',
      'accept-language': 'en',
    }),
  );
  final address = body is Map<String, dynamic> ? body['address'] : null;
  return address is Map<String, dynamic> ? address : null;
}

/// Photon's description of [point], or null when it could not answer.
Future<Map<String, dynamic>?> _photonProperties(
  http.Client client,
  LatLng point,
) async {
  final body = await _getJson(
    client,
    Uri.https('photon.komoot.io', '/reverse', {
      'lat': point.latitude.toStringAsFixed(6),
      'lon': point.longitude.toStringAsFixed(6),
      'lang': 'en',
    }),
  );
  final features = body is Map<String, dynamic> ? body['features'] : null;
  if (features is! List || features.isEmpty) return null;
  final properties = (features.first as Map<String, dynamic>)['properties'];
  return properties is Map<String, dynamic> ? properties : null;
}

/// The town or city and province at [point], anywhere, e.g. "Oroquieta
/// City, Misamis Occidental"; null when it cannot be found. Used for the
/// seller's login history, which keeps only this name, never coordinates.
Future<String?> lookUpPlaceName(LatLng point, {http.Client? client}) async {
  final httpClient = client ?? http.Client();
  try {
    var osm = kIsWeb ? null : await _nominatimAddress(httpClient, point);
    if (osm == null) {
      final photon = await _photonProperties(httpClient, point);
      if (photon != null) {
        osm = {
          'city': ?photon['city'],
          'county': ?photon['county'],
          'state': ?photon['state'],
        };
      }
    }
    return osm == null ? null : placeNameFromOsm(osm);
  } finally {
    if (client == null) httpClient.close();
  }
}

/// "Town, Province" from OpenStreetMap address parts. Towns in Misamis
/// Occidental get their official names.
@visibleForTesting
String? placeNameFromOsm(Map<String, dynamic> osm) {
  String? text(String key) {
    final value = osm[key];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  final town =
      pinAddressFromOsm(osm).address?.city ??
      text('city') ??
      text('town') ??
      text('municipality') ??
      text('village') ??
      text('county');
  final province = text('state') ?? text('province') ?? text('region');
  final parts = {?town, ?province};
  return parts.isEmpty ? null : parts.join(', ');
}

/// Reads a Photon answer like an OpenStreetMap address.
@visibleForTesting
PinAddress pinAddressFromPhoton(Map<String, dynamic> properties) =>
    pinAddressFromOsm({
      'state': ?properties['state'],
      'city': ?properties['city'],
      'county': ?properties['county'],
      'quarter': ?properties['district'],
      'neighbourhood': ?properties['locality'],
    });

/// The decoded JSON at [uri], or null when it could not be read.
Future<Object?> _getJson(http.Client client, Uri uri) async {
  try {
    final response = await client
        .get(
          uri,
          // Browsers set their own User-Agent; apps must name themselves.
          headers: kIsWeb
              ? const {}
              : const {'User-Agent': 'MotoScan/1.0 (shop address lookup)'},
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) return null;
    return jsonDecode(response.body);
  } catch (_) {
    return null;
  }
}

/// Addresses already looked up, by pin.
final _found = <String, PinAddress>{};

/// Matches an OpenStreetMap address to the official city, barangay and purok
/// names, so the written address always agrees with the map pin.
@visibleForTesting
PinAddress pinAddressFromOsm(Map<String, dynamic> osm) {
  String? text(String key) {
    final value = osm[key];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  final state = text('state') ?? text('province');
  if (state != null && _plain(state) != _plain(shopProvince)) {
    return const PinAddress.outsideProvince();
  }

  final city = _matchCity([
    for (final key in ['city', 'town', 'municipality', 'village', 'county'])
      ?text(key),
  ]);
  if (city == null) return const PinAddress.unknown();

  final barangays = misamisOccidentalBarangays[city]!;
  String? barangay;
  String purok = '';
  for (final key in [
    'quarter',
    'suburb',
    'village',
    'neighbourhood',
    'hamlet',
    'residential',
  ]) {
    final value = text(key);
    if (value == null) continue;
    if (purok.isEmpty &&
        RegExp(r'^purok\b', caseSensitive: false).hasMatch(value)) {
      purok = value;
      continue;
    }
    barangay ??= _matchBarangay(value, barangays);
  }
  return PinAddress.found(
    ShopAddress(purok: purok, barangay: barangay, city: city),
  );
}

/// "City of Ozamiz", "Ozamis City" and "Ozamiz" all name "Ozamiz City".
String? _matchCity(List<String> names) {
  for (final name in names) {
    final wanted = _cityBase(name);
    for (final city in misamisOccidentalBarangays.keys) {
      if (_cityBase(city) == wanted) return city;
    }
  }
  return null;
}

String _cityBase(String name) =>
    _plain(name)
        .replaceFirst(RegExp(r'^city of '), '')
        .replaceFirst(RegExp(r' city$'), '')
        // Both spellings are used for Ozamiz.
        .replaceAll('ozamis', 'ozamiz');

/// "50th District" matches "50th District (Pob.)".
/// Word order is ignored too: "Upper Loboc" matches "Loboc Upper".
String? _matchBarangay(String name, List<String> barangays) {
  final wanted = _barangayBase(name);
  for (final barangay in barangays) {
    if (_barangayBase(barangay) == wanted) return barangay;
  }
  final wantedWords = _sortedWords(wanted);
  for (final barangay in barangays) {
    if (_sortedWords(_barangayBase(barangay)) == wantedWords) return barangay;
  }
  return null;
}

String _sortedWords(String text) => (text.split(' ')..sort()).join(' ');

String _barangayBase(String name) => _plain(
  name
      .replaceAll(RegExp(r'\(pob\.?\)', caseSensitive: false), '')
      .replaceAll(RegExp(r'^(barangay|brgy\.?)\s+', caseSensitive: false), ''),
);

/// Lower case, letters and digits only, single spaces.
String _plain(String text) => text
    .toLowerCase()
    .replaceAll('ñ', 'n')
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .trim();
