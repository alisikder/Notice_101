import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';

void main() {
  group('Notice', () {
    final notice = Notice(
      id: 'n_001',
      category: 'classes',
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাস সময় পরিবর্তিত',
      bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
      bodyBn: 'আগামীর গণিত ক্লাস ৪টার বদলে ৫টায় হবে।',
      publishedAt: '09:45:00',
      isRead: false,
    );

    test('isRead defaults correctly', () {
      expect(notice.isRead, isFalse);
    });

    test('titleForLocale returns English by default', () {
      expect(notice.titleForLocale('en'), 'Class rescheduled');
    });

    test('titleForLocale returns Bangla for bn', () {
      expect(notice.titleForLocale('bn'), 'ক্লাস সময় পরিবর্তিত');
    });

    test('bodyForLocale returns English by default', () {
      expect(
        notice.bodyForLocale('en'),
        "Tomorrow's Math class moves from 4 PM to 5 PM.",
      );
    });

    test('bodyForLocale returns Bangla for bn', () {
      expect(
        notice.bodyForLocale('bn'),
        'আগামীর গণিত ক্লাস ৪টার বদলে ৫টায় হবে।',
      );
    });

    test('copyWith updates isRead flag', () {
      final readNotice = notice.copyWith(isRead: true);
      expect(readNotice.isRead, isTrue);
      expect(readNotice.id, notice.id);
      expect(readNotice.titleEn, notice.titleEn);
    });

    test('copyWith does not mutate original', () {
      notice.copyWith(isRead: true);
      expect(notice.isRead, isFalse);
    });

    test('equality works for same values', () {
      final other = Notice(
        id: 'n_001',
        category: 'classes',
        titleEn: 'Class rescheduled',
        titleBn: 'ক্লাস সময় পরিবর্তিত',
        bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
        bodyBn: 'আগামীর গণিত ক্লাস ৪টার বদলে ৫টায় হবে।',
        publishedAt: '09:45:00',
        isRead: false,
      );
      expect(notice, other);
    });

    test('equality differs for different isRead', () {
      final readNotice = notice.copyWith(isRead: true);
      expect(notice, isNot(readNotice));
    });

    test('unread notice isRead is false', () {
      expect(notice.isRead, false);
    });

    test('read notice isRead is true', () {
      final readNotice = notice.copyWith(isRead: true);
      expect(readNotice.isRead, true);
    });
  });
}
