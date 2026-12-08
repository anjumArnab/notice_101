import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_colors.dart';

/// Semantic colours that are not part of Material's [ColorScheme].
///
/// Exposed as a [ThemeExtension] so widgets can express "unread surface" or
/// "muted text" without checking brightness themselves.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.unreadSurface,
    required this.unreadAccent,
    required this.cardSurface,
    required this.cardBorder,
    required this.mutedText,
  });

  static const AppPalette light = AppPalette(
    unreadSurface: AppColors.primaryContainer,
    unreadAccent: AppColors.primary,
    cardSurface: AppColors.cardLight,
    cardBorder: AppColors.outlineLight,
    mutedText: AppColors.mutedLight,
  );

  static const AppPalette dark = AppPalette(
    unreadSurface: AppColors.unreadDark,
    unreadAccent: AppColors.primaryDark,
    cardSurface: AppColors.cardDark,
    cardBorder: AppColors.outlineDark,
    mutedText: AppColors.mutedDark,
  );

  /// Tinted background for an unread notice card.
  final Color unreadSurface;

  /// Strong accent used for the unread marker and badge.
  final Color unreadAccent;

  /// Default background for a read notice card.
  final Color cardSurface;

  /// Hairline border around notice cards.
  final Color cardBorder;

  /// Secondary text such as timestamps and helper copy.
  final Color mutedText;

  @override
  AppPalette copyWith({
    Color? unreadSurface,
    Color? unreadAccent,
    Color? cardSurface,
    Color? cardBorder,
    Color? mutedText,
  }) {
    return AppPalette(
      unreadSurface: unreadSurface ?? this.unreadSurface,
      unreadAccent: unreadAccent ?? this.unreadAccent,
      cardSurface: cardSurface ?? this.cardSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      unreadAccent: Color.lerp(unreadAccent, other.unreadAccent, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
    );
  }
}
