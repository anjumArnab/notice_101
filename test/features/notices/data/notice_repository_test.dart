import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/mock_api_debug_switches.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_dio.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/models/notice_model.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notice_time.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';
import 'package:shared_preferences/shared_preferences.dart';

NoticeModel buildModel({
  required String id,
  required String category,
  required String publishedAt,
  bool isRead = false,
  String? attachmentUrl,
}) {
  return NoticeModel(
    id: id,
    category: category,
    titleEn: 'Title $id',
    titleBn: 'শিরোনাম $id',
    bodyEn: 'Body $id',
    bodyBn: 'বিস্তারিত $id',
    publishedAt: publishedAt,
    isRead: isRead,
    attachmentUrl: attachmentUrl,
  );
}

void main() {
  late List<NoticeModel> seed;
  late SharedPreferences preferences;
  late MockApiDebugSwitches debugSwitches;
  late MockNoticeServer server;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    debugSwitches = MockApiDebugSwitches();
    seed = <NoticeModel>[
      buildModel(id: 'n_001', category: 'classes', publishedAt: '09:45:00'),
      buildModel(
        id: 'n_002',
        category: 'exams',
        publishedAt: '16:00:00',
        isRead: true,
        attachmentUrl: 'https://example.com/result',
      ),
      buildModel(
        id: 'n_003',
        category: 'general',
        publishedAt: '11:00:00',
        isRead: true,
      ),
    ];
    server = MockNoticeServer(notices: seed);
  });

  NoticeRepositoryImpl buildRepository({
    MockNoticeServer? mockServer,
    NoticeLocalDataSource? local,
  }) {
    final dio = createMockDio(
      server: mockServer ?? server,
      debugSwitches: debugSwitches,
      config: MockApiConfig.instant,
    );
    return NoticeRepositoryImpl(
      remote: NoticeRemoteDataSource(dio),
      local: local ?? SharedPreferencesNoticeLocalDataSource(preferences),
    );
  }

  test('fetches, maps and sorts notices newest first', () async {
    final repository = buildRepository();

    final notices = await repository.getNotices();

    expect(notices.map((notice) => notice.id), <String>[
      'n_002',
      'n_003',
      'n_001',
    ]);
    expect(notices.first.category, NoticeCategory.exams);
    expect(notices.first.hasAttachment, isTrue);
    expect(notices.last.publishedAt, const NoticeTime(hour: 9, minute: 45));
  });

  test('returns only unread notices for the unread filter', () async {
    final repository = buildRepository();

    final notices = await repository.getNotices(
      filter: const NoticeFilter.unread(),
    );

    expect(notices.map((notice) => notice.id), <String>['n_001']);
  });

  test('returns only the selected category', () async {
    final repository = buildRepository();

    final notices = await repository.getNotices(
      filter: const NoticeFilter.category(NoticeCategory.general),
    );

    expect(notices.map((notice) => notice.id), <String>['n_003']);
  });

  test('marks one notice read and survives a simulated restart', () async {
    final repository = buildRepository();
    await repository.getNotices();

    await repository.markAsRead('n_001');

    final refreshed = await repository.getNotices();
    expect(
      refreshed.firstWhere((notice) => notice.id == 'n_001').isRead,
      isTrue,
    );

    final persisted = SharedPreferencesNoticeLocalDataSource(preferences);
    expect(persisted.readFlags()['n_001'], isTrue);

    // A fresh server starts from the original JSON, as after an app restart.
    final restarted = buildRepository(
      mockServer: MockNoticeServer(notices: seed),
    );
    final afterRestart = await restarted.getNotices();
    expect(
      afterRestart.firstWhere((notice) => notice.id == 'n_001').isRead,
      isTrue,
    );
  });

  test('marks a notice unread again and persists the override', () async {
    final repository = buildRepository();
    await repository.getNotices();

    await repository.markAsRead('n_001');
    await repository.markAsUnread('n_001');

    final refreshed = await repository.getNotices();
    expect(
      refreshed.firstWhere((notice) => notice.id == 'n_001').isUnread,
      isTrue,
    );

    final persisted = SharedPreferencesNoticeLocalDataSource(preferences);
    expect(persisted.readFlags()['n_001'], isFalse);

    // The seed JSON still says n_001 is unread, but a locally read notice must
    // stay read too; the override works in both directions.
    await repository.markAsRead('n_001');
    final restarted = buildRepository(
      mockServer: MockNoticeServer(notices: seed),
    );
    final afterRestart = await restarted.getNotices();
    expect(
      afterRestart.firstWhere((notice) => notice.id == 'n_001').isRead,
      isTrue,
    );
  });

  test('marks all known notices read and persists the change', () async {
    final repository = buildRepository();
    await repository.getNotices();

    final updated = await repository.markAllAsRead();

    expect(updated, 1);
    final refreshed = await repository.getNotices();
    expect(refreshed.every((notice) => notice.isRead), isTrue);

    final restarted = buildRepository(
      mockServer: MockNoticeServer(notices: seed),
    );
    final afterRestart = await restarted.getNotices();
    expect(afterRestart.every((notice) => notice.isRead), isTrue);
  });

  test('a load failure fails once and the retry succeeds', () async {
    final repository = buildRepository();
    debugSwitches.failNextLoad();

    await expectLater(repository.getNotices(), throwsA(isA<NetworkFailure>()));

    expect(debugSwitches.loadFailurePending, isFalse);
    expect(await repository.getNotices(), isNotEmpty);
  });

  test('a save failure fails once and leaves the notice unread', () async {
    final repository = buildRepository();
    await repository.getNotices();
    debugSwitches.failNextSave();

    await expectLater(
      repository.markAsRead('n_001'),
      throwsA(isA<NetworkFailure>()),
    );

    final afterFailure = await repository.getNotices();
    expect(
      afterFailure.firstWhere((notice) => notice.id == 'n_001').isUnread,
      isTrue,
    );

    await repository.markAsRead('n_001');
    final afterRetry = await repository.getNotices();
    expect(
      afterRetry.firstWhere((notice) => notice.id == 'n_001').isRead,
      isTrue,
    );
  });

  test('an empty response is served once then normal data returns', () async {
    final repository = buildRepository();
    debugSwitches.serveEmptyNextLoad();

    expect(await repository.getNotices(), isEmpty);
    expect(debugSwitches.emptyLoadPending, isFalse);
    expect(await repository.getNotices(), isNotEmpty);
  });

  test('an unknown notice id becomes NotFoundFailure', () async {
    final repository = buildRepository();
    await repository.getNotices();

    await expectLater(
      repository.markAsRead('missing'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('a storage failure propagates without updating local state', () async {
    final failingLocal = _FailingLocalDataSource();
    final repository = buildRepository(local: failingLocal);

    await expectLater(
      repository.markAsRead('n_001'),
      throwsA(isA<StorageFailure>()),
    );
    expect(failingLocal.flags, isEmpty);
  });
}

class _FailingLocalDataSource implements NoticeLocalDataSource {
  Map<String, bool> flags = <String, bool>{};

  @override
  Map<String, bool> readFlags() => Map<String, bool>.of(flags);

  @override
  Future<void> saveReadFlags(Map<String, bool> flags) async {
    throw const StorageFailure();
  }
}
