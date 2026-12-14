import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/storage/shared_preferences_read_state_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPreferencesReadStateStorage', () {
    late SharedPreferences preferences;
    late SharedPreferencesReadStateStorage storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
      storage = SharedPreferencesReadStateStorage(preferences);
    });

    test('persists read and unread overrides', () async {
      await storage.markRead('read-id');
      await storage.markUnread('unread-id');

      expect(await storage.getReadFlags(), {
        'read-id': true,
        'unread-id': false,
      });
    });

    test('reads the previously stored read-id array format', () async {
      await preferences.setString(
        'notice101_read_ids',
        jsonEncode(['legacy-read-id']),
      );

      expect(await storage.getReadFlags(), {'legacy-read-id': true});
    });

    test('ignores malformed stored data', () async {
      await preferences.setString('notice101_read_ids', '{invalid');

      expect(await storage.getReadFlags(), isEmpty);
    });
  });
}
