import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_palette.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

extension NoticeCategoryStyle on NoticeCategory {
  String get labelKey => switch (this) {
    NoticeCategory.classes => 'categoryClasses',
    NoticeCategory.general => 'categoryGeneral',
    NoticeCategory.exams => 'categoryExams',
    NoticeCategory.events => 'categoryEvents',
  };

  IconData get icon => switch (this) {
    NoticeCategory.classes => Icons.menu_book_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
    NoticeCategory.exams => Icons.assignment_outlined,
    NoticeCategory.events => Icons.event_outlined,
  };

  String get emoji => switch (this) {
    NoticeCategory.classes => '🎥',
    NoticeCategory.general => '📄',
    NoticeCategory.exams => '📣',
    NoticeCategory.events => '🎉',
  };

  Color accent(ColorScheme scheme, AppPalette palette) => switch (this) {
    NoticeCategory.classes => scheme.primary,
    NoticeCategory.general => palette.mutedText,
    NoticeCategory.exams => scheme.tertiary,
    NoticeCategory.events => scheme.secondary,
  };
}
