import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One part the AI scan identified.
@immutable
class ScanRecord {
  const ScanRecord({
    required this.partName,
    required this.at,
    this.categoryId = '',
    this.description = '',
    this.searchTerm = '',
  });

  factory ScanRecord.fromJson(Map<String, dynamic> json) => ScanRecord(
    partName: json['partName'] as String? ?? '',
    categoryId: json['categoryId'] as String? ?? '',
    description: json['description'] as String? ?? '',
    searchTerm: json['searchTerm'] as String? ?? '',
    at: DateTime.fromMillisecondsSinceEpoch((json['at'] as num?)?.toInt() ?? 0),
  );

  final String partName;
  final String categoryId;
  final String description;

  /// What to search the catalog for to find this part again.
  final String searchTerm;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'partName': partName,
    'categoryId': categoryId,
    'description': description,
    'searchTerm': searchTerm,
    'at': at.millisecondsSinceEpoch,
  };
}

/// The parts this phone has scanned, newest first. Kept on the phone only,
/// so it works offline.
class ScanHistory extends ChangeNotifier {
  static const _key = 'scan_history';

  /// How many scans are kept.
  static const kept = 50;

  List<ScanRecord> _records = const [];
  List<ScanRecord> get records => _records;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      _records = [
        for (final item in jsonDecode(raw) as List)
          ScanRecord.fromJson(item as Map<String, dynamic>),
      ];
      notifyListeners();
    } catch (_) {
      _records = const [];
    }
  }

  Future<void> add(ScanRecord record) async {
    _records = [record, ..._records].take(kept).toList(growable: false);
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    _records = const [];
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode([for (final record in _records) record.toJson()]),
      );
    } catch (_) {
      // Kept for this session; saved again with the next scan.
    }
  }
}

/// The app-wide scan history.
final scanHistory = ScanHistory();
