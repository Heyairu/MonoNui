import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mono_nui/app/navigation_style.dart';
import 'package:mono_nui/app/toolbar_mode.dart';
import 'package:mono_nui/features/settings/application/appearance_settings.dart';
import 'package:mono_nui/features/settings/presentation/settings_mode_picker.dart';
import 'package:mono_nui/features/settings/presentation/theme_color_picker.dart';
import 'package:mono_nui/l10n/generated/app_localizations.dart';
import 'package:mono_nui/shared/widgets/collapsible_card.dart';

class AppearanceControls extends ConsumerWidget {
  const AppearanceControls({super.key, required this.showDesktopNavigation});

  final bool showDesktopNavigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final settings = ref.watch(appearanceSettingsProvider);
    final controller = ref.read(appearanceSettingsProvider.notifier);
    final theme = Theme.of(context);
    final accent = settings.themePreset.accent(settings.themeColor);
    final dark = theme.brightness == Brightness.dark;

    String modeLabel(ThemeMode mode) => switch (mode) {
      ThemeMode.system => strings.themeSystem,
      ThemeMode.light => strings.themeLight,
      ThemeMode.dark => strings.themeDark,
    };

    String fontSizeLabel(double size) => strings.fontSizeValue(size.round());
    String toolbarLabel(ToolbarMode mode) => switch (mode) {
      ToolbarMode.automatic => strings.toolbarAutomatic,
      ToolbarMode.full => 'Full',
      ToolbarMode.moderate => 'Moderate',
      ToolbarMode.concise => 'Concise',
    };
    String toolbarDescription(ToolbarMode mode) => switch (mode) {
      ToolbarMode.automatic => strings.toolbarAutomaticDescription,
      ToolbarMode.full => strings.toolbarFullDescription,
      ToolbarMode.moderate => strings.toolbarModerateDescription,
      ToolbarMode.concise => strings.toolbarConciseDescription,
    };

    return CollapsibleCard(
      key: const PageStorageKey('appearance-card'),
      title: strings.appearanceAndInterface,
      subtitle: strings.appearanceDescription,
      icon: Icons.palette_outlined,
      initiallyExpanded: true,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.themeMode, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SettingsModePicker<ThemeMode>(
              options: const [
                ThemeMode.light,
                ThemeMode.dark,
                ThemeMode.system,
              ],
              selected: settings.themeMode,
              label: modeLabel,
              description: (mode) => mode == ThemeMode.system
                  ? strings.themeFollowSystemDescription
                  : strings.themeUseAppearance(modeLabel(mode)),
              preview: (mode) =>
                  SettingsModePreview(accent: accent, themeMode: mode),
              onSelected: controller.setThemeMode,
            ),
          ],
        ),
        if (showDesktopNavigation)
          _NavigationStylePicker(
            style: settings.navigationStyle,
            accent: accent,
            onChanged: controller.setNavigationStyle,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.toolbarMode, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SettingsModePicker<ToolbarMode>(
              options: const [
                ToolbarMode.full,
                ToolbarMode.moderate,
                ToolbarMode.concise,
                ToolbarMode.automatic,
              ],
              selected: settings.toolbarMode,
              label: toolbarLabel,
              description: toolbarDescription,
              preview: (mode) =>
                  SettingsModePreview(accent: accent, toolbarMode: mode),
              onSelected: controller.setToolbarMode,
              compact: true,
            ),
            const SizedBox(height: 8),
            Text(
              toolbarDescription(settings.toolbarMode),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        Padding(
          key: const ValueKey('font-size-setting'),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(Icons.text_fields, color: theme.colorScheme.primary),
                  Text(strings.fontSize, style: theme.textTheme.labelLarge),
                  Text(
                    fontSizeLabel(settings.fontSize),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Semantics(
                label: strings.fontSize,
                child: Slider(
                  value: settings.fontSize,
                  min: AppearanceSettings.minimumFontSize,
                  max: AppearanceSettings.maximumFontSize,
                  divisions: 8,
                  label: fontSizeLabel(settings.fontSize),
                  semanticFormatterCallback: fontSizeLabel,
                  onChanged: controller.setFontSize,
                ),
              ),
            ],
          ),
        ),
        ThemeColorPicker(
          color: settings.themeColor,
          preset: settings.themePreset,
          onColorChanged: controller.setThemeColor,
          onPresetChanged: controller.setThemePreset,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    dark ? Icons.dark_mode : Icons.light_mode,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  Text(
                    strings.themeCurrentMode(
                      dark ? strings.themeDark : strings.themeLight,
                    ),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavigationStylePicker extends StatelessWidget {
  const _NavigationStylePicker({
    required this.style,
    required this.accent,
    required this.onChanged,
  });

  final NavigationStyle style;
  final Color accent;
  final ValueChanged<NavigationStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    String label(NavigationStyle option) => switch (option) {
      NavigationStyle.railTooltip => strings.navigationRailTooltip,
      NavigationStyle.railLabel => strings.navigationRailLabel,
      NavigationStyle.railButtonDrawer => strings.navigationRailButtonDrawer,
      NavigationStyle.railHoverDrawer => strings.navigationRailHoverDrawer,
    };

    String description(NavigationStyle option) => switch (option) {
      NavigationStyle.railTooltip => strings.navigationRailTooltipDescription,
      NavigationStyle.railLabel => strings.navigationRailLabelDescription,
      NavigationStyle.railButtonDrawer =>
        strings.navigationRailButtonDrawerDescription,
      NavigationStyle.railHoverDrawer =>
        strings.navigationRailHoverDrawerDescription,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.navigationStyle, style: textTheme.titleMedium),
        const SizedBox(height: 12),
        SettingsModePicker<NavigationStyle>(
          options: NavigationStyle.values,
          selected: style,
          label: label,
          description: description,
          preview: (option) =>
              SettingsModePreview(accent: accent, navigationStyle: option),
          onSelected: onChanged,
          compact: true,
        ),
        const SizedBox(height: 8),
        Text(description(style), style: textTheme.bodySmall),
      ],
    );
  }
}
