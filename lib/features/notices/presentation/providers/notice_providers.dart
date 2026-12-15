import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/providers.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';

/// Notice controller provider.
///
/// Depends only on domain/app-level abstractions; never imports data classes.
final noticeControllerProvider =
    StateNotifierProvider<NoticeController, NoticeState>((ref) {
      final repository = ref.watch(noticeRepositoryProvider);
      final debugFailureController = ref.watch(debugFailureControllerProvider);
      return NoticeController(repository, debugFailureController);
    });
