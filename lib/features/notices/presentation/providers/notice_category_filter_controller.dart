import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'notice_category_filter_controller.g.dart';

@riverpod
class NoticeCategoryFilterController extends _$NoticeCategoryFilterController {
  @override
  NoticeCategory? build() => null;

  void toggle(NoticeCategory category) {
    state = state == category ? null : category;
  }

  void clear() => state = null;
}
