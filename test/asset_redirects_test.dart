import 'package:flutter/services.dart';
import 'package:flutter_application_1/data/asset_redirects.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every shared or converted part photo is bundled', () async {
    final targets = assetRedirects.values.toSet();
    expect(targets, isNotEmpty);
    for (final asset in targets) {
      await rootBundle.load(asset);
    }
  });

  test('photos that were merged or converted are not bundled twice', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final bundled = manifest.listAssets().toSet();
    for (final old in assetRedirects.keys) {
      expect(bundled, isNot(contains(old)), reason: old);
    }
  });
}
