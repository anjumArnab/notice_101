import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> getNotices({
    NoticeFilter filter = const NoticeFilter.all(),
  });

  Future<void> markAsRead(String noticeId);

  Future<void> markAsUnread(String noticeId);

  Future<int> markAllAsRead();
}
