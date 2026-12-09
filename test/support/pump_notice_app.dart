import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_providers.dart';

Future<void> pumpNoticeApp(
  WidgetTester tester, {
  required NoticeRepository repository,
  Locale locale = const Locale('en'),
}) async {
  rootBundle.clear();

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        noticeRepositoryProvider.overrideWithValue(repository),
      ],
      child: EasyLocalization(
        supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: locale,
        saveLocale: false,
        child: const NoticeApp(),
      ),
    ),
  );
}
