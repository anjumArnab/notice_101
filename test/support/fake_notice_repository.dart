import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notice_time.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';

Notice buildNotice({
  String id = 'n_001',
  NoticeCategory category = NoticeCategory.classes,
  String titleEn = 'Class rescheduled',
  String titleBn = 'ক্লাসের সময় পরিবর্তন',
  String bodyEn = "Tomorrow's Math class moves from 4 PM to 5 PM.",
  String bodyBn = 'আগামীকালের গণিত ক্লাস বিকাল ৪টা থেকে ৫টায় হবে।',
  NoticeTime publishedAt = const NoticeTime(hour: 9, minute: 45),
  bool isRead = false,
  String? attachmentUrl,
}) {
  return Notice(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead,
    attachmentUrl: attachmentUrl,
  );
}

/// In-memory repository double for domain tests.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository({List<Notice>? notices})
    : _notices = <Notice>[...?notices];

  final List<Notice> _notices;
  final List<NoticeFilter> requestedFilters = <NoticeFilter>[];
  final List<String> markedReadIds = <String>[];
  final List<String> markedUnreadIds = <String>[];

  Failure? failWith;
  int markAllCalls = 0;

  List<Notice> get notices => List<Notice>.unmodifiable(_notices);

  @override
  Future<List<Notice>> getNotices({
    NoticeFilter filter = const NoticeFilter.all(),
  }) async {
    requestedFilters.add(filter);
    final failure = failWith;
    if (failure != null) {
      throw failure;
    }
    return _notices.where(filter.matches).toList(growable: false);
  }

  @override
  Future<void> markAsRead(String noticeId) async {
    final failure = failWith;
    if (failure != null) {
      throw failure;
    }

    final index = _notices.indexWhere((notice) => notice.id == noticeId);
    if (index == -1) {
      throw NotFoundFailure(debugMessage: noticeId);
    }

    markedReadIds.add(noticeId);
    _notices[index] = _notices[index].copyWith(isRead: true);
  }

  @override
  Future<void> markAsUnread(String noticeId) async {
    final failure = failWith;
    if (failure != null) {
      throw failure;
    }

    final index = _notices.indexWhere((notice) => notice.id == noticeId);
    if (index == -1) {
      throw NotFoundFailure(debugMessage: noticeId);
    }

    markedUnreadIds.add(noticeId);
    _notices[index] = _notices[index].copyWith(isRead: false);
  }

  @override
  Future<int> markAllAsRead() async {
    final failure = failWith;
    if (failure != null) {
      throw failure;
    }

    markAllCalls++;
    final unreadCount = _notices.where((notice) => notice.isUnread).length;
    for (var i = 0; i < _notices.length; i++) {
      _notices[i] = _notices[i].copyWith(isRead: true);
    }
    return unreadCount;
  }
}
