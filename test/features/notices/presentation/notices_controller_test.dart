import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_category_filter_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_providers.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';

import '../../../support/fake_notice_repository.dart';

void main() {
  ProviderContainer createContainer(FakeNoticeRepository repository) {
    final container = ProviderContainer(
      overrides: <Override>[
        noticeRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    // Keep the auto-dispose providers alive for the duration of the test.
    container
      ..listen(noticesControllerProvider, (_, _) {})
      ..listen(visibleNoticesProvider, (_, _) {})
      ..listen(unreadNoticeCountProvider, (_, _) {});
    return container;
  }

  FakeNoticeRepository threeNotices() {
    return FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(id: 'n_001', category: NoticeCategory.classes),
        buildNotice(id: 'n_002', category: NoticeCategory.exams, isRead: true),
        buildNotice(id: 'n_003', category: NoticeCategory.exams),
      ],
    );
  }

  group('NoticesController', () {
    test('loads the repository list', () async {
      final repository = threeNotices();
      final container = createContainer(repository);

      final notices = await container.read(noticesControllerProvider.future);

      expect(notices.map((notice) => notice.id), <String>[
        'n_001',
        'n_002',
        'n_003',
      ]);
      expect(container.read(unreadNoticeCountProvider), 2);
    });

    test('marks a notice read optimistically', () async {
      final repository = threeNotices();
      final container = createContainer(repository);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      final request = controller.markAsRead('n_001');

      // The list already changed before the repository future resolves.
      expect(
        container
            .read(noticesControllerProvider)
            .value!
            .firstWhere((notice) => notice.id == 'n_001')
            .isRead,
        isTrue,
      );
      await request;

      expect(repository.markedReadIds, <String>['n_001']);
    });

    test('rolls back an optimistic read when the write fails', () async {
      final repository = threeNotices();
      final container = createContainer(repository);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);
      repository.failWith = const NetworkFailure();

      await expectLater(
        controller.markAsRead('n_001'),
        throwsA(isA<NetworkFailure>()),
      );

      final notice = container
          .read(noticesControllerProvider)
          .value!
          .firstWhere((notice) => notice.id == 'n_001');
      expect(notice.isUnread, isTrue);
    });

    test('ignores a second tap while a write is in flight', () async {
      final repository = threeNotices();
      final container = createContainer(repository);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      final first = controller.markAsRead('n_001');
      final second = controller.markAsRead('n_001');
      await Future.wait<void>(<Future<void>>[first, second]);

      expect(repository.markedReadIds, <String>['n_001']);
    });

    test('marks a notice unread again', () async {
      final repository = threeNotices();
      final container = createContainer(repository);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      await controller.markAsUnread('n_002');

      expect(repository.markedUnreadIds, <String>['n_002']);
      expect(container.read(unreadNoticeCountProvider), 3);
    });

    test('rolls back mark-all and can retry', () async {
      final repository = threeNotices();
      final container = createContainer(repository);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);
      repository.failWith = const StorageFailure();

      await expectLater(
        controller.markAllAsRead(),
        throwsA(isA<StorageFailure>()),
      );
      expect(
        container
            .read(noticesControllerProvider)
            .value!
            .every((notice) => notice.isUnread),
        isFalse,
      );
      expect(container.read(unreadNoticeCountProvider), 2);

      repository.failWith = null;
      await controller.markAllAsRead();

      expect(
        container
            .read(noticesControllerProvider)
            .value!
            .every((notice) => notice.isRead),
        isTrue,
      );
      expect(container.read(unreadNoticeCountProvider), 0);
    });

    test('refresh loads again and keeps data when a refresh fails', () async {
      final repository = threeNotices();
      final container = createContainer(repository);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      await controller.refresh();
      expect(repository.requestedFilters, hasLength(2));

      repository.failWith = const NetworkFailure();
      await expectLater(controller.refresh(), throwsA(isA<NetworkFailure>()));

      final state = container.read(noticesControllerProvider);
      expect(state.hasValue, isTrue);
      expect(state.value, hasLength(3));
      expect(state.hasError, isFalse);
    });

    test('visible notices combine status and category filters', () async {
      final container = createContainer(threeNotices());
      await container.read(noticesControllerProvider.future);

      container.read(noticeFilterControllerProvider.notifier).selectUnread();
      expect(
        container.read(visibleNoticesProvider).map((notice) => notice.id),
        <String>['n_001', 'n_003'],
      );

      container
          .read(noticeCategoryFilterControllerProvider.notifier)
          .toggle(NoticeCategory.exams);
      expect(
        container.read(visibleNoticesProvider).map((notice) => notice.id),
        <String>['n_003'],
      );

      container.read(noticeFilterControllerProvider.notifier).selectAll();
      expect(
        container.read(visibleNoticesProvider).map((notice) => notice.id),
        <String>['n_002', 'n_003'],
      );
    });
  });

  group('NoticeCategoryFilterController', () {
    test('toggles the selected category off', () {
      final container = createContainer(threeNotices());
      final controller = container.read(
        noticeCategoryFilterControllerProvider.notifier,
      );

      controller.toggle(NoticeCategory.events);
      expect(
        container.read(noticeCategoryFilterControllerProvider),
        NoticeCategory.events,
      );

      controller.toggle(NoticeCategory.events);
      expect(container.read(noticeCategoryFilterControllerProvider), isNull);
    });
  });
}
