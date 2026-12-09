import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
part 'notice_filter.freezed.dart';


@freezed
sealed class NoticeFilter with _$NoticeFilter {
  const NoticeFilter._();

  const factory NoticeFilter.all() = NoticeFilterAll;

  const factory NoticeFilter.unread() = NoticeFilterUnread;

  const factory NoticeFilter.category(NoticeCategory category) =
      NoticeFilterCategory;

  bool matches(Notice notice) {
    return switch (this) {
      NoticeFilterAll() => true,
      NoticeFilterUnread() => notice.isUnread,
      NoticeFilterCategory(:final category) => notice.category == category,
    };
  }
}
