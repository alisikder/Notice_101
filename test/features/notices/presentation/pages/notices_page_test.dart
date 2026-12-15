import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/app/app.dart';
import 'package:notice101/app/providers.dart';
import 'package:notice101/app/theme/app_theme.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice101/features/notices/presentation/pages/notices_page.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryAssetLoader extends AssetLoader {
  const _InMemoryAssetLoader(this.translations);

  final Map<String, Map<String, dynamic>> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) {
    return Future.value(translations[locale.languageCode]);
  }
}

late final Map<String, Map<String, dynamic>> _translations;

class _FakeNoticeRepository implements NoticeRepository {
  _FakeNoticeRepository({
    List<Notice>? notices,
    this.loadDelay = Duration.zero,
    this.failNextLoad = false,
    this.failNextSave = false,
  }) : _notices = List<Notice>.from(notices ?? _defaultNotices);

  static final List<Notice> _defaultNotices = [
    const Notice(
      id: 'n_001',
      category: 'classes',
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাসের সময় পরিবর্তন',
      bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
      bodyBn: 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      publishedAt: '09:45:00',
      isRead: false,
      link: 'https://example.com/class-reschedule',
    ),
    const Notice(
      id: 'n_002',
      category: 'general',
      titleEn: 'Holiday notice',
      titleBn: 'ছুটির বিজ্ঞপ্তি',
      bodyEn: 'Classes will be off on Monday for the national holiday.',
      bodyBn: 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
      publishedAt: '11:59:59',
      isRead: true,
    ),
  ];

  List<Notice> _notices;
  Duration loadDelay;
  bool failNextLoad;
  bool failNextSave;
  NoticeFilter? _selectedFilter;

  @override
  Future<NoticeResult<List<Notice>>> getNotices() async {
    if (loadDelay > Duration.zero) {
      await Future<void>.delayed(loadDelay);
    }
    if (failNextLoad) {
      failNextLoad = false;
      return const NoticeError(LoadFailure());
    }
    return NoticeSuccess(List<Notice>.unmodifiable(_notices));
  }

  @override
  Future<NoticeResult<List<Notice>>> getUnreadNotices() async {
    if (loadDelay > Duration.zero) {
      await Future<void>.delayed(loadDelay);
    }
    if (failNextLoad) {
      failNextLoad = false;
      return const NoticeError(LoadFailure());
    }
    return NoticeSuccess(
      List<Notice>.unmodifiable(_notices.where((n) => !n.isRead)),
    );
  }

  @override
  Future<NoticeResult<void>> markNoticeRead(String noticeId) async {
    if (failNextSave) {
      failNextSave = false;
      return const NoticeError(SaveFailure());
    }
    _notices = _notices
        .map((n) => n.id == noticeId ? n.copyWith(isRead: true) : n)
        .toList();
    return const NoticeSuccess(null);
  }

  @override
  Future<NoticeResult<void>> markNoticeUnread(String noticeId) async {
    if (failNextSave) {
      failNextSave = false;
      return const NoticeError(SaveFailure());
    }
    _notices = _notices
        .map((n) => n.id == noticeId ? n.copyWith(isRead: false) : n)
        .toList();
    return const NoticeSuccess(null);
  }

  @override
  Future<NoticeResult<void>> markAllNoticesRead() async {
    if (failNextSave) {
      failNextSave = false;
      return const NoticeError(SaveFailure());
    }
    _notices = _notices.map((n) => n.copyWith(isRead: true)).toList();
    return const NoticeSuccess(null);
  }

  @override
  NoticeFilter? get selectedFilter => _selectedFilter;

  @override
  void setFilter(NoticeFilter filter) {
    _selectedFilter = _selectedFilter == filter ? null : filter;
  }
}

Future<Widget> _buildTestApp({
  required _FakeNoticeRepository repository,
  Locale startLocale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
}) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();

  return ProviderScope(
    overrides: [
      noticeRepositoryProvider.overrideWithValue(repository),
      debugFailureControllerProvider.overrideWithValue(
        DebugFailureController(),
      ),
      themeModeProvider.overrideWith((ref) => themeMode),
    ],
    child: EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      useOnlyLangCode: true,
      assetLoader: _InMemoryAssetLoader(_translations),
      child: Builder(
        builder: (context) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          home: const NoticesPage(),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    _translations = {
      'en': jsonDecode(
        File('assets/translations/en.json').readAsStringSync(),
      ) as Map<String, dynamic>,
      'bn': jsonDecode(
        File('assets/translations/bn.json').readAsStringSync(),
      ) as Map<String, dynamic>,
    };
  });

  group('NoticesPage widget tests', () {
    testWidgets('shows loading skeletons while loading then renders notices', (
      tester,
    ) async {
      final repo = _FakeNoticeRepository(
        loadDelay: const Duration(milliseconds: 200),
      );
      await tester.pumpWidget(await _buildTestApp(repository: repo));
      await tester.pump();

      expect(find.byType(NoticeSkeleton), findsWidgets);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeSkeleton), findsNothing);
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('Holiday notice'), findsOneWidget);
      expect(find.text('1 unread'), findsOneWidget);
    });

    testWidgets(
      'tapping an unread notice expands it in place and marks it read optimistically',
      (tester) async {
        final repo = _FakeNoticeRepository();
        await tester.pumpWidget(await _buildTestApp(repository: repo));
        await tester.pumpAndSettle();

        expect(find.text('1 unread'), findsOneWidget);
        expect(find.text('New'), findsOneWidget);

        await tester.tap(find.text('Class rescheduled'));
        await tester.pumpAndSettle();

        expect(
          find.text("Tomorrow's Math class moves from 4 PM to 5 PM."),
          findsOneWidget,
        );
        expect(find.text('Attachment'), findsOneWidget);
        expect(find.text("You're all caught up"), findsOneWidget);
        expect(find.text('New'), findsNothing);
      },
    );

    testWidgets(
      'All / Unread filter chips filter notices and show unread-empty state',
      (tester) async {
        final repo = _FakeNoticeRepository();
        await tester.pumpWidget(await _buildTestApp(repository: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Unread'));
        await tester.pumpAndSettle();

        expect(find.text('Class rescheduled'), findsOneWidget);
        expect(find.text('Holiday notice'), findsNothing);

        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();

        expect(find.text('Holiday notice'), findsOneWidget);

        // Mark all read, then switch to Unread to verify unread-empty message.
        await tester.tap(find.text('Mark all read'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Unread'));
        await tester.pumpAndSettle();

        expect(find.text("You're all caught up"), findsWidgets);
      },
    );

    testWidgets('general empty state renders when repository returns empty', (
      tester,
    ) async {
      final repo = _FakeNoticeRepository(notices: []);
      await tester.pumpWidget(await _buildTestApp(repository: repo));
      await tester.pumpAndSettle();

      expect(find.text('No notices yet'), findsOneWidget);
    });

    testWidgets('error state renders Retry and recovers on tap', (
      tester,
    ) async {
      final repo = _FakeNoticeRepository(failNextLoad: true);
      await tester.pumpWidget(await _buildTestApp(repository: repo));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Class rescheduled'), findsOneWidget);
    });

    testWidgets(
      'save failure rolls back unread state and snackbar Retry succeeds',
      (tester) async {
        final repo = _FakeNoticeRepository(failNextSave: true);
        await tester.pumpWidget(await _buildTestApp(repository: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Class rescheduled'));
        await tester.pumpAndSettle();

        // Rolled back to unread and showing snackbar with Retry.
        expect(find.text('1 unread'), findsOneWidget);
        expect(find.text('New'), findsOneWidget);
        expect(
          find.text(
            'Could not save changes. Your changes have been rolled back.',
          ),
          findsOneWidget,
        );
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(find.text("You're all caught up"), findsOneWidget);
        expect(find.text('New'), findsNothing);
      },
    );

    testWidgets('renders Bangla labels and Bangla notice content', (
      tester,
    ) async {
      final repo = _FakeNoticeRepository();
      await tester.pumpWidget(
        await _buildTestApp(repository: repo, startLocale: const Locale('bn')),
      );
      await tester.pumpAndSettle();

      expect(find.text('নোটিস ১০১'), findsOneWidget);
      expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
      expect(find.text('ছুটির বিজ্ঞপ্তি'), findsOneWidget);
    });

    testWidgets('renders dark theme without exceptions', (tester) async {
      final repo = _FakeNoticeRepository();
      await tester.pumpWidget(
        await _buildTestApp(repository: repo, themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notice 101'), findsOneWidget);
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
