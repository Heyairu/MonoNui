import 'package:flutter/material.dart';
import 'package:mono_nui/app/theme/theme_palette.dart';
import 'package:mono_nui/l10n/generated/app_localizations.dart';

class ThemeColorPicker extends StatelessWidget {
  const ThemeColorPicker({
    super.key,
    required this.color,
    required this.preset,
    required this.onColorChanged,
    required this.onPresetChanged,
  });

  final Color color;
  final AppThemePreset preset;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<AppThemePreset> onPresetChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accents = {
      Colors.lightBlue: strings.themeAuto,
      Colors.grey: strings.themeGray,
      Colors.red: strings.themeRed,
      Colors.orange: strings.themeOrange,
      Colors.amber: strings.themeYellow,
      Colors.green: strings.themeGreen,
      Colors.cyan: strings.themeCyan,
      Colors.blue: strings.themeBlue,
      Colors.purple: strings.themePurple,
      Colors.pink: strings.themePink,
    };
    final presets = {
      AppThemePreset.highContrast: strings.themeHighContrast,
      AppThemePreset.rainbow: strings.themeRainbow,
      AppThemePreset.lesbian: strings.themeLesbian,
      AppThemePreset.bisexual: strings.themeBisexual,
      AppThemePreset.transgender: strings.themeTransgender,
    };
    final standard = preset == AppThemePreset.standard;
    final colorValue = color.toARGB32();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.themeColor, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          key: const ValueKey('theme-swatches'),
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in accents.entries)
              _ThemeSwatch(
                key: ValueKey('settings-color-${entry.key.toARGB32()}'),
                label: entry.value,
                selected: standard && colorValue == entry.key.toARGB32(),
                onTap: () => onColorChanged(entry.key),
                check: Icon(
                  Icons.check,
                  size: 20,
                  color: entry.key.computeLuminance() > .5
                      ? Colors.black
                      : Colors.white,
                ),
                child: ColoredBox(
                  color: entry.key,
                  child: entry.key == Colors.lightBlue
                      ? const Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 16,
                        )
                      : null,
                ),
              ),
            for (final option in AppThemePreset.values.skip(1))
              _ThemeSwatch(
                key: ValueKey('settings-color-preset-${option.name}'),
                label: presets[option]!,
                selected: preset == option,
                onTap: () => onPresetChanged(option),
                check: Align(
                  alignment: option.isPride
                      ? Alignment.center
                      : AlignmentDirectional.bottomEnd,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, color: Colors.white, size: 18),
                  ),
                ),
                child: option.isPride
                    ? PrideFlag(preset: option)
                    : const ColoredBox(
                        color: Colors.black,
                        child: Icon(
                          Icons.contrast,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
              ),
          ],
        ),
        if (preset.isPride) ...[
          const SizedBox(height: 12),
          Text(
            strings.themePrideCaption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.themePrideSupport,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    required this.check,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Widget check;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: SizedBox.square(
              dimension: 36,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipOval(child: child),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? colors.onSurface
                            : colors.outlineVariant,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                  ),
                  if (selected) check,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
