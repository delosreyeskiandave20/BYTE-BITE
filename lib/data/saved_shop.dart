import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/shop.dart';
import 'saved_photos_io.dart'
    if (dart.library.js_interop) 'saved_photos_web.dart';

/// The shop a buyer last looked at, saved on the phone with small copies of
/// its item photos, so it can still be shown at the counter without signal.
class SavedShop {
  const SavedShop({required this.shop, required this.savedAt});

  final Shop shop;

  /// When it was saved: prices and stock are as of this time.
  final DateTime savedAt;
}

/// Keeps the last-viewed shop for offline mode.
class SavedShopStore extends ChangeNotifier {
  SavedShopStore({
    SavedPhotos? photos,
    Future<List<int>?> Function(Uri url)? download,
  }) : _photos = photos ?? SavedPhotos(),
       _download = download ?? _httpDownload;

  static const _prefsKey = 'saved_shop_v1';

  /// Photo copies kept per shop (one per item, plus the shop picture).
  static const maxPhotos = 60;

  final SavedPhotos _photos;
  final Future<List<int>?> Function(Uri url) _download;

  SavedShop? _saved;
  String? _savedFingerprint;
  bool _enabled = false;
  Future<void> _saving = Future.value();

  /// The saved shop, or null when none has been viewed yet.
  SavedShop? get saved => _saved;

  /// Loads the saved shop and starts saving viewed shops. Called once from
  /// `main()`; widget tests leave it off so they never touch storage.
  Future<void> start() async {
    _enabled = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return;
      final (saved, fingerprint) = _decode(raw);
      _saved = saved;
      _savedFingerprint = fingerprint;
      notifyListeners();
    } catch (error) {
      debugPrint('Saved shop could not be read: $error');
    }
  }

  /// Saves [shop] as the last-viewed shop (when it changed since last time).
  /// Safe to call from `build`: the work runs after the frame.
  void remember(Shop shop) {
    if (!_enabled) return;
    final fingerprint = _fingerprint(shop);
    if (fingerprint == _savedFingerprint && _saved?.shop.id == shop.id) {
      return;
    }
    _savedFingerprint = fingerprint;
    _saving = _saving.then((_) => _save(shop, fingerprint));
  }

  /// Waits for the save in progress, for tests.
  @visibleForTesting
  Future<void> get pendingSave => _saving;

  @visibleForTesting
  void enableForTest() => _enabled = true;

  Future<void> _save(Shop shop, String fingerprint) async {
    final savedAt = DateTime.now();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode({
          'savedAt': savedAt.millisecondsSinceEpoch,
          'shop': _shopToJson(shop),
        }),
      );
    } catch (error) {
      debugPrint('Saved shop could not be written: $error');
    }
    _saved = SavedShop(shop: shop, savedAt: savedAt);
    notifyListeners();
    await _savePhotos(shop);
  }

  Future<void> _savePhotos(Shop shop) async {
    if (!SavedPhotos.supported) return;
    try {
      final urls = <String>[
        if (shop.hasBanner) shop.bannerUrl,
        for (final product in shop.products)
          if (product.imageUrl.trim().isNotEmpty) product.imageUrl.trim(),
      ].take(maxPhotos).toList();
      final already = await _photos.savedNames();
      final keep = <String>{};
      for (final url in urls) {
        final name = photoName(url);
        keep.add(name);
        if (already.contains(name)) continue; // saved before
        final uri = Uri.tryParse(url);
        if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
          continue;
        }
        final bytes = await _download(smallPhotoUrl(uri));
        if (bytes != null && bytes.isNotEmpty) await _photos.write(name, bytes);
      }
      // Photos of the previously saved shop are no longer needed.
      await _photos.prune(keep);
      notifyListeners();
    } catch (error) {
      debugPrint('Saved shop photos could not be saved: $error');
    }
  }

  /// The saved copy of [url], or null when there is none.
  Future<ImageProvider?> photo(String url) async {
    if (url.trim().isEmpty) return null;
    try {
      return await _photos.image(photoName(url.trim()));
    } catch (_) {
      return null;
    }
  }

  /// File name a saved photo uses.
  static String photoName(String url) =>
      '${sha1.convert(utf8.encode(url)).toString()}.jpg';

  /// A small copy is enough for the counter: Cloudinary photos are asked for
  /// at 480 px; other links are downloaded as they are.
  static Uri smallPhotoUrl(Uri url) {
    final path = url.path;
    const marker = '/image/upload/';
    final at = path.indexOf(marker);
    if (!url.host.endsWith('cloudinary.com') || at < 0) return url;
    final rest = path.substring(at + marker.length);
    if (rest.startsWith('w_')) return url;
    return url.replace(
      path:
          '${path.substring(0, at + marker.length)}'
          'w_480,c_limit,q_auto,f_jpg/$rest',
    );
  }

  static Future<List<int>?> _httpDownload(Uri url) async {
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return null;
      // Skip anything unexpectedly large.
      if (response.bodyBytes.length > 1500000) return null;
      return response.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  static String _fingerprint(Shop shop) => jsonEncode(_shopToJson(shop));

  static Map<String, dynamic> _shopToJson(Shop shop) => {
    ...shop.toMap(),
    'id': shop.id,
    'bannerUrl': shop.bannerUrl,
    'marketplaceApproved': shop.marketplaceApproved,
    if (shop.hasLocation) 'latitude': shop.latitude,
    if (shop.hasLocation) 'longitude': shop.longitude,
    'products': [for (final product in shop.products) product.toMap()],
  };

  static (SavedShop, String) _decode(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final data = json['shop'] as Map<String, dynamic>;
    final shop = Shop(
      id: data['id'] as String? ?? '',
      ownerEmailHash: data['ownerEmailHash'] as String? ?? '',
      ownerName: data['ownerName'] as String? ?? '',
      name: data['name'] as String? ?? '',
      location: data['location'] as String? ?? '',
      description: data['description'] as String? ?? '',
      contact: data['contact'] as String? ?? '',
      marketplaceUrl: data['marketplaceUrl'] as String? ?? '',
      marketplaceApproved: data['marketplaceApproved'] as bool? ?? false,
      isVerified: data['verified'] as bool? ?? true,
      lastEditedAt: (data['lastEditedAt'] as num?)?.toInt(),
      bannerUrl: data['bannerUrl'] as String? ?? '',
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      products: [
        for (final item in (data['products'] as List<dynamic>? ?? const []))
          if (item is Map<String, dynamic>) ShopProduct.fromMap('', item),
      ],
    );
    final savedAt = DateTime.fromMillisecondsSinceEpoch(
      (json['savedAt'] as num?)?.toInt() ?? 0,
    );
    return (SavedShop(shop: shop, savedAt: savedAt), _fingerprint(shop));
  }
}

/// The app-wide saved shop.
final savedShop = SavedShopStore();
