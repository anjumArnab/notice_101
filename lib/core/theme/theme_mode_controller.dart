import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_controller.g.dart';

/// Controls whether the app follows the system theme or uses an explicit mode.
@riverpod
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) => state = mode;

  /// Switches to the opposite of the currently visible brightness.
  void toggle({required bool isDark}) {
    state = isDark ? ThemeMode.light : ThemeMode.dark;
  }
}
