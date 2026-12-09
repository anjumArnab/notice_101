import 'package:dio/dio.dart';
import 'package:notice_101/core/debug/mock_api_debug_switches.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_http_client_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_notice_server.dart';

Dio createMockDio({
  required MockNoticeServer server,
  required MockApiDebugSwitches debugSwitches,
  MockApiConfig config = const MockApiConfig(),
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://mock.notice101.local',
      responseType: ResponseType.json,
      headers: <String, dynamic>{Headers.acceptHeader: Headers.jsonContentType},
    ),
  );

  dio.httpClientAdapter = MockHttpClientAdapter(
    server: server,
    debugSwitches: debugSwitches,
    delay: config.delay,
  );

  return dio;
}
