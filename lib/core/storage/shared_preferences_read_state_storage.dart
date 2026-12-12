import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice101/core/storage/read_state_storage.dart';

/// Preferences-backed implementation of [ReadStateStorage].
///
/// Read flags are stored as a JSON array of notice IDs under a single key.
/// Handles missing, malformed, or obsolete stored data safely.
class SharedPreferencesReadStateStorage implements ReadStateStorage {
  SharedPreferencesReadStateStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'notice101_read_ids';

  @override
  Future<Set<String>> getReadIds() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return <String>{};
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<String>().toSet();
    } catch (_) {
      // Malformed stored data — treat as empty, safely.
      return <String>{};
    }
  }

  @override
  Future<void> saveReadIds(Set<String> readIds) async {
    await _prefs.setString(_key, jsonEncode(readIds.toList()));
  }

  @override
  Future<void> markRead(String noticeId) async {
    final current = await getReadIds();
    current.add(noticeId);
    await saveReadIds(current);
  }

  @override
  Future<void> markUnread(String noticeId) async {
    final current = await getReadIds();
    current.remove(noticeId);
    await saveReadIds(current);
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(_key);
  }
}
