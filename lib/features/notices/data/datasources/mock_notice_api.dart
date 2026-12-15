import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/features/notices/data/models/notice_dto.dart';

/// Deterministic mock notice API backed by Dio's [HttpClientAdapter] and a
/// local JSON asset (`assets/data/notices.json`).
///
/// Supports the four assessment endpoints:
/// - `GET /notices` -> `{ server_time, notices }`
/// - `GET /notices?filter=unread` -> `{ server_time, notices }`
/// - `POST /notices/{id}/read` -> `{ id, is_read: true }`
/// - `POST /notices/read-all` -> `{ updated }`
class MockNoticeApi {
  MockNoticeApi({
    this.delay = const Duration(seconds: 0),
    Duration? saveDelay,
    required this.failureController,
    Dio? dio,
  }) : saveDelay = saveDelay ?? delay,
       _dio = dio ?? Dio() {
    _dio.httpClientAdapter = _MockNoticeHttpAdapter(this);
  }

  /// Simulated network delay for reads. Set to 5 seconds for loading-state verification.
  final Duration delay;

  /// Simulated network delay for writes. Defaults to [delay].
  final Duration saveDelay;

  /// One-shot failure controls (load and save).
  final DebugFailureController failureController;

  final Dio _dio;
  List<NoticeDto> _notices = [];
  final Map<String, bool> _readFlags = {};
  bool _isInitialized = false;

  /// Load notices from the JSON asset once.
  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    final jsonString = await rootBundle.loadString('assets/data/notices.json');
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final list = decoded['notices'] as List<dynamic>;
    _notices = list
        .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
        .toList();
    _isInitialized = true;
  }

  /// `GET /notices` — all notices with current in-memory read flags applied.
  Future<List<NoticeDto>> fetchAll() async {
    return _perform(() async {
      final response = await _dio.get<Map<String, dynamic>>('/notices');
      final list = response.data?['notices'] as List<dynamic>? ?? const [];
      return list
          .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  /// `GET /notices?filter=unread` — only unread notices (`is_read == false`).
  Future<List<NoticeDto>> fetchUnread() async {
    return _perform(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: const {'filter': 'unread'},
      );
      final list = response.data?['notices'] as List<dynamic>? ?? const [];
      return list
          .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  /// `POST /notices/{id}/read` — mark a single notice as read.
  Future<NoticeDto> markRead(String id) async {
    return _perform(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/$id/read',
      );
      final isRead = response.data?['is_read'] as bool? ?? true;
      final index = _notices.indexWhere((dto) => dto.id == id);
      return _notices[index].copyWith(isRead: isRead);
    });
  }

  /// `POST /notices/read-all` — mark all unread notices as read.
  Future<int> markAllRead() async {
    return _perform(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );
      return response.data?['updated'] as int? ?? 0;
    });
  }

  /// `POST /notices/{id}/unread` — mark a single notice as unread (swipe/undo).
  Future<NoticeDto> markUnread(String id) async {
    return _perform(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/$id/unread',
      );
      final isRead = response.data?['is_read'] as bool? ?? false;
      final index = _notices.indexWhere((dto) => dto.id == id);
      return _notices[index].copyWith(isRead: isRead);
    });
  }

  Future<T> _perform<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is LoadApiException) throw inner;
      if (inner is SaveApiException) throw inner;
      if (inner is NotFoundApiException) throw inner;
      rethrow;
    }
  }

  /// Apply in-memory read overrides to DTOs.
  List<NoticeDto> _applyReadFlags(List<NoticeDto> dtos) {
    return dtos.map((dto) {
      final isRead = _readFlags[dto.id];
      return isRead == null ? dto : dto.copyWith(isRead: isRead);
    }).toList();
  }

  /// Apply persisted read overrides to in-memory state at app startup.
  void applyPersistedReadFlags(Map<String, bool> readFlags) {
    _readFlags.addAll(readFlags);
  }

  /// Reset all in-memory read flags (for testing).
  void resetReadFlags() {
    _readFlags.clear();
  }

  /// Get the current count of unread notices.
  int get unreadCount {
    return _applyReadFlags(_notices).where((dto) => !dto.isRead).length;
  }

  List<String> get noticeIds =>
      List.unmodifiable(_notices.map((dto) => dto.id));
}

class _MockNoticeHttpAdapter implements HttpClientAdapter {
  _MockNoticeHttpAdapter(this._api);

  final MockNoticeApi _api;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      if (_api.failureController.consumeFailNextLoad()) {
        throw DioException(
          requestOptions: options,
          error: const LoadApiException('Simulated load failure'),
        );
      }
      await _api._ensureInitialized();
      await Future.delayed(_api.delay);
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      final items = _api._applyReadFlags(_api._notices);
      final filtered = unreadOnly
          ? items.where((dto) => !dto.isRead).toList()
          : items;
      return _jsonResponse({
        'server_time': DateTime.now().toIso8601String(),
        'notices': filtered.map((dto) => dto.toJson()).toList(),
      });
    }

    if (method == 'POST' && path == '/notices/read-all') {
      await _api._ensureInitialized();
      if (_api.failureController.consumeFailNextSave()) {
        throw DioException(
          requestOptions: options,
          error: const SaveApiException('Simulated save failure'),
        );
      }
      await Future.delayed(_api.saveDelay);
      final previouslyUnread = _api
          ._applyReadFlags(_api._notices)
          .where((dto) => !dto.isRead)
          .toList();
      for (final dto in previouslyUnread) {
        _api._readFlags[dto.id] = true;
      }
      return _jsonResponse({'updated': previouslyUnread.length});
    }

    if (method == 'POST' && path.startsWith('/notices/')) {
      final segments = path.split('/').where((s) => s.isNotEmpty).toList();
      if (segments.length == 3 &&
          segments[0] == 'notices' &&
          (segments[2] == 'read' || segments[2] == 'unread')) {
        final id = segments[1];
        final markAsRead = segments[2] == 'read';
        await _api._ensureInitialized();
        if (_api.failureController.consumeFailNextSave()) {
          throw DioException(
            requestOptions: options,
            error: const SaveApiException('Simulated save failure'),
          );
        }
        await Future.delayed(_api.saveDelay);
        final index = _api._notices.indexWhere((dto) => dto.id == id);
        if (index == -1) {
          throw DioException(
            requestOptions: options,
            error: NotFoundApiException('Notice not found: $id'),
          );
        }
        _api._readFlags[id] = markAsRead;
        return _jsonResponse({'id': id, 'is_read': markAsRead});
      }
    }

    return ResponseBody.fromString(
      jsonEncode({'error': 'Not found'}),
      404,
      headers: const {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  ResponseBody _jsonResponse(Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: const {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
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
