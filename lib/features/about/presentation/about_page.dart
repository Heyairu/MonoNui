import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:mono_nui/features/about/data/app_information.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";
import "package:mono_nui/shared/widgets/module_page.dart";

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final _information = AppInformation.load(rootBundle);

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<AppInformation>(future: _information, builder: _buildPage);

  Widget _buildPage(
    BuildContext context,
    AsyncSnapshot<AppInformation> snapshot,
  ) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final info = snapshot.data;
    return ModulePage(
      center: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(32),
            child: Icon(Icons.edit_note, color: colors.primary, size: 80),
          ),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              "${strings.appName} ${(info != null) ? strings.aboutRelease(info.majorVersion, info.stage) : ""}",
              style: theme.textTheme.titleLarge,
            ),
          ),
          if (info != null) ...[
            const SizedBox(height: 8),
            Text(
              strings.aboutCodename(info.codename),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              strings.aboutVersion(info.version),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge,
            ),
          ] else if (snapshot.hasError) ...[
            const SizedBox(height: 8),
            Text(
              strings.aboutVersionUnavailable,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 32),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Text(
              strings.aboutDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium,
            ),
          ),
          const SizedBox(height: 32),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              margin: EdgeInsets.zero,
              color: colors.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      strings.aboutFeatures,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    for (final (icon, label) in [
                      (Icons.co_present_rounded, strings.characterBackstoryIntro),
                      (Icons.face_4_rounded, strings.characterAppearanceIntro),
                      (Icons.psychology_alt_outlined, strings.characterPersonalityIntro),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(icon, size: 20, color: colors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                label,
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            strings.aboutCopyright,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          if (info != null) ...[
            Text(
              strings.aboutBuild(info.build),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: strings.appName,
              applicationVersion: info?.version,
            ),
            child: Text(strings.licenses, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
