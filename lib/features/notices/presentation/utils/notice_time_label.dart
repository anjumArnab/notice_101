import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:notice_101/features/notices/domain/entities/notice_time.dart';

String formatNoticeTime(
  BuildContext context,
  NoticeTime time, {
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();
  final minutes =
      reference.hour * 60 + reference.minute - time.minutesSinceMidnight;

  if (minutes < 0) {
    return context.tr('yesterday');
  }
  if (minutes < 1) {
    return context.tr('justNow');
  }
  if (minutes < 60) {
    return context.tr(
      'minutesAgo',
      namedArgs: <String, String>{'count': '$minutes'},
    );
  }

  final hours = minutes ~/ 60;
  if (hours < 24) {
    return context.tr(
      'hoursAgo',
      namedArgs: <String, String>{'count': '$hours'},
    );
  }
  return context.tr('yesterday');
}
