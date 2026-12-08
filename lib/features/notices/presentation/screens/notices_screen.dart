import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/theme/theme_context.dart';
import 'package:notice_101/core/theme/theme_mode_controller.dart';

/// Phase 1 shell for the single notices route.
///
/// The real list, states and interactions replace this body in phase 4.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final isDark = theme.brightness == Brightness.dark;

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
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(spacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.campaign_outlined,
                      size: 34,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: spacing.xl),
                  Text(
                    context.tr('noticesSubtitle'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: spacing.sm),
                  Text(
                    context.tr('noticesComingSoon'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.palette.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
