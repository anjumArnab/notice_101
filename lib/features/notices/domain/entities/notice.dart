import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notice_time.dart';
part 'notice.freezed.dart';

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required NoticeTime publishedAt,
    required bool isRead,
    String? attachmentUrl,
  }) = _Notice;

  bool get isUnread => !isRead;

  bool get hasAttachment {
    final url = attachmentUrl;
    return url != null && url.trim().isNotEmpty;
  }
}
