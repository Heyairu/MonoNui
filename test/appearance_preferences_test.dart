import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mono_nui/app/navigation_style.dart';
import 'package:mono_nui/app/theme/theme_palette.dart';
import 'package:mono_nui/app/toolbar_mode.dart';
import 'package:mono_nui/features/settings/application/appearance_settings.dart';
import 'package:mono_nui/features/settings/data/appearance_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'rapid preference changes are saved in order and restored together',
    () async {
      final firstWrite = Completer<void>();
      final storage = _PreferencesFake(firstWrite: firstWrite);
      final preferences = AppearancePreferences(storage);
      const first = AppearanceSettings(themeMode: ThemeMode.light);
      const last = AppearanceSettings(
        themeMode: ThemeMode.dark,
        fontSize: 18,
        themeColor: Colors.pink,
        themePreset: AppThemePreset.bisexual,
        navigationStyle: NavigationStyle.railHoverDrawer,
        toolbarMode: ToolbarMode.concise,
      );

      final earlierWrite = preferences.save(first);
      final laterWrite = preferences.save(last);
      await Future<void>.delayed(Duration.zero);
      expect(storage.writeCount, 1);
      firstWrite.complete();
      await Future.wait([earlierWrite, laterWrite]);

      final restored = await AppearancePreferences(storage).load();
      expect(restored.themeMode, last.themeMode);
      expect(restored.fontSize, last.fontSize);
      expect(restored.themeColor.toARGB32(), last.themeColor.toARGB32());
      expect(restored.themePreset, last.themePreset);
      expect(restored.navigationStyle, last.navigationStyle);
      expect(restored.toolbarMode, last.toolbarMode);
    },
  );

  test('unrecognized presets and layouts fall back to defaults', () async {
    final storage = _PreferencesFake(
      initialValue:
          '{"themeMode":"dark","themePreset":"future",'
          '"navigationStyle":"unknown","toolbarMode":"unknown","fontSize":24}',
    );
    final restored = await AppearancePreferences(storage).load();

    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.fontSize, AppearanceSettings.maximumFontSize);
    expect(restored.themePreset, AppThemePreset.standard);
    expect(restored.navigationStyle, NavigationStyle.railLabel);
    expect(restored.toolbarMode, ToolbarMode.automatic);
  });
}

class _PreferencesFake extends Fake implements SharedPreferencesAsync {
  _PreferencesFake({String? initialValue, this.firstWrite})
    : _values = {'appearance': ?initialValue};

  final Map<String, String> _values;
  final Completer<void>? firstWrite;
  final _writes = <String>[];

  int get writeCount => _writes.length;

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _writes.add(value);
    if (writeCount == 1) await firstWrite?.future;
    _values[key] = value;
  }
}
