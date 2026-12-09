import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';

import '../../../support/fake_notice_repository.dart';

void main() {
  final unreadClasses = buildNotice(
    id: 'unread-classes',
    category: NoticeCategory.classes,
  );
  final readClasses = buildNotice(
    id: 'read-classes',
    category: NoticeCategory.classes,
    isRead: true,
  );
  final unreadExams = buildNotice(
    id: 'unread-exams',
    category: NoticeCategory.exams,
  );

  group('NoticeFilter.matches', () {
    test('all keeps read and unread notices', () {
      const filter = NoticeFilter.all();

      expect(filter.matches(unreadClasses), isTrue);
      expect(filter.matches(readClasses), isTrue);
      expect(filter.matches(unreadExams), isTrue);
    });

    test('unread keeps only unread notices', () {
      const filter = NoticeFilter.unread();

      expect(filter.matches(unreadClasses), isTrue);
      expect(filter.matches(readClasses), isFalse);
      expect(filter.matches(unreadExams), isTrue);
    });

    test('category keeps that category regardless of read state', () {
      const filter = NoticeFilter.category(NoticeCategory.classes);

      expect(filter.matches(unreadClasses), isTrue);
      expect(filter.matches(readClasses), isTrue);
      expect(filter.matches(unreadExams), isFalse);
    });

    test('has value equality for selected chips', () {
      expect(const NoticeFilter.all(), const NoticeFilter.all());
      expect(
        const NoticeFilter.category(NoticeCategory.exams),
        const NoticeFilter.category(NoticeCategory.exams),
      );
      expect(
        const NoticeFilter.category(NoticeCategory.exams),
        isNot(const NoticeFilter.category(NoticeCategory.classes)),
      );
      expect(const NoticeFilter.unread(), isNot(const NoticeFilter.all()));
    });
  });
}
