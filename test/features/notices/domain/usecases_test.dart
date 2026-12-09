import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/usecases/get_notices.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_all_read.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_read.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_unread.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';

import '../../../support/fake_notice_repository.dart';

void main() {
  group('GetNotices', () {
    test('returns the repository result', () async {
      final notices = <Notice>[
        buildNotice(id: 'n_001'),
        buildNotice(id: 'n_002'),
      ];
      final repository = FakeNoticeRepository(notices: notices);

      final result = await GetNotices(repository)();

      expect(result, notices);
    });

    test('passes the requested filter to the repository', () async {
      final repository = FakeNoticeRepository(
        notices: <Notice>[
          buildNotice(id: 'read', isRead: true),
          buildNotice(id: 'unread'),
        ],
      );

      final result = await GetNotices(repository)(
        filter: const NoticeFilter.unread(),
      );

      expect(result.map((notice) => notice.id), <String>['unread']);
      expect(repository.requestedFilters, <NoticeFilter>[
        const NoticeFilter.unread(),
      ]);
    });

    test('propagates a typed failure', () async {
      final repository = FakeNoticeRepository()
        ..failWith = const NetworkFailure();

      await expectLater(
        GetNotices(repository)(),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('MarkNoticeAsRead', () {
    test('marks the requested notice as read', () async {
      final repository = FakeNoticeRepository(
        notices: <Notice>[
          buildNotice(id: 'n_001'),
          buildNotice(id: 'n_002'),
        ],
      );

      await MarkNoticeAsRead(repository)('n_002');

      expect(repository.markedReadIds, <String>['n_002']);
      expect(repository.notices.first.isRead, isFalse);
      expect(repository.notices.last.isRead, isTrue);
    });

    test('propagates a typed failure', () async {
      final repository = FakeNoticeRepository(notices: <Notice>[buildNotice()])
        ..failWith = const StorageFailure();

      await expectLater(
        MarkNoticeAsRead(repository)('n_001'),
        throwsA(isA<StorageFailure>()),
      );
      expect(repository.notices.single.isRead, isFalse);
    });
  });

  group('MarkNoticeAsUnread', () {
    test('reverts a read notice to unread', () async {
      final repository = FakeNoticeRepository(
        notices: <Notice>[
          buildNotice(id: 'n_001', isRead: true),
          buildNotice(id: 'n_002', isRead: true),
        ],
      );

      await MarkNoticeAsUnread(repository)('n_002');

      expect(repository.markedUnreadIds, <String>['n_002']);
      expect(repository.notices.first.isRead, isTrue);
      expect(repository.notices.last.isUnread, isTrue);
    });

    test(
      'propagates a typed failure without changing the repository',
      () async {
        final repository = FakeNoticeRepository(
          notices: <Notice>[buildNotice(isRead: true)],
        )..failWith = const StorageFailure();

        await expectLater(
          MarkNoticeAsUnread(repository)('n_001'),
          throwsA(isA<StorageFailure>()),
        );
        expect(repository.notices.single.isRead, isTrue);
      },
    );
  });

  group('MarkAllAsRead', () {
    test('returns how many notices changed', () async {
      final repository = FakeNoticeRepository(
        notices: <Notice>[
          buildNotice(id: 'n_001'),
          buildNotice(id: 'n_002', isRead: true),
          buildNotice(id: 'n_003'),
        ],
      );

      final updated = await MarkAllAsRead(repository)();

      expect(updated, 2);
      expect(repository.markAllCalls, 1);
      expect(repository.notices.every((notice) => notice.isRead), isTrue);
    });

    test(
      'propagates a typed failure without changing the repository',
      () async {
        final repository = FakeNoticeRepository(
          notices: <Notice>[buildNotice()],
        )..failWith = const NetworkFailure();

        await expectLater(
          MarkAllAsRead(repository)(),
          throwsA(isA<NetworkFailure>()),
        );
        expect(repository.notices.single.isUnread, isTrue);
      },
    );
  });
}
