import 'package:notice_101/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/mappers/notice_mapper.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required this.remote, required this.local})
    : _readFlags = Map<String, bool>.of(local.readFlags());

  final NoticeRemoteDataSource remote;
  final NoticeLocalDataSource local;

  final Map<String, bool> _readFlags;

  final Set<String> _knownIds = <String>{};

  @override
  Future<List<Notice>> getNotices({
    NoticeFilter filter = const NoticeFilter.all(),
  }) async {
    final models = await remote.fetchNotices(
      unreadOnly: filter is NoticeFilterUnread,
    );

    _knownIds.addAll(models.map((model) => model.id));

    final notices = models
        .map((model) {
          final notice = model.toEntity();
          final locallyRead = _readFlags[notice.id];
          return locallyRead == null
              ? notice
              : notice.copyWith(isRead: locallyRead);
        })
        .where(filter.matches)
        .toList();

    notices.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    return List<Notice>.unmodifiable(notices);
  }

  @override
  Future<void> markAsRead(String noticeId) async {
    await remote.markRead(noticeId);
    await _persistReadFlags(
      Map<String, bool>.of(_readFlags)..[noticeId] = true,
    );
    _knownIds.add(noticeId);
  }

  @override
  Future<void> markAsUnread(String noticeId) async {
    await remote.markUnread(noticeId);
    await _persistReadFlags(
      Map<String, bool>.of(_readFlags)..[noticeId] = false,
    );
    _knownIds.add(noticeId);
  }

  @override
  Future<int> markAllAsRead() async {
    final updatedCount = await remote.markAllRead();

    if (_knownIds.isNotEmpty) {
      final nextFlags = Map<String, bool>.of(_readFlags);
      for (final id in _knownIds) {
        nextFlags[id] = true;
      }
      await _persistReadFlags(nextFlags);
    }

    return updatedCount;
  }

  Future<void> _persistReadFlags(Map<String, bool> nextFlags) async {
    await local.saveReadFlags(nextFlags);
    _readFlags
      ..clear()
      ..addAll(nextFlags);
  }
}
