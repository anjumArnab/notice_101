import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/di.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_notice_server.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final noticesJson = await rootBundle.loadString('assets/data/notices.json');
  final server = MockNoticeServer.fromJsonString(noticesJson);

  runApp(
    ProviderScope(
      overrides: buildAppOverrides(server: server, preferences: preferences),
      child: EasyLocalization(
        supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        child: const NoticeApp(),
      ),
    ),
  );
}
