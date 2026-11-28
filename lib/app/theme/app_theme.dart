import 'package:flutter/material.dart';
import 'package:mono_nui/app/theme/theme_palette.dart';
import 'package:mono_nui/features/settings/application/appearance_settings.dart';

ThemeData buildAppTheme(
  Brightness brightness,
  double fontSize,
  Color color,
  AppThemePreset preset,
) {
  final colors = AppThemePalette.scheme(color, brightness, preset);
  final highContrast = preset == AppThemePreset.highContrast;
  const controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  final theme = ThemeData(
    colorScheme: colors,
    cardTheme: const CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      indicatorShape: controlShape,
    ),
    dividerTheme: DividerThemeData(
      color: highContrast ? colors.outline : colors.outlineVariant,
      thickness: highContrast ? 1.5 : 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: controlShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: controlShape).copyWith(
        side: highContrast
            ? WidgetStateProperty.resolveWith(
                (states) => BorderSide(
                  color: states.contains(WidgetState.disabled)
                      ? colors.onSurface.withValues(alpha: .38)
                      : colors.outline,
                  width: states.contains(WidgetState.focused) ? 3 : 2,
                ),
              )
            : null,
      ),
    ),
  );
  final typography = theme.typography;
  final scale = fontSize / AppearanceSettings.defaultFontSize;
  return theme.copyWith(
    typography: typography.copyWith(
      englishLike: typography.englishLike.apply(fontSizeFactor: scale),
      dense: typography.dense.apply(fontSizeFactor: scale),
      tall: typography.tall.apply(fontSizeFactor: scale),
    ),
  );
}
