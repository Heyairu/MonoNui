import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:mono_nui/app/app_shell.dart";
import "package:mono_nui/app/theme/app_theme.dart";
import "package:mono_nui/app/theme/theme_palette.dart";
import "package:mono_nui/features/settings/application/appearance_settings.dart";
import "package:mono_nui/features/settings/data/appearance_preferences.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";
import "package:shared_preferences/shared_preferences.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = AppearancePreferences(SharedPreferencesAsync());
  final initial = await preferences.load();
  runApp(
    ProviderScope(
      overrides: [
        appearanceSettingsProvider.overrideWith(
          () => AppearanceSettingsController(
            initial: initial,
            save: preferences.save,
          ),
        ),
      ],
      child: const MonoNuiApp(),
    ),
  );
}

class MonoNuiApp extends ConsumerWidget {
  const MonoNuiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(
      appearanceSettingsProvider.select(
        (settings) => (
          mode: settings.themeMode,
          fontSize: settings.fontSize,
          color: settings.themeColor,
          preset: settings.themePreset,
        ),
      ),
    );
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [
        Locale.fromSubtags(languageCode: "zh", scriptCode: "Hant"),
      ],
      theme: buildAppTheme(
        Brightness.light,
        appearance.fontSize,
        appearance.color,
        appearance.preset,
      ),
      darkTheme: buildAppTheme(
        Brightness.dark,
        appearance.fontSize,
        appearance.color,
        appearance.preset,
      ),
      themeMode: appearance.mode,
      debugShowCheckedModeBanner: false,
      home: const AppShell(),
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          child!,
          if (appearance.preset.isPride)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 6,
              child: PrideEdgeGlow(preset: appearance.preset),
            ),
        ],
      ),
    );
  }
}
