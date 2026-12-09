import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_category_filter_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'notices_controller.g.dart';

@riverpod
class NoticesController extends _$NoticesController {
  final Set<String> _pendingIds = <String>{};

  bool _markingAll = false;

  @override
  Future<List<Notice>> build() => ref.watch(getNoticesProvider)();

  Future<void> refresh() async {
    final previous = state.value;
    if (previous == null) {
      state = const AsyncLoading<List<Notice>>();
    }

    final next = await AsyncValue.guard<List<Notice>>(
      () => ref.read(getNoticesProvider)(),
    );
    if (!ref.mounted) {
      return;
    }

    if (next.hasValue || previous == null) {
      state = next;
    }

    final failure = next.error;
    if (failure is Failure) {
      throw failure;
    }
    if (failure != null) {
      throw UnexpectedFailure(debugMessage: failure.toString());
    }
  }

  Future<void> setRead(String noticeId, {required bool isRead}) async {
    final current = state.value;
    if (current == null || _pendingIds.contains(noticeId)) {
      return;
    }

    final index = current.indexWhere((notice) => notice.id == noticeId);
    if (index == -1 || current[index].isRead == isRead) {
      return;
    }

    final previous = state;
    _pendingIds.add(noticeId);
    state = AsyncData<List<Notice>>(<Notice>[
      ...current.sublist(0, index),
      current[index].copyWith(isRead: isRead),
      ...current.sublist(index + 1),
    ]);

    try {
      if (isRead) {
        await ref.read(markNoticeAsReadProvider)(noticeId);
      } else {
        await ref.read(markNoticeAsUnreadProvider)(noticeId);
      }
    } catch (_) {
      if (ref.mounted) {
        state = previous;
      }
      rethrow;
    } finally {
      _pendingIds.remove(noticeId);
    }
  }

  Future<void> markAsRead(String noticeId) => setRead(noticeId, isRead: true);

  Future<void> markAsUnread(String noticeId) =>
      setRead(noticeId, isRead: false);

  Future<void> markAllAsRead() async {
    final current = state.value;
    if (current == null ||
        _markingAll ||
        current.every((notice) => notice.isRead)) {
      return;
    }

    final previous = state;
    _markingAll = true;
    state = AsyncData<List<Notice>>(
      current
          .map((notice) => notice.copyWith(isRead: true))
          .toList(growable: false),
    );

    try {
      await ref.read(markAllAsReadProvider)();
    } catch (_) {
      if (ref.mounted) {
        state = previous;
      }
      rethrow;
    } finally {
      _markingAll = false;
    }
  }
}

@riverpod
List<Notice> visibleNotices(Ref ref) {
  final statusFilter = ref.watch(noticeFilterControllerProvider);
  final category = ref.watch(noticeCategoryFilterControllerProvider);
  final notices = ref.watch(noticesControllerProvider).value;

  if (notices == null) {
    return const <Notice>[];
  }

  return <Notice>[
    for (final notice in notices)
      if (statusFilter.matches(notice) &&
          (category == null || notice.category == category))
        notice,
  ];
}

@riverpod
int unreadNoticeCount(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value;
  if (notices == null) {
    return 0;
  }
  return notices.where((notice) => notice.isUnread).length;
}

@riverpod
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => const NoticeFilter.all();

  void selectAll() => state = const NoticeFilter.all();

  void selectUnread() => state = const NoticeFilter.unread();
}
