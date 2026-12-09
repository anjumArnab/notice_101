import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/usecases/get_notices.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_all_read.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_read.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_unread.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  throw UnimplementedError(
    'noticeRepositoryProvider must be overridden in the composition root',
  );
});

final getNoticesProvider = Provider<GetNotices>(
  (ref) => GetNotices(ref.watch(noticeRepositoryProvider)),
);

final markNoticeAsReadProvider = Provider<MarkNoticeAsRead>(
  (ref) => MarkNoticeAsRead(ref.watch(noticeRepositoryProvider)),
);

final markNoticeAsUnreadProvider = Provider<MarkNoticeAsUnread>(
  (ref) => MarkNoticeAsUnread(ref.watch(noticeRepositoryProvider)),
);

final markAllAsReadProvider = Provider<MarkAllAsRead>(
  (ref) => MarkAllAsRead(ref.watch(noticeRepositoryProvider)),
);
