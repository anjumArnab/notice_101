import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

class MarkNoticeAsRead {
  const MarkNoticeAsRead(this._repository);

  final NoticeRepository _repository;

  Future<void> call(String noticeId) => _repository.markAsRead(noticeId);
}
