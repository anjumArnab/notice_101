import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

class MarkAllAsRead {
  const MarkAllAsRead(this._repository);

  final NoticeRepository _repository;

  Future<int> call() => _repository.markAllAsRead();
}
