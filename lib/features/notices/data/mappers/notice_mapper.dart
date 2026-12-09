import 'package:notice_101/features/notices/data/models/notice_model.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notice_time.dart';

extension NoticeModelMapper on NoticeModel {
  Notice toEntity() {
    return Notice(
      id: id,
      category: _categoryFromWire(category),
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: NoticeTime.parse(publishedAt),
      isRead: isRead,
      attachmentUrl: attachmentUrl,
    );
  }
}

NoticeCategory _categoryFromWire(String value) {
  return switch (value.toLowerCase()) {
    'classes' => NoticeCategory.classes,
    'exams' => NoticeCategory.exams,
    'events' => NoticeCategory.events,
    _ => NoticeCategory.general,
  };
}
