import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice101/core/storage/read_state_storage.dart';

/// Preferences-backed implementation of [ReadStateStorage].
///
/// Read-state overrides are stored as a JSON object under a single key.
/// Handles missing, malformed, and legacy array data safely.
class SharedPreferencesReadStateStorage implements ReadStateStorage {
  SharedPreferencesReadStateStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'notice101_read_ids';

  @override
  Future<Map<String, bool>> getReadFlags() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return <String, bool>{};
    }
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return <String, bool>{};
    }

    if (decoded is Map) {
      final flags = <String, bool>{};
      for (final entry in decoded.entries) {
        if (entry.key is! String || entry.value is! bool) {
          return <String, bool>{};
        }
        flags[entry.key as String] = entry.value as bool;
      }
      return flags;
    }
    if (decoded is List) {
      final flags = <String, bool>{};
      for (final id in decoded) {
        if (id is! String) return <String, bool>{};
        flags[id] = true;
      }
      return flags;
    }
    return <String, bool>{};
  }

  @override
  Future<void> saveReadFlags(Map<String, bool> readFlags) async {
    await _prefs.setString(_key, jsonEncode(readFlags));
  }

  @override
  Future<void> markRead(String noticeId) async {
    final current = await getReadFlags();
    current[noticeId] = true;
    await saveReadFlags(current);
  }

  @override
  Future<void> markUnread(String noticeId) async {
    final current = await getReadFlags();
    current[noticeId] = false;
    await saveReadFlags(current);
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(_key);
  }
}
