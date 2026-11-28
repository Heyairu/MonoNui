import "dart:math" as math;

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/app/desktop_navigation.dart";
import "package:mono_nui/app/navigation_style.dart";
import "package:mono_nui/features/character_appearance/presentation/character_editor_sidebar.dart";
import "package:mono_nui/features/character_appearance/presentation/character_preview.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";

class DesktopLayout extends StatelessWidget {
  const DesktopLayout({
    super.key,
    required this.destination,
    required this.navigationStyle,
    required this.onDestinationSelected,
    required this.editorPanel,
    required this.onEditorPanelChanged,
    required this.sidebarWidthRatio,
    required this.onSidebarResize,
    required this.child,
  });

  final AppDestination destination;
  final NavigationStyle navigationStyle;
  final ValueChanged<AppDestination> onDestinationSelected;
  final CharacterEditorPanel? editorPanel;
  final ValueChanged<CharacterEditorPanel?> onEditorPanelChanged;
  final double sidebarWidthRatio;
  final void Function(double deltaRatio, double minRatio, double maxRatio)
  onSidebarResize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DesktopNavigation(
      style: navigationStyle,
      destination: destination,
      onDestinationSelected: onDestinationSelected,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dividerWidth = 8.0;
          const baseSidebarWidth = 400.0;
          const compactSidebarWidth = 240.0;
          const minimumWorkspaceWidth = 360.0;
          final contentWidth = constraints.maxWidth;
          final panel = editorPanel;
          final rightSidebarWidth = (contentWidth * 0.24).clamp(172.0, 320.0);
          final pageAndWorkspaceWidth = panel == null
              ? contentWidth
              : contentWidth - rightSidebarWidth - dividerWidth;
          final maxWidth = math.min(
            math.max(baseSidebarWidth, contentWidth * 0.4),
            pageAndWorkspaceWidth - dividerWidth - minimumWorkspaceWidth,
          );
          final minWidth = math.min(
            math.max(baseSidebarWidth, contentWidth * 0.2),
            maxWidth,
          );
          final split = maxWidth >= compactSidebarWidth;
          final width = split
              ? (contentWidth * sidebarWidthRatio).clamp(minWidth, maxWidth)
              : pageAndWorkspaceWidth;
          final panelButtons = CharacterEditorPanelButtons(
            activePanel: panel,
            onSettings: () =>
                onEditorPanelChanged(CharacterEditorPanel.settings),
            onAdjustments: () =>
                onEditorPanelChanged(CharacterEditorPanel.adjustments),
          );

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                key: const ValueKey("desktop-sidebar"),
                width: width,
                child: ColoredBox(
                  color: colors.surfaceContainerLowest,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: child),
                      if (!split)
                        CompactCharacterPreview(
                          destination: destination,
                          panelButtons: panelButtons,
                          availableHeight: constraints.maxHeight,
                        ),
                    ],
                  ),
                ),
              ),
              if (split) ...[
                _SidebarDivider(
                  width: dividerWidth,
                  onResize: (delta) => onSidebarResize(
                    delta / contentWidth,
                    minWidth / contentWidth,
                    maxWidth / contentWidth,
                  ),
                ),
                Expanded(
                  child: CharacterPreview(
                    key: const ValueKey("desktop-character-preview"),
                    destination: destination,
                    panelButtons: panelButtons,
                  ),
                ),
              ],
              if (panel != null) ...[
                VerticalDivider(
                  width: dividerWidth,
                  thickness: 1,
                  color: colors.outlineVariant,
                ),
                SizedBox(
                  key: const ValueKey("desktop-right-sidebar"),
                  width: rightSidebarWidth,
                  child: ColoredBox(
                    color: colors.surfaceContainerLow,
                    child: CharacterEditorSidebar(
                      destination: destination,
                      panel: panel,
                      onClose: () => onEditorPanelChanged(null),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SidebarDivider extends StatelessWidget {
  const _SidebarDivider({required this.width, required this.onResize});

  final double width;
  final ValueChanged<double> onResize;

  @override
  Widget build(BuildContext context) {
    const step = 24.0;
    final label = AppLocalizations.of(context)!.resizeSidebar;
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      label: label,
      onIncrease: () => onResize(step),
      onDecrease: () => onResize(-step),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              onResize(-step),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              onResize(step),
        },
        child: Focus(
          child: Builder(
            builder: (context) {
              final focused = Focus.of(context).hasFocus;
              return MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) =>
                      onResize(details.delta.dx),
                  child: VerticalDivider(
                    width: width,
                    thickness: focused ? 2 : 1,
                    color: focused ? colors.primary : colors.outlineVariant,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
