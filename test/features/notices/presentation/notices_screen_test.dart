import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_list_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_notice_repository.dart';
import '../../../support/pump_notice_app.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('shows the skeleton until the first request finishes', (
    tester,
  ) async {
    final repository = _DeferredNoticeRepository();

    await pumpNoticeApp(tester, repository: repository);
    await tester.pump();

    expect(find.byType(NoticeListSkeleton), findsOneWidget);

    repository.complete(<Notice>[buildNotice()]);
    await tester.pumpAndSettle();

    expect(find.byType(NoticeListSkeleton), findsNothing);
    expect(find.byType(NoticeCard), findsOneWidget);
  });

  testWidgets('filters between all and unread notices', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(id: 'n_001', titleEn: 'Unread class'),
        buildNotice(id: 'n_002', titleEn: 'Read exam', isRead: true),
      ],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('New'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text('Unread class'), findsOneWidget);
    expect(find.text('Read exam'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Read exam'), findsOneWidget);
  });

  testWidgets('filters by category chip', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(
          id: 'n_001',
          category: NoticeCategory.classes,
          titleEn: 'Class notice',
        ),
        buildNotice(
          id: 'n_002',
          category: NoticeCategory.exams,
          titleEn: 'Exam notice',
        ),
      ],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Exams'));
    await tester.pumpAndSettle();

    expect(find.text('Exam notice'), findsOneWidget);
    expect(find.text('Class notice'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Exams'));
    await tester.pumpAndSettle();

    expect(find.text('Class notice'), findsOneWidget);
  });

  testWidgets('expands a card and marks it read from the footer', (
    tester,
  ) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[buildNotice(titleEn: 'Class rescheduled')],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text('Mark read'), findsOneWidget);

    await tester.tap(find.text('Mark read'));
    await tester.pumpAndSettle();

    expect(find.text('Marked as read'), findsOneWidget);
    expect(repository.notices.single.isRead, isTrue);
  });

  testWidgets('marks all notices read', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(id: 'n_001', titleEn: 'First'),
        buildNotice(id: 'n_002', titleEn: 'Second'),
      ],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(repository.notices.every((notice) => notice.isRead), isTrue);
    expect(find.text('New'), findsNothing);
  });

  testWidgets('rolls back mark-all when saving fails, then retries', (
    tester,
  ) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[buildNotice(titleEn: 'Class rescheduled')],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    repository.failWith = const NetworkFailure();
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark all as read"), findsOneWidget);
    expect(repository.notices.single.isUnread, isTrue);
    expect(find.text('New'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.notices.single.isRead, isTrue);
    expect(find.text('New'), findsNothing);
  });

  testWidgets('shows the error state and retries the load', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[buildNotice(titleEn: 'Class rescheduled')],
    )..failWith = const NetworkFailure();

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('shows the empty state when there are no notices', (
    tester,
  ) async {
    final repository = FakeNoticeRepository(notices: <Notice>[]);

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('swipes to mark read and undoes it', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[buildNotice(titleEn: 'Class rescheduled')],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(NoticeCard), const Offset(300, 0));
    await tester.pumpAndSettle();

    expect(find.text('Marked as read'), findsOneWidget);
    expect(repository.notices.single.isRead, isTrue);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(repository.notices.single.isUnread, isTrue);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('swipes a read notice back to unread', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(titleEn: 'Class rescheduled', isRead: true),
      ],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(NoticeCard), const Offset(-300, 0));
    await tester.pumpAndSettle();

    expect(find.text('Marked as unread'), findsOneWidget);
    expect(repository.notices.single.isUnread, isTrue);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('pull to refresh loads the list again', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[buildNotice(titleEn: 'Class rescheduled')],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();
    expect(repository.requestedFilters, hasLength(1));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();

    expect(repository.requestedFilters.length, greaterThanOrEqualTo(2));
  });

  testWidgets('shows the skeleton while pull-to-refresh is loading', (
    tester,
  ) async {
    final repository = _RefreshDeferredNoticeRepository(
      notices: <Notice>[buildNotice(titleEn: 'Class rescheduled')],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();
    expect(find.text('Class rescheduled'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(NoticeListSkeleton), findsOneWidget);
    expect(find.byType(NoticeCard), findsNothing);

    repository.completeRefresh();
    await tester.pumpAndSettle();

    expect(find.byType(NoticeListSkeleton), findsNothing);
    expect(find.byType(NoticeCard), findsOneWidget);
  });

  testWidgets('lays out without overflow on a narrow phone', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(() {
      tester.view
        ..resetPhysicalSize()
        ..resetDevicePixelRatio();
    });

    final repository = FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(id: 'n_001', titleEn: 'Class rescheduled'),
        buildNotice(
          id: 'n_002',
          titleEn: 'A much longer exam reminder title for wrapping',
          bodyEn:
              'This body is long enough to wrap over several lines and prove '
              'that the card grows instead of overflowing its bounds.',
        ),
      ],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

/// Serves the first load immediately, then waits on a completer so a test can
/// observe the pull-to-refresh loading UI.
class _RefreshDeferredNoticeRepository implements NoticeRepository {
  _RefreshDeferredNoticeRepository({required this.notices});

  final List<Notice> notices;
  final Completer<List<Notice>> _refreshCompleter = Completer<List<Notice>>();
  int _calls = 0;

  void completeRefresh() => _refreshCompleter.complete(notices);

  @override
  Future<List<Notice>> getNotices({
    NoticeFilter filter = const NoticeFilter.all(),
  }) {
    _calls++;
    if (_calls == 1) {
      return Future<List<Notice>>.value(notices);
    }
    return _refreshCompleter.future;
  }

  @override
  Future<void> markAsRead(String noticeId) async {}

  @override
  Future<void> markAsUnread(String noticeId) async {}

  @override
  Future<int> markAllAsRead() async => 0;
}

class _DeferredNoticeRepository implements NoticeRepository {
  final Completer<List<Notice>> _completer = Completer<List<Notice>>();

  void complete(List<Notice> notices) => _completer.complete(notices);

  @override
  Future<List<Notice>> getNotices({
    NoticeFilter filter = const NoticeFilter.all(),
  }) {
    return _completer.future;
  }

  @override
  Future<void> markAsRead(String noticeId) async {}

  @override
  Future<void> markAsUnread(String noticeId) async {}

  @override
  Future<int> markAllAsRead() async => 0;
}
