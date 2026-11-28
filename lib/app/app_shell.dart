import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/app/desktop_layout.dart";
import "package:mono_nui/app/file_ribbon.dart";
import "package:mono_nui/app/module_navigation_section.dart";
import "package:mono_nui/app/toolbar_mode.dart";
import "package:mono_nui/features/about/presentation/about_page.dart";
import "package:mono_nui/features/character_appearance/presentation/appearance_module_page.dart";
import "package:mono_nui/features/character_appearance/presentation/character_editor_sidebar.dart";
import "package:mono_nui/features/character_appearance/presentation/character_selection_page.dart";
import "package:mono_nui/features/help/presentation/help_page.dart";
import "package:mono_nui/features/home/presentation/home_page.dart";
import "package:mono_nui/features/settings/application/appearance_settings.dart";
import "package:mono_nui/features/settings/presentation/settings_page.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  AppDestination _destination = AppDestination.home;
  CharacterEditorPanel? _editorPanel = CharacterEditorPanel.settings;
  double _sidebarWidthRatio = 0.25;
  bool _ribbonCollapsed = false;

  void _select(AppDestination destination) {
    setState(() => _destination = destination);
  }

  void _resizeSidebar(double deltaRatio, double minRatio, double maxRatio) {
    final ratio = _sidebarWidthRatio.clamp(minRatio, maxRatio);
    final resizedRatio = (ratio + deltaRatio).clamp(minRatio, maxRatio);
    if (resizedRatio != ratio) {
      setState(() => _sidebarWidthRatio = resizedRatio);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final layout = ref.watch(
      appearanceSettingsProvider.select(
        (settings) => (
          navigation: settings.navigationStyle,
          toolbar: settings.toolbarMode,
        ),
      ),
    );
    final handheldPlatform = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        final page = switch (_destination) {
          AppDestination.home => HomePage(
            key: const PageStorageKey(AppDestination.home),
            desktop: !compact,
          ),
          AppDestination.characterSelection => const CharacterSelectionPage(
            key: PageStorageKey(AppDestination.characterSelection),
          ),
          AppDestination.settings => SettingsPage(
            key: const PageStorageKey(AppDestination.settings),
            desktop: !compact,
          ),
          AppDestination.help => const HelpPage(
            key: PageStorageKey(AppDestination.help),
          ),
          AppDestination.about => const AboutPage(
            key: PageStorageKey(AppDestination.about),
          ),
          final module => AppearanceModulePage(
            key: PageStorageKey(module),
            title: module.label(strings),
            groupLabel: module.group!.label(strings),
            icon: module.icon,
          ),
        };

        return Scaffold(
          drawer: compact ? _buildModuleDrawer(strings) : null,
          bottomNavigationBar: compact ? _buildBottomNavigation(strings) : null,
          body: SafeArea(
            bottom: !compact,
            child: LayoutBuilder(
              builder: (context, available) {
                final autoCompact =
                    handheldPlatform ||
                    available.maxWidth < 720 ||
                    available.maxHeight < 400;
                final mode = layout.toolbar == ToolbarMode.automatic
                    ? (autoCompact ? ToolbarMode.moderate : ToolbarMode.full)
                    : layout.toolbar;
                final forceCollapsed =
                    available.maxHeight <
                    (mode == ToolbarMode.full ? 270 : 180);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (available.maxHeight >= 52)
                      FileRibbon(
                        collapsed: _ribbonCollapsed || forceCollapsed,
                        mode: mode,
                        onCollapsedChanged: forceCollapsed
                            ? null
                            : (collapsed) =>
                                  setState(() => _ribbonCollapsed = collapsed),
                      ),
                    Expanded(
                      child: compact
                          ? (_destination.hasCharacterEditor
                                ? CharacterEditorPageWithOptions(
                                    destination: _destination,
                                    child: page,
                                  )
                                : page)
                          : DesktopLayout(
                              destination: _destination,
                              navigationStyle: layout.navigation,
                              onDestinationSelected: _select,
                              editorPanel: _editorPanel,
                              onEditorPanelChanged: (panel) =>
                                  setState(() => _editorPanel = panel),
                              sidebarWidthRatio: _sidebarWidthRatio,
                              onSidebarResize: _resizeSidebar,
                              child: page,
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigation(AppLocalizations strings) {
    const primary = AppDestination.primary;
    final index = primary.indexOf(_destination);
    return Builder(
      builder: (context) => NavigationBar(
        selectedIndex: index == -1 ? primary.length : index,
        onDestinationSelected: (index) {
          if (index == primary.length) {
            Scaffold.of(context).openDrawer();
          } else {
            _select(primary[index]);
          }
        },
        destinations: [
          for (final destination in primary)
            NavigationDestination(
              icon: Icon(destination.icon),
              label: destination.label(strings),
            ),
          NavigationDestination(
            icon: const Icon(Icons.dashboard_customize_outlined),
            label: strings.moduleNavigation,
          ),
        ],
      ),
    );
  }

  Widget _buildModuleDrawer(AppLocalizations strings) => Drawer(
    semanticLabel: strings.moduleNavigation,
    child: SafeArea(
      child: Builder(
        builder: (context) => ListView(
          key: const PageStorageKey("module-drawer-list"),
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(
                header: true,
                child: Text(
                  strings.moduleNavigation,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            _buildDrawerDestination(
              context,
              AppDestination.characterSelection,
              strings,
            ),
            const Divider(height: 16),
            for (final group in ModuleGroup.values)
              ModuleNavigationSection(
                key: ValueKey(group),
                group: group,
                buildDestination: (item) =>
                    _buildDrawerDestination(context, item, strings),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _buildDrawerDestination(
    BuildContext context,
    AppDestination item,
    AppLocalizations strings,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListTile(
        key: ValueKey(item),
        minTileHeight: 48,
        leading: Icon(item.icon, size: 20),
        title: Text(item.label(strings)),
        selected: _destination == item,
        selectedColor: colors.onSecondaryContainer,
        selectedTileColor: colors.secondaryContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        onTap: () {
          _select(item);
          Scaffold.of(context).closeDrawer();
        },
      ),
    );
  }
}
