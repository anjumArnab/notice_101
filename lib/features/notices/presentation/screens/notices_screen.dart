import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/theme/theme_context.dart';
import 'package:notice_101/core/theme/theme_mode_controller.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_category_filter_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_board_background.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_list_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_state_view.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_swipe_background.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final Set<String> _expandedIds = <String>{};
  bool _markingAll = false;
  bool _isRefreshing = false;

  @override
  Widget build(BuildContext context) {
    final asyncNotices = ref.watch(noticesControllerProvider);
    final notices = ref.watch(visibleNoticesProvider);
    final unreadCount = ref.watch(unreadNoticeCountProvider);
    final status = ref.watch(noticeFilterControllerProvider);
    final category = ref.watch(noticeCategoryFilterControllerProvider);
    final spacing = context.spacing;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final size = MediaQuery.sizeOf(context);
    final horizontal = size.width > 760 ? (size.width - 720) / 2 : spacing.lg;

    // Show the skeleton for a cold start and while a pull-to-refresh (or a
    // retry from the error state) is in flight.
    final showSkeleton =
        _isRefreshing || (asyncNotices.isLoading && !asyncNotices.hasValue);
    final showInitialError = asyncNotices.hasError && !asyncNotices.hasValue;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('noticesTitle')),
        actions: <Widget>[
          PopupMenuButton<Locale>(
            tooltip: context.tr('language'),
            icon: const Icon(Icons.translate),
            onSelected: context.setLocale,
            itemBuilder: (context) => <PopupMenuEntry<Locale>>[
              PopupMenuItem<Locale>(
                value: const Locale('en'),
                child: Text(context.tr('english')),
              ),
              PopupMenuItem<Locale>(
                value: const Locale('bn'),
                child: Text(context.tr('bangla')),
              ),
            ],
          ),
          IconButton(
            tooltip: context.tr('toggleTheme'),
            onPressed: () => ref
                .read(themeModeControllerProvider.notifier)
                .toggle(isDark: isDark),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          SizedBox(width: spacing.sm),
        ],
      ),
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: NoticeBoardBackground()),
          RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    spacing.sm,
                    horizontal,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: NoticesHeader(
                      unreadCount: unreadCount,
                      status: status,
                      category: category,
                      markingAll: _markingAll,
                      onSelectAll: () => ref
                          .read(noticeFilterControllerProvider.notifier)
                          .selectAll(),
                      onSelectUnread: () => ref
                          .read(noticeFilterControllerProvider.notifier)
                          .selectUnread(),
                      onCategoryToggled: (value) => ref
                          .read(noticeCategoryFilterControllerProvider.notifier)
                          .toggle(value),
                      onMarkAllRead: _markAllRead,
                    ),
                  ),
                ),
                if (showSkeleton)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      spacing.lg,
                      horizontal,
                      0,
                    ),
                    sliver: const SliverToBoxAdapter(
                      child: NoticeListSkeleton(),
                    ),
                  )
                else if (showInitialError)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: NoticeErrorState(onRetry: _refresh),
                  )
                else if (notices.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(context, status, category),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      spacing.lg,
                      horizontal,
                      0,
                    ),
                    sliver: SliverList.separated(
                      itemCount: notices.length,
                      itemBuilder: (context, index) {
                        final notice = notices[index];
                        return _buildSwipeableCard(notice);
                      },
                      separatorBuilder: (context, index) =>
                          SizedBox(height: spacing.md),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: spacing.xxl + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    NoticeFilter status,
    NoticeCategory? category,
  ) {
    final isUnreadTab = status is NoticeFilterUnread;
    final hasFilter = isUnreadTab || category != null;

    final String titleKey;
    final String bodyKey;
    final IconData icon;

    if (isUnreadTab) {
      titleKey = 'emptyUnreadTitle';
      bodyKey = 'emptyUnreadBody';
      icon = Icons.mark_email_read_outlined;
    } else if (category != null) {
      titleKey = 'emptyCategoryTitle';
      bodyKey = 'emptyCategoryBody';
      icon = Icons.filter_alt_off_outlined;
    } else {
      titleKey = 'emptyAllTitle';
      bodyKey = 'emptyAllBody';
      icon = Icons.inbox_outlined;
    }

    return NoticeStateView(
      icon: icon,
      title: context.tr(titleKey),
      body: context.tr(bodyKey),
      actionLabel: hasFilter ? context.tr('showAll') : null,
      onAction: hasFilter ? _showAll : null,
    );
  }

  Widget _buildSwipeableCard(Notice notice) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final isUnread = notice.isUnread;
    final actionColor = isUnread ? scheme.primary : palette.mutedText;
    final label = context.tr(isUnread ? 'markRead' : 'markUnread');
    final icon = isUnread
        ? Icons.check_circle_outline
        : Icons.mark_email_unread_outlined;

    return Dismissible(
      key: ValueKey<String>('notice-${notice.id}'),
      direction: DismissDirection.horizontal,
      dismissThresholds: const <DismissDirection, double>{
        DismissDirection.startToEnd: 0.28,
        DismissDirection.endToStart: 0.28,
      },
      background: NoticeSwipeBackground(
        label: label,
        icon: icon,
        color: actionColor,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: NoticeSwipeBackground(
        label: label,
        icon: icon,
        color: actionColor,
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (direction) {
        _toggleRead(notice, announce: true);
        return Future<bool>.value(false);
      },
      child: NoticeCard(
        key: ValueKey<String>(notice.id),
        notice: notice,
        expanded: _expandedIds.contains(notice.id),
        onTap: () => _toggleExpanded(notice),
        onToggleRead: () => _toggleRead(notice, announce: true),
      ),
    );
  }

  void _toggleExpanded(Notice notice) {
    setState(() {
      if (!_expandedIds.remove(notice.id)) {
        _expandedIds.add(notice.id);
      }
    });
  }

  void _toggleRead(Notice notice, {bool announce = false}) {
    unawaited(_setRead(notice.id, isRead: notice.isUnread, announce: announce));
  }

  Future<void> _setRead(
    String noticeId, {
    required bool isRead,
    required bool announce,
  }) async {
    final successMessage = context.tr(isRead ? 'markedRead' : 'markedUnread');
    final failureMessage = context.tr('saveFailed');
    final undoLabel = context.tr('undo');
    final retryLabel = context.tr('retry');

    final request = ref
        .read(noticesControllerProvider.notifier)
        .setRead(noticeId, isRead: isRead);

    if (announce) {
      _showSnackBar(
        successMessage,
        action: SnackBarAction(
          label: undoLabel,
          onPressed: () =>
              unawaited(_setRead(noticeId, isRead: !isRead, announce: false)),
        ),
      );
    }

    try {
      await request;
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar(
        failureMessage,
        action: SnackBarAction(
          label: retryLabel,
          onPressed: () =>
              unawaited(_setRead(noticeId, isRead: isRead, announce: false)),
        ),
      );
    }
  }

  Future<void> _markAllRead() async {
    if (_markingAll) {
      return;
    }
    final failureMessage = context.tr('markAllFailed');
    final retryLabel = context.tr('retry');

    setState(() => _markingAll = true);
    try {
      await ref.read(noticesControllerProvider.notifier).markAllAsRead();
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar(
        failureMessage,
        action: SnackBarAction(
          label: retryLabel,
          onPressed: () => unawaited(_markAllRead()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _markingAll = false);
      }
    }
  }

  Future<void> _refresh() async {
    if (_isRefreshing) {
      return;
    }
    final failureMessage = context.tr('errorTitle');
    final retryLabel = context.tr('retry');

    setState(() => _isRefreshing = true);
    try {
      await ref.read(noticesControllerProvider.notifier).refresh();
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar(
        failureMessage,
        action: SnackBarAction(
          label: retryLabel,
          onPressed: () => unawaited(_refresh()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  void _showAll() {
    ref.read(noticeFilterControllerProvider.notifier).selectAll();
    ref.read(noticeCategoryFilterControllerProvider.notifier).clear();
  }

  void _showSnackBar(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }
}
