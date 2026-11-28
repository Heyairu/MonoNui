import "package:flutter/material.dart";
import "package:mono_nui/features/settings/presentation/appearance_controls.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";
import "package:mono_nui/shared/widgets/collapsible_card.dart";
import "package:mono_nui/shared/widgets/module_page.dart";

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return ModulePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModuleHeading(icon: Icons.settings, title: strings.settings),
          const SizedBox(height: 8),
          Text(strings.settingsDescription, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
          AppearanceControls(showDesktopNavigation: desktop),
          for (final (id, icon, title, description) in [
            (
              "editing",
              Icons.edit_note_outlined,
              strings.settingsEditing,
              strings.settingsEditingDescription,
            ),
            (
              "storage",
              Icons.save_outlined,
              strings.settingsStorage,
              strings.settingsStorageDescription,
            ),
            (
              "sync",
              Icons.sync_outlined,
              strings.settingsSync,
              strings.settingsSyncDescription,
            ),
            (
              "general",
              Icons.tune_outlined,
              strings.settingsGeneral,
              strings.settingsGeneralDescription,
            ),
          ])
            CollapsibleCard(
              key: PageStorageKey(id),
              icon: icon,
              title: title,
              subtitle: description,
              children: [Text(strings.featurePending)],
            ),
        ],
      ),
    );
  }
}
