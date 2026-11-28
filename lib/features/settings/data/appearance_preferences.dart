import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:mono_nui/app/navigation_style.dart';
import 'package:mono_nui/app/theme/theme_palette.dart';
import 'package:mono_nui/app/toolbar_mode.dart';
import 'package:mono_nui/features/settings/application/appearance_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppearancePreferences {
  AppearancePreferences(this._preferences);

  static const _key = 'appearance';
  final SharedPreferencesAsync _preferences;
  Future<void> _pendingWrite = Future<void>.value();

  Future<AppearanceSettings> load() async {
    const defaults = AppearanceSettings();
    try {
      final stored = await _preferences.getString(_key);
      if (stored == null) return defaults;
      final Object? values = jsonDecode(stored);
      if (values is! Map<String, Object?>) return defaults;
      final color = values['themeColor'];
      final fontSize = values['fontSize'];
      return AppearanceSettings(
        themeMode:
            _enumValue(ThemeMode.values, values['themeMode']) ??
            defaults.themeMode,
        fontSize: fontSize is num && fontSize.isFinite
            ? fontSize.toDouble().clamp(
                AppearanceSettings.minimumFontSize,
                AppearanceSettings.maximumFontSize,
              )
            : defaults.fontSize,
        themeColor: color is int && color >= 0 && color <= 0xFFFFFFFF
            ? Color(color)
            : defaults.themeColor,
        themePreset:
            _enumValue(AppThemePreset.values, values['themePreset']) ??
            defaults.themePreset,
        navigationStyle:
            _enumValue(NavigationStyle.values, values['navigationStyle']) ??
            defaults.navigationStyle,
        toolbarMode:
            _enumValue(ToolbarMode.values, values['toolbarMode']) ??
            defaults.toolbarMode,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Could not load appearance settings',
        name: 'MonoNui.Settings',
        error: error,
        stackTrace: stackTrace,
      );
      return defaults;
    }
  }

  Future<void> save(AppearanceSettings settings) {
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await _preferences.setString(
          _key,
          jsonEncode({
            'themeMode': settings.themeMode.name,
            'fontSize': settings.fontSize,
            'themeColor': settings.themeColor.toARGB32(),
            'themePreset': settings.themePreset.name,
            'navigationStyle': settings.navigationStyle.name,
            'toolbarMode': settings.toolbarMode.name,
          }),
        );
      } catch (error, stackTrace) {
        developer.log(
          'Could not save appearance settings',
          name: 'MonoNui.Settings',
          error: error,
          stackTrace: stackTrace,
        );
      }
    });
    return _pendingWrite;
  }

  static T? _enumValue<T extends Enum>(List<T> options, Object? value) =>
      options.where((option) => option.name == value).firstOrNull;
}
