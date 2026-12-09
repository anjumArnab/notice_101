import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

extension NoticeCategoryStyle on NoticeCategory {
  String get labelKey => switch (this) {
    NoticeCategory.classes => 'categoryClasses',
    NoticeCategory.general => 'categoryGeneral',
    NoticeCategory.exams => 'categoryExams',
    NoticeCategory.events => 'categoryEvents',
  };

  /// Leading artwork on a notice card, matching the wireframe's emoji tiles.
  String get emoji => switch (this) {
    NoticeCategory.classes => '🎥',
    NoticeCategory.general => '📄',
    NoticeCategory.exams => '📣',
    NoticeCategory.events => '🎉',
  };
}
