import "package:flutter/material.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";
import "package:mono_nui/shared/widgets/module_page.dart";

class AppearanceModulePage extends StatelessWidget {
  const AppearanceModulePage({
    super.key,
    required this.title,
    required this.groupLabel,
    required this.icon,
  });

  final String title;
  final String groupLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ModulePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(groupLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          ModuleHeading(icon: icon, title: title),
          const SizedBox(height: 24),
          Text(strings.featurePending, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
