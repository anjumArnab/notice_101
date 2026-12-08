import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_palette.dart';
import 'package:notice_101/core/theme/app_spacing.dart';

/// Convenience accessors for the app's theme extensions.
extension AppThemeContextX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  AppSpacing get spacing =>
      Theme.of(this).extension<AppSpacing>() ?? AppSpacing.standard;
}
