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

/// Composition root for the notices feature.
///
/// This is the only app-level place that knows both the data and presentation
/// layers. Screens never import the data layer.
List<Override> buildAppOverrides({
  required MockNoticeServer server,
  required SharedPreferences preferences,
  MockApiConfig? config,
}) {
  final debugSwitches = MockApiDebugSwitches();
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
