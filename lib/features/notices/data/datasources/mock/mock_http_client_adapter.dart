import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice_101/core/debug/mock_api_debug_switches.dart';
import 'package:notice_101/features/notices/data/datasources/mock/mock_notice_server.dart';

class MockHttpClientAdapter implements HttpClientAdapter {
  MockHttpClientAdapter({
    required this.server,
    required this.debugSwitches,
    this.delay = const Duration(seconds: 5),
  });

  final MockNoticeServer server;
  final MockApiDebugSwitches debugSwitches;
  final Duration delay;

  static final RegExp _readStatePattern = RegExp(
    r'^/notices/([^/]+)/(read|unread)$',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final method = options.method.toUpperCase();
    final path = options.uri.path;

    if (method == 'GET' && path == '/notices') {
      if (debugSwitches.consumeLoadFailure()) {
        return _json(500, <String, dynamic>{
          'message': 'Simulated load failure',
        });
      }

      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      return _json(
        200,
        server.listNotices(
          unreadOnly: unreadOnly,
          empty: debugSwitches.consumeEmptyLoad(),
        ),
      );
    }

    if (method == 'POST' && path == '/notices/read-all') {
      if (debugSwitches.consumeSaveFailure()) {
        return _json(500, <String, dynamic>{
          'message': 'Simulated save failure',
        });
      }
      return _json(200, server.markAllRead());
    }

    final readStateMatch = _readStatePattern.firstMatch(path);
    if (method == 'POST' && readStateMatch != null) {
      if (debugSwitches.consumeSaveFailure()) {
        return _json(500, <String, dynamic>{
          'message': 'Simulated save failure',
        });
      }

      final id = Uri.decodeComponent(readStateMatch.group(1)!);
      final isRead = readStateMatch.group(2) == 'read';
      try {
        return _json(200, server.setRead(id, isRead: isRead));
      } on StateError {
        return _json(404, <String, dynamic>{'message': 'Notice not found'});
      }
    }

    return _json(404, <String, dynamic>{'message': 'Unknown mock endpoint'});
  }

  ResponseBody _json(int statusCode, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
