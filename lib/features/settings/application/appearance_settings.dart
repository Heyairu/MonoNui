import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mono_nui/app/navigation_style.dart';
import 'package:mono_nui/app/theme/theme_palette.dart';
import 'package:mono_nui/app/toolbar_mode.dart';

final appearanceSettingsProvider =
    NotifierProvider<AppearanceSettingsController, AppearanceSettings>(
      () => AppearanceSettingsController(),
    );

@immutable
class AppearanceSettings {
  const AppearanceSettings({
    this.themeMode = ThemeMode.system,
    this.fontSize = defaultFontSize,
    this.themeColor = Colors.lightBlue,
    this.themePreset = AppThemePreset.standard,
    this.navigationStyle = NavigationStyle.railLabel,
    this.toolbarMode = ToolbarMode.automatic,
  });

  static const defaultFontSize = 14.0;
  static const minimumFontSize = 12.0;
  static const maximumFontSize = 20.0;

  final ThemeMode themeMode;
  final double fontSize;
  final Color themeColor;
  final AppThemePreset themePreset;
  final NavigationStyle navigationStyle;
  final ToolbarMode toolbarMode;

  AppearanceSettings copyWith({
    ThemeMode? themeMode,
    double? fontSize,
    Color? themeColor,
    AppThemePreset? themePreset,
    NavigationStyle? navigationStyle,
    ToolbarMode? toolbarMode,
  }) => AppearanceSettings(
    themeMode: themeMode ?? this.themeMode,
    fontSize: fontSize ?? this.fontSize,
    themeColor: themeColor ?? this.themeColor,
    themePreset: themePreset ?? this.themePreset,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    toolbarMode: toolbarMode ?? this.toolbarMode,
  );
}

class AppearanceSettingsController extends Notifier<AppearanceSettings> {
  AppearanceSettingsController({
    this.initial = const AppearanceSettings(),
    this.save,
  });

  final AppearanceSettings initial;
  final Future<void> Function(AppearanceSettings)? save;

  @override
  AppearanceSettings build() => initial;

  void setThemeMode(ThemeMode mode) => _update(state.copyWith(themeMode: mode));

  void setFontSize(double size) => _update(
    state.copyWith(
      fontSize: size.clamp(
        AppearanceSettings.minimumFontSize,
        AppearanceSettings.maximumFontSize,
      ),
    ),
  );

  void setThemeColor(Color color) => _update(
    state.copyWith(themeColor: color, themePreset: AppThemePreset.standard),
  );

  void setThemePreset(AppThemePreset preset) =>
      _update(state.copyWith(themePreset: preset));

  void setNavigationStyle(NavigationStyle style) =>
      _update(state.copyWith(navigationStyle: style));

  void setToolbarMode(ToolbarMode mode) =>
      _update(state.copyWith(toolbarMode: mode));

  void _update(AppearanceSettings next) {
    state = next;
    unawaited(save?.call(next));
  }
}
