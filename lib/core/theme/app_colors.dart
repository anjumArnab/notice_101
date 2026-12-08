import 'package:flutter/material.dart';

/// Brand and support colours for Notice 101.
///
/// Widgets must read colours from the active [ThemeData] (or the
/// [AppPalette] theme extension) instead of referencing these tokens directly.
abstract final class AppColors {
  /// Teal used for primary actions and unread accents.
  static const Color primary = Color(0xFF0891B2);

  /// Tinted surface that makes an unread notice stand out in light mode.
  static const Color primaryContainer = Color(0xFFE6F6FA);

  /// Deep blue-green used for text and the snackbar surface.
  static const Color ink = Color(0xFF0F2530);

  /// The single error colour used for failures.
  static const Color error = Color(0xFFE5484D);

  // Supporting tones derived from the brand palette.
  static const Color primaryDark = Color(0xFF38C6E8);
  static const Color surfaceLight = Color(0xFFF7FBFC);
  static const Color surfaceDark = Color(0xFF0B1B22);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF0F2530);
  static const Color onSurfaceLight = Color(0xFF0F2530);
  static const Color onSurfaceDark = Color(0xFFE8F1F4);
  static const Color mutedLight = Color(0xFF5C7480);
  static const Color mutedDark = Color(0xFF9CB3BD);
  static const Color outlineLight = Color(0xFFC9DCE2);
  static const Color outlineDark = Color(0xFF26424D);
  static const Color unreadDark = Color(0xFF0F3340);
}
