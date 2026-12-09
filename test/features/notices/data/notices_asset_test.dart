import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/mappers/notice_mapper.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the mock delay defaults to five seconds', () {
    expect(const MockApiConfig().delay, const Duration(seconds: 5));
    expect(MockApiConfig.fast.delay, const Duration(milliseconds: 300));
    expect(MockApiConfig.instant.delay, Duration.zero);
  });

  test('the bundled asset contains twelve valid bilingual notices', () async {
    final source = await rootBundle.loadString('assets/data/notices.json');
    final server = MockNoticeServer.fromJsonString(source);

    expect(server.notices, hasLength(12));
    expect(server.notices.map((notice) => notice.id).toSet(), hasLength(12));

    final notices = server.notices.map((notice) => notice.toEntity()).toList();
    expect(notices.every((notice) => notice.titleEn.isNotEmpty), isTrue);
    expect(notices.every((notice) => notice.titleBn.isNotEmpty), isTrue);
    expect(notices.every((notice) => notice.bodyEn.isNotEmpty), isTrue);
    expect(notices.every((notice) => notice.bodyBn.isNotEmpty), isTrue);
    expect(
      notices.map((notice) => notice.category).toSet(),
      containsAll(<NoticeCategory>[
        NoticeCategory.classes,
        NoticeCategory.general,
        NoticeCategory.exams,
        NoticeCategory.events,
      ]),
    );
    expect(notices.where((notice) => notice.hasAttachment), isNotEmpty);
    expect(notices.where((notice) => notice.isUnread), isNotEmpty);
    expect(notices.where((notice) => notice.isRead), isNotEmpty);
  });
}
