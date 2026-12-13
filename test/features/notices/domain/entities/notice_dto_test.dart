import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/data/models/notice_dto.dart';

void main() {
  group('NoticeDto', () {
    final json = {
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'title_bn': 'ক্লাস সময় পরিবর্তিত',
      'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
      'body_bn': 'আগামীর গণিত ক্লাস ৪টার বদলে ৫টায় হবে।',
      'published_at': '09:45:00',
      'is_read': false,
      'link': null,
    };

    test('fromJson decodes all required fields', () {
      final dto = NoticeDto.fromJson(json);
      expect(dto.id, 'n_001');
      expect(dto.category, 'classes');
      expect(dto.titleEn, 'Class rescheduled');
      expect(dto.titleBn, 'ক্লাস সময় পরিবর্তিত');
      expect(dto.bodyEn, "Tomorrow's Math class moves from 4 PM to 5 PM.");
      expect(dto.bodyBn, 'আগামীর গণিত ক্লাস ৪টার বদলে ৫টায় হবে।');
      expect(dto.publishedAt, '09:45:00');
      expect(dto.isRead, false);
    });

    test('fromJson handles isRead true', () {
      final readJson = Map<String, dynamic>.from(json)..['is_read'] = true;
      final dto = NoticeDto.fromJson(readJson);
      expect(dto.isRead, true);
    });

    test('toJson round-trips correctly', () {
      final dto = NoticeDto.fromJson(json);
      final output = dto.toJson();
      expect(output, json);
    });

    test('toDomain maps all fields', () {
      final dto = NoticeDto.fromJson(json);
      final notice = dto.toDomain();
      expect(notice.id, 'n_001');
      expect(notice.category, 'classes');
      expect(notice.titleEn, 'Class rescheduled');
      expect(notice.isRead, false);
      expect(notice.titleForLocale('bn'), 'ক্লাস সময় পরিবর্তিত');
    });

    test('fromJson throws on missing required field', () {
      final incompleteJson = Map<String, dynamic>.from(json)..remove('id');
      expect(
        () => NoticeDto.fromJson(incompleteJson),
        throwsA(isA<TypeError>()),
      );
    });

    test('fromJson throws on wrong type for isRead', () {
      final badJson = Map<String, dynamic>.from(json)..['is_read'] = 'yes';
      expect(() => NoticeDto.fromJson(badJson), throwsA(isA<TypeError>()));
    });

    test('fromJson handles empty string fields', () {
      final emptyJson = {
        'id': '',
        'category': '',
        'title_en': '',
        'title_bn': '',
        'body_en': '',
        'body_bn': '',
        'published_at': '',
        'is_read': false,
      };
      final dto = NoticeDto.fromJson(emptyJson);
      expect(dto.id, '');
      expect(dto.isRead, false);
    });
  });
}
