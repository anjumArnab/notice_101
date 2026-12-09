import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    // easy_localization caches translation assets on rootBundle. Without
    // clearing that cache, later tests reuse a future created in a previous
    // test zone and never finish loading.
    rootBundle.clear();
  });

  Widget buildApp() {
    return ProviderScope(
      child: EasyLocalization(
        supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        saveLocale: false,
        child: const NoticeApp(),
      ),
    );
  }

  testWidgets('boots on the notices route in English', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Your notices will appear here.'), findsOneWidget);
  });

  testWidgets('switches to Bangla from the language menu', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাংলা').last);
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('আপনার নোটিশগুলো এখানে দেখা যাবে।'), findsOneWidget);
  });

  testWidgets('toggles the theme from the app bar', (tester) async {
    await tester.pumpWidget(buildApp());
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
