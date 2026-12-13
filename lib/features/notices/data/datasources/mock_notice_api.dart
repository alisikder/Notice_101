import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/features/notices/data/models/notice_dto.dart';

/// Deterministic mock notice API backed by a local JSON asset.
///
/// Reads [assets/data/notices.json], keeps read flags in memory, applies a
/// configurable delay, and exposes one-shot failure controls for assessment
/// verification of error states and rollback behaviour.
class MockNoticeApi {
  MockNoticeApi({
    this.delay = const Duration(seconds: 0),
    required this.failureController,
  });

  /// Simulated network delay. Set to 5 seconds for loading-state verification.
  final Duration delay;

  /// One-shot failure controls (load and save).
  final DebugFailureController failureController;

  List<NoticeDto> _notices = [];
  final Set<String> _readIds = {};

  bool _isInitialized = false;

  /// Load notices from the JSON asset and mark unread ones.
  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    if (failureController.consumeFailNextLoad()) {
      throw const LoadApiException('Simulated load failure');
    }
    await Future.delayed(delay);
    final jsonString = await rootBundle.loadString('assets/data/notices.json');
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final list = decoded['notices'] as List<dynamic>;
    _notices = list
        .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
        .toList();
    _isInitialized = true;
  }

  /// All notices (with current in-memory read flags applied).
  Future<List<NoticeDto>> fetchAll() async {
    await _ensureInitialized();
    return _applyReadFlags(_notices);
  }

  /// Only unread notices (is_read == false).
  Future<List<NoticeDto>> fetchUnread() async {
    await _ensureInitialized();
    return _applyReadFlags(_notices.where((dto) => !dto.isRead).toList());
  }

  /// Mark a single notice as read. Fails once if failNextSave is enabled.
  Future<NoticeDto> markRead(String id) async {
    await _ensureInitialized();
    if (failureController.consumeFailNextSave()) {
      throw const SaveApiException('Simulated save failure');
    }
    await Future.delayed(delay);
    final index = _notices.indexWhere((dto) => dto.id == id);
    if (index == -1) {
      throw NotFoundApiException('Notice not found: $id');
    }
    _readIds.add(id);
    return _notices[index].copyWith(isRead: true);
  }

  /// Mark all notices as read. Fails once if failNextSave is enabled.
  Future<int> markAllRead() async {
    await _ensureInitialized();
    if (failureController.consumeFailNextSave()) {
      throw const SaveApiException('Simulated save failure');
    }
    await Future.delayed(delay);
    final previouslyUnread = _notices.where((dto) => !dto.isRead).toList();
    for (final dto in previouslyUnread) {
      _readIds.add(dto.id);
    }
    return previouslyUnread.length;
  }

  /// Mark a single notice as unread. Fails once if failNextSave is enabled.
  Future<NoticeDto> markUnread(String id) async {
    await _ensureInitialized();
    if (failureController.consumeFailNextSave()) {
      throw const SaveApiException('Simulated save failure');
    }
    await Future.delayed(delay);
    final index = _notices.indexWhere((dto) => dto.id == id);
    if (index == -1) {
      throw NotFoundApiException('Notice not found: $id');
    }
    _readIds.remove(id);
    return _notices[index].copyWith(isRead: false);
  }

  /// Apply in-memory read flags to DTOs.
  List<NoticeDto> _applyReadFlags(List<NoticeDto> dtos) {
    return dtos.map((dto) {
      if (_readIds.contains(dto.id)) {
        return dto.copyWith(isRead: true);
      }
      return dto;
    }).toList();
  }

  /// Apply persisted read IDs to in-memory state (called on app startup).
  void applyPersistedReadIds(Set<String> readIds) {
    _readIds.addAll(readIds);
  }

  /// Reset all in-memory read flags (for testing).
  void resetReadFlags() {
    _readIds.clear();
    _notices = _notices.map((dto) => dto.copyWith(isRead: false)).toList();
  }

  /// Get the current count of unread notices.
  int get unreadCount {
    return _notices.where((dto) => !_readIds.contains(dto.id)).length;
  }
}

/// Thrown when a simulated load failure occurs.
class LoadApiException implements Exception {
  const LoadApiException(this.message);
  final String message;
}

/// Thrown when a simulated save failure occurs.
class SaveApiException implements Exception {
  const SaveApiException(this.message);
  final String message;
}

/// Thrown when a notice is not found.
class NotFoundApiException implements Exception {
  const NotFoundApiException(this.message);
  final String message;
}
