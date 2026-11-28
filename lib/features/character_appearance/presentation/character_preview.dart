import "dart:math" as math;

import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/features/character_appearance/application/character_editor.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";
import "package:mono_nui/shared/widgets/floating_toolbar_surface.dart";

final _previewZoomProvider = NotifierProvider<_PreviewZoom, int>(
  _PreviewZoom.new,
);

class _PreviewZoom extends Notifier<int> {
  static const minimum = 50;
  static const maximum = 200;
  static const initial = 100;
  static const _step = 25;

  @override
  int build() => initial;

  void zoomIn() => state = (state + _step).clamp(minimum, maximum);

  void zoomOut() => state = (state - _step).clamp(minimum, maximum);

  void reset() => state = initial;
}

class CharacterPreview extends ConsumerWidget {
  const CharacterPreview({
    super.key,
    required this.destination,
    this.embedded = false,
    required this.panelButtons,
  });

  final AppDestination destination;
  final bool embedded;
  final Widget panelButtons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final character = ref.watch(
      characterEditorProvider.select((state) => state.selected),
    );
    final zoom = ref.watch(_previewZoomProvider);
    final isModule = destination.group != null;
    final edge = embedded ? 8.0 : 16.0;

    return ColoredBox(
      color: embedded ? colors.surfaceContainerHighest : colors.surface,
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wrapButtons = embedded && constraints.maxWidth < 252;
            return Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: 28,
                    bottom: wrapButtons ? 104 : 56,
                  ),
                  child: ClipRect(
                    child: Center(
                      child: character == null
                          ? Padding(
                              padding: EdgeInsets.symmetric(horizontal: edge),
                              child: Text(
                                strings.characterPreviewEmpty,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            )
                          : AnimatedScale(
                              scale: zoom / 100,
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 140),
                              curve: Curves.easeOut,
                              child: Icon(
                                isModule
                                    ? destination.icon
                                    : Icons.account_circle_outlined,
                                size: embedded ? 36 : 64,
                                color: colors.onSurfaceVariant,
                                semanticLabel: isModule
                                    ? destination.label(strings)
                                    : character.label(strings),
                              ),
                            ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: edge,
                  end: edge,
                  top: edge,
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          isModule
                              ? strings.moduleIconPreview
                              : strings.characterPreview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                      if (character != null || zoom != _PreviewZoom.initial)
                        Text(
                          strings.previewZoomPercent(zoom),
                          style: theme.textTheme.labelMedium,
                        ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  start: edge,
                  end: edge,
                  bottom: edge,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      panelButtons,
                      _PreviewZoomButtons(embedded: embedded),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class CompactCharacterPreview extends StatelessWidget {
  const CompactCharacterPreview({
    super.key,
    required this.destination,
    required this.panelButtons,
    required this.availableHeight,
  });

  final AppDestination destination;
  final Widget panelButtons;
  final double availableHeight;

  @override
  Widget build(BuildContext context) {
    final height = (availableHeight * .45).clamp(104.0, 168.0);
    return Padding(
      padding: EdgeInsets.fromLTRB(8, 0, 8, math.min(8, availableHeight)),
      child: SizedBox(
        height: math.min(height, math.max(0, availableHeight - 8)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CharacterPreview(
            destination: destination,
            embedded: true,
            panelButtons: panelButtons,
          ),
        ),
      ),
    );
  }
}

class _PreviewZoomButtons extends ConsumerWidget {
  const _PreviewZoomButtons({required this.embedded});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final zoom = ref.watch(_previewZoomProvider);
    final editor = ref.read(_previewZoomProvider.notifier);
    final hasCharacter = ref.watch(
      characterEditorProvider.select((state) => state.selectedId != null),
    );
    return FloatingToolbarSurface(
      buttonSize: embedded ? 44 : 48,
      children: [
        IconButton(
          tooltip: strings.previewZoomIn,
          onPressed: hasCharacter && zoom < _PreviewZoom.maximum
              ? editor.zoomIn
              : null,
          icon: const Icon(Icons.zoom_in),
        ),
        IconButton(
          tooltip: strings.previewZoomReset,
          onPressed: zoom != _PreviewZoom.initial ? editor.reset : null,
          icon: const Icon(Icons.center_focus_strong),
        ),
        IconButton(
          tooltip: strings.previewZoomOut,
          onPressed: hasCharacter && zoom > _PreviewZoom.minimum
              ? editor.zoomOut
              : null,
          icon: const Icon(Icons.zoom_out),
        ),
      ],
    );
  }
}
