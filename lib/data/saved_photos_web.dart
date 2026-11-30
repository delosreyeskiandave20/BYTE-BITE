import 'package:flutter/widgets.dart';

/// Web: the website needs internet to open at all, so photos are not saved
/// for offline use; the saved shop shows details with placeholders.
class SavedPhotos {
  Future<Set<String>> savedNames() async => const {};

  Future<void> write(String name, List<int> bytes) async {}

  Future<void> prune(Set<String> keep) async {}

  Future<ImageProvider?> image(String name) async => null;

  static const supported = false;
}
