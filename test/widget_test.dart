import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_notice_repository.dart';
import 'support/pump_notice_app.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('boots on the notices route in English', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(id: 'n_001', titleEn: 'Class rescheduled'),
        buildNotice(id: 'n_002', titleEn: 'Exam reminder', isRead: true),
      ],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('Exam reminder'), findsOneWidget);
  });

  testWidgets('switches to Bangla from the language menu', (tester) async {
    final repository = FakeNoticeRepository(
      notices: <Notice>[
        buildNotice(
          titleEn: 'Class rescheduled',
          titleBn: 'ক্লাসের সময় পরিবর্তন',
        ),
      ],
    );

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাংলা').last);
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
  });

  testWidgets('toggles the theme from the app bar', (tester) async {
    final repository = FakeNoticeRepository(notices: <Notice>[buildNotice()]);

    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    final before = Theme.of(tester.element(find.text('Notices'))).brightness;
    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('Notices'))).brightness,
      isNot(before),
    );
  });
}
