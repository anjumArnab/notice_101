import 'dart:convert';
import 'package:notice_101/features/notices/data/models/notice_model.dart';

class MockNoticeServer {
  MockNoticeServer({required List<NoticeModel> notices})
    : _notices = <NoticeModel>[...notices];

  factory MockNoticeServer.fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Notices asset must be a JSON object');
    }

    final rawNotices = decoded['notices'];
    if (rawNotices is! List<dynamic>) {
      throw const FormatException('Notices asset must contain a notices list');
    }

    final notices = rawNotices
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Each notice must be a JSON object');
          }
          return NoticeModel.fromJson(item);
        })
        .toList(growable: false);

    return MockNoticeServer(notices: notices);
  }

  final List<NoticeModel> _notices;

  List<NoticeModel> get notices => List<NoticeModel>.unmodifiable(_notices);

  Map<String, dynamic> listNotices({
    bool unreadOnly = false,
    bool empty = false,
  }) {
    final visible = empty
        ? const <NoticeModel>[]
        : unreadOnly
        ? _notices.where((notice) => !notice.isRead).toList(growable: false)
        : _notices;

    return <String, dynamic>{
      'server_time': DateTime.now().toUtc().toIso8601String(),
      'notices': visible
          .map((notice) => notice.toJson())
          .toList(growable: false),
    };
  }

  /// Marks one notice read and returns the contract shape.
  ///
  /// Throws [StateError] when the id is unknown; the adapter turns that into a
  /// 404 response.
  Map<String, dynamic> markRead(String id) {
    final index = _notices.indexWhere((notice) => notice.id == id);
    if (index == -1) {
      throw StateError('Unknown notice id: $id');
    }

    _notices[index] = _notices[index].copyWith(isRead: true);
    return <String, dynamic>{'id': id, 'is_read': true};
  }

  Map<String, dynamic> markAllRead() {
    var updated = 0;
    for (var i = 0; i < _notices.length; i++) {
      if (!_notices[i].isRead) {
        _notices[i] = _notices[i].copyWith(isRead: true);
        updated++;
      }
    }
    return <String, dynamic>{'updated': updated};
  }
}
