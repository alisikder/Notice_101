import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/core/storage/read_state_storage.dart';
import 'package:notice101/core/storage/shared_preferences_read_state_storage.dart';
import 'package:notice101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Debug failure controller provider (single instance).
final debugFailureControllerProvider = Provider<DebugFailureController>((ref) {
  return DebugFailureController();
});

/// SharedPreferences provider (overridden with actual instance in main()).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'SharedPreferences must be overridden via ProviderScope overrides in main()',
  );
});

/// Read state storage provider.
final readStateStorageProvider = Provider<ReadStateStorage>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SharedPreferencesReadStateStorage(prefs);
});

/// Mock notice API provider.
final mockNoticeApiProvider = Provider<MockNoticeApi>((ref) {
  final failureController = ref.watch(debugFailureControllerProvider);
  return MockNoticeApi(
    delay: const Duration(seconds: 5),
    failureController: failureController,
  );
});

/// Notice repository provider.
final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  final api = ref.watch(mockNoticeApiProvider);
  final storage = ref.watch(readStateStorageProvider);
  return NoticeRepositoryImpl(api, storage);
});

/// Notice controller provider.
final noticeControllerProvider =
    StateNotifierProvider<NoticeController, NoticeState>((ref) {
      final repository = ref.watch(noticeRepositoryProvider);
      final debugFailureController = ref.watch(debugFailureControllerProvider);
      return NoticeController(repository, debugFailureController);
    });
