import 'package:notice101/features/notices/domain/entities/notice.dart';

/// Data Transfer Object for a notice, matching the mock API JSON schema.
///
/// Maps between the JSON API response and the domain [Notice] entity.
class NoticeDto {
  const NoticeDto({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
  });

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;

  /// Creates a [NoticeDto] from a JSON map.
  factory NoticeDto.fromJson(Map<String, dynamic> json) {
    return NoticeDto(
      id: json['id'] as String,
      category: json['category'] as String,
      titleEn: json['title_en'] as String,
      titleBn: json['title_bn'] as String,
      bodyEn: json['body_en'] as String,
      bodyBn: json['body_bn'] as String,
      publishedAt: json['published_at'] as String,
      isRead: json['is_read'] as bool,
    );
  }

  /// Converts this DTO to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'title_en': titleEn,
      'title_bn': titleBn,
      'body_en': bodyEn,
      'body_bn': bodyBn,
      'published_at': publishedAt,
      'is_read': isRead,
    };
  }

  /// Maps this DTO to a domain [Notice].
  Notice toDomain() {
    return Notice(
      id: id,
      category: category,
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead,
    );
  }

  /// Returns a copy of this DTO with the given fields replaced.
  NoticeDto copyWith({
    String? id,
    String? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    String? publishedAt,
    bool? isRead,
  }) {
    return NoticeDto(
      id: id ?? this.id,
      category: category ?? this.category,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      bodyEn: bodyEn ?? this.bodyEn,
      bodyBn: bodyBn ?? this.bodyBn,
      publishedAt: publishedAt ?? this.publishedAt,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoticeDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          category == other.category &&
          titleEn == other.titleEn &&
          titleBn == other.titleBn &&
          bodyEn == other.bodyEn &&
          bodyBn == other.bodyBn &&
          publishedAt == other.publishedAt &&
          isRead == other.isRead;

  @override
  int get hashCode =>
      id.hashCode ^
      category.hashCode ^
      titleEn.hashCode ^
      titleBn.hashCode ^
      bodyEn.hashCode ^
      bodyBn.hashCode ^
      publishedAt.hashCode ^
      isRead.hashCode;

  @override
  String toString() {
    return 'NoticeDto(id: $id, category: $category, isRead: $isRead)';
  }
}
