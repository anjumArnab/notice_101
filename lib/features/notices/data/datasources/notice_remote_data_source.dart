import 'package:dio/dio.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/data/models/notice_model.dart';

class NoticeRemoteDataSource {
  NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<NoticeModel>> fetchNotices({bool unreadOnly = false}) {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly
            ? <String, dynamic>{'filter': 'unread'}
            : null,
      );

      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty notices response');
      }

      final rawNotices = data['notices'];
      if (rawNotices is! List<dynamic>) {
        throw const FormatException('Missing notices list');
      }

      return rawNotices
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Notice must be a JSON object');
            }
            return NoticeModel.fromJson(item);
          })
          .toList(growable: false);
    });
  }

  Future<void> markRead(String noticeId) {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/${Uri.encodeComponent(noticeId)}/read',
      );

      final data = response.data;
      if (data == null || data['is_read'] != true) {
        throw const FormatException('Read response did not confirm the save');
      }
    });
  }

  Future<void> markUnread(String noticeId) {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/${Uri.encodeComponent(noticeId)}/unread',
      );

      final data = response.data;
      if (data == null || data['is_read'] != false) {
        throw const FormatException('Unread response did not confirm the save');
      }
    });
  }

  Future<int> markAllRead() {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );

      final updated = response.data?['updated'];
      if (updated is int) {
        return updated;
      }
      if (updated is num) {
        return updated.toInt();
      }
      throw const FormatException('Read-all response is missing a count');
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnexpectedFailure(debugMessage: error.message);
    } catch (error) {
      throw UnexpectedFailure(debugMessage: error.toString());
    }
  }

  Failure _mapDioException(DioException error) {
    final status = error.response?.statusCode;
    if (status == 404) {
      return NotFoundFailure(debugMessage: error.message);
    }
    if (status != null && status >= 500) {
      return NetworkFailure(debugMessage: 'HTTP $status');
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate => NetworkFailure(
        debugMessage: error.message,
      ),
      _ => UnexpectedFailure(debugMessage: error.message),
    };
  }
}
