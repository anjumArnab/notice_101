import 'package:flutter_riverpod/misc.dart';
import 'package:notice_101/core/debug/mock_api_debug_switches.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_dio.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Override> buildAppOverrides({
  required MockNoticeServer server,
  required SharedPreferences preferences,
  MockApiConfig? config,
}) {
  // `--dart-define=MOCK_FAIL_LOAD=true` (and friends) makes the first launch
  // land directly on the error or empty state for screenshots and recordings.
  final debugSwitches = MockApiDebugSwitches(
    failFirstLoad: const bool.fromEnvironment('MOCK_FAIL_LOAD'),
    failFirstSave: const bool.fromEnvironment('MOCK_FAIL_SAVE'),
    emptyFirstLoad: const bool.fromEnvironment('MOCK_EMPTY_LOAD'),
  );
  final dio = createMockDio(
    server: server,
    debugSwitches: debugSwitches,
    config: config ?? MockApiConfig.fromEnvironment(),
  );

  final repository = NoticeRepositoryImpl(
    remote: NoticeRemoteDataSource(dio),
    local: SharedPreferencesNoticeLocalDataSource(preferences),
  );

  return <Override>[
    noticeRepositoryProvider.overrideWithValue(repository),
    mockApiDebugSwitchesProvider.overrideWithValue(debugSwitches),
  ];
}
