import 'dart:convert';

import 'package:notice_101/core/error/failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class NoticeLocalDataSource {
  Map<String, bool> readFlags();

  Future<void> saveReadFlags(Map<String, bool> flags);
}

class SharedPreferencesNoticeLocalDataSource implements NoticeLocalDataSource {
  SharedPreferencesNoticeLocalDataSource(this._preferences);

  static const String storageKey = 'notice_read_flags_v1';

  final SharedPreferences _preferences;

  @override
  Map<String, bool> readFlags() {
    final encoded = _preferences.getString(storageKey);
    if (encoded == null) {
      return <String, bool>{};
    }

    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map<String, dynamic>) {
        return <String, bool>{};
      }

      final flags = <String, bool>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is bool) {
          flags[entry.key] = value;
        }
      }
      return flags;
    } on FormatException {
      return <String, bool>{};
    }
  }

  @override
  Future<void> saveReadFlags(Map<String, bool> flags) async {
    try {
      final saved = await _preferences.setString(storageKey, jsonEncode(flags));
      if (!saved) {
        throw const StorageFailure(
          debugMessage: 'SharedPreferences rejected the write',
        );
      }
    } on Failure {
      rethrow;
    } catch (error) {
      throw StorageFailure(debugMessage: error.toString());
    }
  }
}
