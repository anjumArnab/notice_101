import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/notice_time.dart';

import '../../../support/fake_notice_repository.dart';

void main() {
  group('Notice', () {
    test('exposes unread and attachment conveniences', () {
      final unread = buildNotice(
        attachmentUrl: 'https://example.com/recording',
      );

      expect(unread.isUnread, isTrue);
      expect(unread.hasAttachment, isTrue);
      expect(unread.copyWith(isRead: true).isUnread, isFalse);
    });

    test('treats missing or blank links as no attachment', () {
      expect(buildNotice().hasAttachment, isFalse);
      expect(buildNotice(attachmentUrl: '   ').hasAttachment, isFalse);
    });

    test('has value equality across every field', () {
      expect(buildNotice(), buildNotice());
      expect(buildNotice(id: 'n_002'), isNot(buildNotice()));
      expect(buildNotice(isRead: true), isNot(buildNotice()));
    });
  });

  group('NoticeTime', () {
    test('parses HH:mm:ss', () {
      final time = NoticeTime.parse('09:45:31');

      expect(time.hour, 9);
      expect(time.minute, 45);
      expect(time.second, 31);
      expect(time.minutesSinceMidnight, 585);
    });

    test('parses HH:mm with a zero second', () {
      final time = NoticeTime.parse('19:00');

      expect(time.hour, 19);
      expect(time.minute, 0);
      expect(time.second, 0);
    });

    test('trims surrounding whitespace', () {
      expect(
        NoticeTime.parse(' 07:05:09 '),
        const NoticeTime(hour: 7, minute: 5, second: 9),
      );
    });

    test('rejects malformed and out-of-range values', () {
      const invalid = <String>[
        '',
        '9',
        '09:',
        'ab:cd',
        '24:00',
        '12:60',
        '12:00:60',
        '1:2:3:4',
      ];

      for (final value in invalid) {
        expect(
          () => NoticeTime.parse(value),
          throwsFormatException,
          reason: 'Expected "$value" to be rejected',
        );
      }
    });

    test('orders by time of day and supports equality', () {
      final morning = NoticeTime.parse('09:45:00');
      final laterInTheSameMinute = NoticeTime.parse('09:45:30');
      final evening = NoticeTime.parse('19:00:00');

      expect(morning.compareTo(laterInTheSameMinute), lessThan(0));
      expect(laterInTheSameMinute.compareTo(morning), greaterThan(0));
      expect(evening.compareTo(morning), greaterThan(0));
      expect(morning, NoticeTime.parse('09:45'));
    });

    test('prints a padded, sortable representation', () {
      expect(const NoticeTime(hour: 5, minute: 7).toString(), '05:07:00');
    });
  });
}
