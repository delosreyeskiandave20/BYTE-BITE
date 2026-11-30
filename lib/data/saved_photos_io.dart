import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

/// Saved shop photos on the phone (Android / desktop): small copies kept in
/// the app's own storage folder so the saved shop shows pictures offline.
class SavedPhotos {
  Future<Directory> _folder() async {
    final base = await getApplicationSupportDirectory();
    final folder = Directory('${base.path}/saved_shop_photos');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    return folder;
  }

  /// Names of the photos already saved.
  Future<Set<String>> savedNames() async {
    final folder = await _folder();
    return {
      for (final entity in folder.listSync())
        if (entity is File) _name(entity),
    };
  }

  Future<void> write(String name, List<int> bytes) async {
    await File('${(await _folder()).path}/$name').writeAsBytes(bytes);
  }

  /// Deletes every saved photo not named in [keep].
  Future<void> prune(Set<String> keep) async {
    final folder = await _folder();
    for (final entity in folder.listSync()) {
      if (entity is File && !keep.contains(_name(entity))) entity.deleteSync();
    }
  }

  /// The saved photo, or null if it is missing.
  Future<ImageProvider?> image(String name) async {
    final file = File('${(await _folder()).path}/$name');
    return file.existsSync() ? FileImage(file) : null;
  }

  static String _name(File file) =>
      file.uri.pathSegments.isEmpty ? '' : file.uri.pathSegments.last;

  /// Photos can be kept on this platform.
  static const supported = true;
}
