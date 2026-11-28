import "dart:math" as math;

import "package:flutter/material.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";

class ModuleNavigationSection extends StatelessWidget {
  const ModuleNavigationSection({
    super.key,
    required this.group,
    required this.buildDestination,
    this.compact = false,
    this.desktopIconCenter,
  });

  final ModuleGroup group;
  final Widget Function(AppDestination) buildDestination;
  final bool compact;
  final double? desktopIconCenter;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final label = group.label(strings);
    final color = theme.colorScheme.primary;
    const iconSize = 16.0;
    final desktopCenter = desktopIconCenter;
    final titleStyle = theme.textTheme.labelMedium;
    final titleHeight =
        MediaQuery.textScalerOf(context).scale(titleStyle?.fontSize ?? 12) *
        (titleStyle?.height ?? 1.4);
    final icon = Icon(group.icon, size: iconSize, color: color);
    const rule = Expanded(child: Divider(height: 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          label: label,
          excludeSemantics: true,
          child: SizedBox(
            height: desktopCenter == null
                ? null
                : math.max(iconSize, titleHeight.ceilToDouble()) + 8,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: !compact && desktopCenter != null
                    ? desktopCenter - iconSize / 2
                    : 8,
                end: 8,
                top: desktopCenter == null ? 8 : 0,
                bottom: desktopCenter == null ? 8 : 0,
              ),
              child: Row(
                spacing: compact ? 4 : 8,
                children: [
                  if (compact) ...[
                    rule,
                    Tooltip(message: label, child: icon),
                  ] else ...[
                    icon,
                    Flexible(
                      child: Text(
                        label,
                        maxLines: desktopCenter == null ? null : 1,
                        overflow: desktopCenter == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: titleStyle?.copyWith(color: color),
                      ),
                    ),
                  ],
                  rule,
                ],
              ),
            ),
          ),
        ),
        for (final destination in group.destinations)
          buildDestination(destination),
      ],
    );
  }
}
