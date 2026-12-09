import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';

class GetNotices {
  const GetNotices(this._repository);

  final NoticeRepository _repository;

  Future<List<Notice>> call({NoticeFilter filter = const NoticeFilter.all()}) {
    return _repository.getNotices(filter: filter);
  }
}
