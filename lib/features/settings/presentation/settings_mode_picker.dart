import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mono_nui/app/navigation_style.dart';
import 'package:mono_nui/app/toolbar_mode.dart';

// Adapts MonoAshi's appearance and navigation previews to the current shell.
class SettingsModePicker<T extends Enum> extends StatelessWidget {
  const SettingsModePicker({
    super.key,
    required this.options,
    required this.selected,
    required this.label,
    required this.description,
    required this.preview,
    required this.onSelected,
    this.compact = false,
  });

  final List<T> options;
  final T selected;
  final String Function(T) label;
  final String Function(T) description;
  final Widget Function(T) preview;
  final ValueChanged<T> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      final spacing = compact ? 6.0 : 10.0;
      final labelSize = theme.textTheme.labelMedium?.fontSize ?? 12;
      final scaledText = MediaQuery.textScalerOf(context).scale(labelSize);
      final minimumWidth = math.max(
        compact ? 68.0 : 100.0,
        scaledText * 4 + 16,
      );
      final columns =
          ((constraints.maxWidth + spacing) / (minimumWidth + spacing))
              .floor()
              .clamp(1, options.length);
      final width = math.min(
        (constraints.maxWidth - spacing * (columns - 1)) / columns,
        math.max(compact ? 110.0 : 160.0, minimumWidth),
      );

      return Wrap(
        spacing: spacing,
        runSpacing: 12,
        children: [
          for (final option in options)
            SizedBox(
              width: width,
              child: Semantics(
                label: label(option),
                selected: option == selected,
                inMutuallyExclusiveGroup: true,
                button: true,
                child: Tooltip(
                  message: description(option),
                  child: Material(
                    color: option == selected
                        ? colors.primaryContainer.withValues(alpha: .4)
                        : colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: ValueKey('settings-mode-${option.name}'),
                      onTap: () => onSelected(option),
                      borderRadius: BorderRadius.circular(12),
                      child: ExcludeSemantics(
                        child: Padding(
                          padding: EdgeInsets.all(compact ? 3 : 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: option == selected
                                        ? colors.primary
                                        : colors.outlineVariant,
                                    width: 2,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 1.55,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(5),
                                        child: preview(option),
                                      ),
                                    ),
                                    if (option == selected)
                                      PositionedDirectional(
                                        top: 4,
                                        end: 4,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: colors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(2),
                                            child: Icon(
                                              Icons.check,
                                              size: 12,
                                              color: colors.onPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                label(option),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: option == selected
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                  fontWeight: option == selected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class SettingsModePreview extends StatelessWidget {
  const SettingsModePreview({
    super.key,
    required this.accent,
    this.themeMode,
    this.navigationStyle,
    this.toolbarMode,
  });

  final Color accent;
  final ThemeMode? themeMode;
  final NavigationStyle? navigationStyle;
  final ToolbarMode? toolbarMode;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ModePreviewPainter(
      accent,
      themeMode,
      navigationStyle ?? NavigationStyle.railLabel,
      Theme.of(context).brightness == Brightness.dark,
      toolbarMode ?? ToolbarMode.full,
    ),
  );
}

class _ModePreviewPainter extends CustomPainter {
  const _ModePreviewPainter(
    this.accent,
    this.mode,
    this.navigation,
    this.dark,
    this.toolbar,
  );

  final Color accent;
  final ThemeMode? mode;
  final NavigationStyle navigation;
  final bool dark;
  final ToolbarMode toolbar;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 156, size.height / 100);
    if (mode == ThemeMode.system || toolbar == ToolbarMode.automatic) {
      for (final right in [false, true]) {
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(right ? 78 : 0, 0, 78, 100));
        _paintScene(
          canvas,
          mode == ThemeMode.system ? right : dark,
          toolbar == ToolbarMode.automatic
              ? (right ? ToolbarMode.moderate : ToolbarMode.full)
              : toolbar,
        );
        canvas.restore();
      }
      canvas.drawLine(
        const Offset(78, 0),
        const Offset(78, 100),
        Paint()..color = Colors.white,
      );
    } else {
      _paintScene(
        canvas,
        mode == null ? dark : mode == ThemeMode.dark,
        toolbar,
      );
    }
    canvas.restore();
  }

  void _paintScene(Canvas canvas, bool dark, ToolbarMode toolbar) {
    final surface = dark ? const Color(0xff202838) : const Color(0xfff8faff);
    final raised = dark ? const Color(0xff303c50) : const Color(0xffe3eaf5);
    final line = dark ? const Color(0xffc0cede) : const Color(0xff72859e);
    void box(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double radius = 2,
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
        Paint()..color = color,
      );
    }

    const bounds = Rect.fromLTWH(0, 0, 156, 100);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, const Color(0xff182e69), .4)!,
            accent,
            const Color(0xff6dd9c8),
          ],
        ).createShader(bounds),
    );
    final sweep = Path()
      ..moveTo(0, 86)
      ..cubicTo(36, 28, 65, 90, 156, 14)
      ..lineTo(156, 48)
      ..cubicTo(70, 110, 60, 38, 0, 100)
      ..close();
    canvas.drawPath(
      sweep,
      Paint()..color = Colors.white.withValues(alpha: .15),
    );
    box(9, 9, 138, 84, Colors.black.withValues(alpha: .15), 6);
    box(8, 7, 138, 84, surface, 5);
    box(8, 7, 138, 12, raised, 5);
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(15 + i * 6, 13),
        1.5,
        Paint()
          ..color = const [
            Color(0xfff27c77),
            Color(0xfff0c66a),
            Color(0xff6cbd9d),
          ][i],
      );
    }
    box(42, 12, 30, 3, line);
    box(14, 23, 19, 3, accent);
    final ribbonBottom = toolbar == ToolbarMode.full ? 49.0 : 39.0;
    box(9, 29, 136, ribbonBottom - 29, raised, 0);
    if (toolbar == ToolbarMode.full) {
      box(14, 33, 10, 12, accent);
      for (var i = 0; i < 4; i++) {
        box(30 + i * 27, 33, 5, 5, line);
        box(38 + i * 27, 34, 13, 2, line);
        box(30 + i * 27, 41, 21, 2, line);
      }
    } else {
      final labels = toolbar == ToolbarMode.moderate;
      for (var i = 0; i < (labels ? 4 : 8); i++) {
        final x = 14.0 + i * (labels ? 32 : 15);
        box(x, 32, 5, 4, i == 0 ? accent : line);
        if (labels) box(x + 8, 33, 16, 1, line);
      }
    }
    final drawer =
        navigation == NavigationStyle.railButtonDrawer ||
        navigation == NavigationStyle.railHoverDrawer;
    final railWidth = drawer ? 45.0 : 16.0;
    box(9, ribbonBottom + 1, railWidth, 89 - ribbonBottom, raised, 0);
    for (var i = 0; i < 3; i++) {
      final y = ribbonBottom + 6 + i * 11;
      box(12, y, 10, 6, i == 0 ? accent : line, 3);
      if (drawer) box(26, y + 2, 21, 2, line);
      if (navigation == NavigationStyle.railLabel) box(13, y + 8, 8, 1, line);
    }
    if (navigation == NavigationStyle.railTooltip) {
      box(25, ribbonBottom + 5, 26, 9, line);
      box(29, ribbonBottom + 9, 17, 1, surface);
    } else if (navigation == NavigationStyle.railButtonDrawer) {
      canvas.drawCircle(const Offset(49, 81), 3, Paint()..color = accent);
    } else if (navigation == NavigationStyle.railHoverDrawer) {
      final pointer = Path()
        ..moveTo(49, 76)
        ..lineTo(55, 84)
        ..lineTo(50, 83)
        ..close();
      canvas.drawPath(pointer, Paint()..color = accent);
    }
    final contentX = 16 + railWidth;
    for (var i = 0; i < 4; i++) {
      box(
        contentX,
        ribbonBottom + 7 + i * 6,
        (137 - contentX) * (i == 3 ? .65 : 1),
        2,
        i == 0 ? accent : line,
      );
    }
    box(9, 85, 136, 5, raised, 0);
    box(121, 87, 16, 1, accent);
  }

  @override
  bool shouldRepaint(covariant _ModePreviewPainter oldDelegate) =>
      accent != oldDelegate.accent ||
      mode != oldDelegate.mode ||
      navigation != oldDelegate.navigation ||
      dark != oldDelegate.dark ||
      toolbar != oldDelegate.toolbar;
}
