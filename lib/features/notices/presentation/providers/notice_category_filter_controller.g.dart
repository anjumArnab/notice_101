// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_category_filter_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Optional category chip selection. `null` means "every category".
///
/// Tapping the selected chip clears it, which gives the row a natural way back
/// to the full list without a separate reset button.

@ProviderFor(NoticeCategoryFilterController)
final noticeCategoryFilterControllerProvider =
    NoticeCategoryFilterControllerProvider._();

/// Optional category chip selection. `null` means "every category".
///
/// Tapping the selected chip clears it, which gives the row a natural way back
/// to the full list without a separate reset button.
final class NoticeCategoryFilterControllerProvider
    extends $NotifierProvider<NoticeCategoryFilterController, NoticeCategory?> {
  /// Optional category chip selection. `null` means "every category".
  ///
  /// Tapping the selected chip clears it, which gives the row a natural way back
  /// to the full list without a separate reset button.
  NoticeCategoryFilterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeCategoryFilterControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeCategoryFilterControllerHash();

  @$internal
  @override
  NoticeCategoryFilterController create() => NoticeCategoryFilterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeCategory? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeCategory?>(value),
    );
  }
}

String _$noticeCategoryFilterControllerHash() =>
    r'c331cdf354ad1c50ce969318756a6658b55c6c6c';

/// Optional category chip selection. `null` means "every category".
///
/// Tapping the selected chip clears it, which gives the row a natural way back
/// to the full list without a separate reset button.

abstract class _$NoticeCategoryFilterController
    extends $Notifier<NoticeCategory?> {
  NoticeCategory? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeCategory?, NoticeCategory?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeCategory?, NoticeCategory?>,
              NoticeCategory?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
