import "dart:async";
import "dart:math" as math;

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/app/module_navigation_section.dart";
import "package:mono_nui/app/navigation_style.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";

// Adapts MonoAshi's slidebar to the MonoNui destinations.
class DesktopNavigation extends StatefulWidget {
  const DesktopNavigation({
    super.key,
    required this.style,
    required this.destination,
    required this.onDestinationSelected,
    required this.child,
  });

  final NavigationStyle style;
  final AppDestination destination;
  final ValueChanged<AppDestination> onDestinationSelected;
  final Widget child;

  @override
  State<DesktopNavigation> createState() => _DesktopNavigationState();
}

enum _DrawerState { closed, preview, pinned }

const _iconRailWidth = 57.0;
const _tileGutter = 4.0;
const _tileIconSize = 20.0;

class _DesktopNavigationState extends State<DesktopNavigation> {
  final _toggleFocus = FocusNode();
  Timer? _hoverTimer;
  bool _pointerInside = false;
  bool _suppressHover = false;
  _DrawerState _drawer = _DrawerState.closed;

  bool get _expanded => _drawer != _DrawerState.closed;
  bool get _hoverEnabled => widget.style == NavigationStyle.railHoverDrawer;
  bool get _hasToggle =>
      _hoverEnabled || widget.style == NavigationStyle.railButtonDrawer;

  @override
  void didUpdateWidget(covariant DesktopNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style) {
      _hoverTimer?.cancel();
      _drawer = _DrawerState.closed;
      _suppressHover = _pointerInside;
    }
  }

  @override
  void dispose() {
    _hoverTimer?.cancel();
    _toggleFocus.dispose();
    super.dispose();
  }

  void _onPointerEnter(PointerEnterEvent _) {
    _pointerInside = true;
    _hoverTimer?.cancel();
    if (!_hoverEnabled || _expanded || _suppressHover) return;
    _hoverTimer = Timer(const Duration(milliseconds: 250), () {
      setState(() => _drawer = _DrawerState.preview);
    });
  }

  void _onPointerExit(PointerExitEvent _) {
    _pointerInside = false;
    _suppressHover = false;
    _hoverTimer?.cancel();
    if (_drawer == _DrawerState.preview) {
      _hoverTimer = Timer(const Duration(milliseconds: 350), _close);
    }
  }

  void _close() {
    _hoverTimer?.cancel();
    setState(() {
      _drawer = _DrawerState.closed;
      _suppressHover = _pointerInside;
    });
  }

  void _toggle() {
    if (_drawer == _DrawerState.pinned) {
      _close();
    } else {
      _hoverTimer?.cancel();
      setState(() => _drawer = _DrawerState.pinned);
      _toggleFocus.requestFocus();
    }
  }

  void _select(AppDestination destination) {
    if (_drawer == _DrawerState.preview) _close();
    widget.onDestinationSelected(destination);
  }

  @override
  Widget build(BuildContext context) {
    const drawerWidth = 256.0;
    final labelRail = widget.style == NavigationStyle.railLabel;
    final railWidth = labelRail ? 81.0 : _iconRailWidth;
    final panelWidth = _expanded ? drawerWidth : railWidth;
    final inset = _drawer == _DrawerState.pinned ? drawerWidth : railWidth;
    final colors = Theme.of(context).colorScheme;
    final strings = AppLocalizations.of(context)!;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return CallbackShortcuts(
      bindings: {
        if (_expanded) const SingleActivator(LogicalKeyboardKey.escape): _close,
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  key: const ValueKey("navigation-content-inset"),
                  width: inset,
                  duration: duration,
                  curve: Curves.easeOutCubic,
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
          if (_drawer == _DrawerState.preview)
            Positioned.fill(
              child: Semantics(
                label: strings.collapseNavigation,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _close,
                ),
              ),
            ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            child: AnimatedContainer(
              key: const ValueKey("desktop-navigation-surface"),
              width: panelWidth,
              duration: duration,
              curve: Curves.easeOutCubic,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(),
              child: MouseRegion(
                onEnter: _onPointerEnter,
                onExit: _onPointerExit,
                child: OverflowBox(
                  alignment: AlignmentDirectional.topStart,
                  minWidth: panelWidth,
                  maxWidth: panelWidth,
                  child: FocusTraversalGroup(
                    child: Material(
                      color: _expanded
                          ? colors.surfaceContainerLow
                          : colors.surface,
                      elevation: _drawer == _DrawerState.preview ? 8 : 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: BorderDirectional(
                            end: BorderSide(color: colors.outlineVariant),
                          ),
                        ),
                        child: _buildPanel(strings, labelRail),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel(AppLocalizations strings, bool labelRail) {
    Widget destination(AppDestination item) => _NavigationTile(
      key: ValueKey(item),
      label: item.label(strings),
      icon: item.icon,
      selected: widget.destination == item,
      expanded: _expanded,
      labelRail: labelRail,
      onTap: () => _select(item),
    );

    final (toggleIcon, toggleLabel) = switch (_drawer) {
      _DrawerState.closed => (Icons.menu_open, strings.expandNavigation),
      _DrawerState.preview => (Icons.push_pin_outlined, strings.pinNavigation),
      _DrawerState.pinned => (Icons.chevron_left, strings.collapseNavigation),
    };
    final header = [
      destination(AppDestination.home),
      destination(AppDestination.characterSelection),
      const Divider(height: 1),
    ];
    final groups = [
      for (final group in ModuleGroup.values)
        ModuleNavigationSection(
          key: ValueKey(group),
          group: group,
          compact: !_expanded,
          desktopIconCenter: _iconRailWidth / 2,
          buildDestination: destination,
        ),
    ];
    final footer = [
      const Divider(height: 1),
      if (_hasToggle)
        _NavigationTile(
          key: const ValueKey("navigation-toggle"),
          label: toggleLabel,
          icon: toggleIcon,
          expanded: _expanded,
          labelRail: false,
          focusNode: _toggleFocus,
          onTap: _toggle,
        ),
      destination(AppDestination.settings),
      destination(AppDestination.help),
      destination(AppDestination.about),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(16);
        final minimumPinnedHeight =
            (labelRail ? 424 : 408) +
            (largeText - 16).clamp(0, double.infinity) * 8;
        if (constraints.maxHeight < minimumPinnedHeight) {
          return ListView(
            key: const PageStorageKey("desktop-short-navigation-list"),
            primary: false,
            padding: EdgeInsets.zero,
            children: [...header, ...groups, ...footer],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...header,
            Expanded(
              child: ListView(
                key: const PageStorageKey("desktop-module-list"),
                primary: false,
                padding: EdgeInsets.zero,
                children: groups,
              ),
            ),
            ...footer,
          ],
        );
      },
    );
  }
}

class _NavigationTile extends StatefulWidget {
  const _NavigationTile({
    super.key,
    required this.label,
    required this.icon,
    required this.expanded,
    required this.labelRail,
    required this.onTap,
    this.selected = false,
    this.focusNode,
  });

  final String label;
  final IconData icon;
  final bool expanded;
  final bool labelRail;
  final VoidCallback onTap;
  final bool selected;
  final FocusNode? focusNode;

  @override
  State<_NavigationTile> createState() => _NavigationTileState();
}

class _NavigationTileState extends State<_NavigationTile> {
  final _tooltip = GlobalKey<TooltipState>();
  bool _focused = false;

  bool get _iconOnly => !widget.expanded && !widget.labelRail;

  @override
  void didUpdateWidget(covariant _NavigationTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_focused && _iconOnly && (oldWidget.expanded || oldWidget.labelRail)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focused && _iconOnly) {
          _tooltip.currentState?.ensureTooltipVisible();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = widget.selected
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;
    final icon = Icon(
      widget.icon,
      size: widget.labelRail ? 24 : _tileIconSize,
      color: foreground,
    );
    final expandedLabelStyle = theme.textTheme.labelLarge;
    final labelHeight =
        MediaQuery.textScalerOf(
          context,
        ).scale(expandedLabelStyle?.fontSize ?? 14) *
        (expandedLabelStyle?.height ?? 1.4);
    final iconRowHeight = math.max(48.0, labelHeight.ceilToDouble() + 8);
    final label = ExcludeSemantics(
      child: Text(
        widget.label,
        maxLines: widget.expanded ? 1 : null,
        overflow: widget.expanded ? TextOverflow.ellipsis : null,
        textAlign: widget.expanded ? TextAlign.start : TextAlign.center,
        style:
            (widget.expanded ? expandedLabelStyle : theme.textTheme.labelSmall)
                ?.copyWith(
                  color: widget.expanded ? foreground : colors.onSurfaceVariant,
                ),
      ),
    );
    final content = widget.expanded
        ? Row(
            children: [
              icon,
              const SizedBox(width: 12),
              Expanded(child: label),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Ink(
                width: widget.labelRail ? 56 : 40,
                height: widget.labelRail ? 32 : 28,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  color: widget.selected ? colors.secondaryContainer : null,
                ),
                child: icon,
              ),
              if (widget.labelRail) ...[const SizedBox(height: 2), label],
            ],
          );

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: TooltipVisibility(
        visible: _iconOnly,
        child: Tooltip(
          key: _tooltip,
          message: widget.label,
          waitDuration: const Duration(milliseconds: 500),
          excludeFromSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _tileGutter),
            // Keep the tile's ink inside the scroll viewport's paint clip.
            child: Material(
              color: widget.expanded && widget.selected
                  ? colors.secondaryContainer
                  : Colors.transparent,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              animationDuration: Duration.zero,
              child: InkWell(
                focusNode: widget.focusNode,
                borderRadius: radius,
                onTap: widget.onTap,
                onFocusChange: (focused) {
                  _focused = focused;
                  if (focused && _iconOnly) {
                    _tooltip.currentState?.ensureTooltipVisible();
                  } else if (!focused) {
                    Tooltip.dismissAllToolTips();
                  }
                },
                child: ConstrainedBox(
                  constraints: widget.labelRail
                      ? const BoxConstraints(minHeight: 64)
                      : BoxConstraints.tightFor(height: iconRowHeight),
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      widget.expanded
                          ? _iconRailWidth / 2 - _tileGutter - _tileIconSize / 2
                          : 2,
                      widget.labelRail ? 6 : 4,
                      widget.expanded ? 12 : 2,
                      widget.labelRail ? 6 : 4,
                    ),
                    child: Center(child: content),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
