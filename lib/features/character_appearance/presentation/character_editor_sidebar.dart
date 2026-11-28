import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/features/character_appearance/application/character_editor.dart";
import "package:mono_nui/features/character_appearance/presentation/character_preview.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";
import "package:mono_nui/shared/widgets/floating_toolbar_surface.dart";

enum CharacterEditorPanel { settings, adjustments }

class CharacterEditorSidebar extends StatelessWidget {
  const CharacterEditorSidebar({
    super.key,
    required this.destination,
    required this.panel,
    required this.onClose,
  });

  final AppDestination destination;
  final CharacterEditorPanel panel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final settings = panel == CharacterEditorPanel.settings;
    final title = settings
        ? strings.characterSettings
        : destination.group == null
        ? strings.adjustmentOptions
        : strings.moduleAdjustmentOptions(destination.label(strings));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              IconButton(
                tooltip: strings.closeCharacterEditorSidebar,
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            key: PageStorageKey(panel),
            primary: false,
            padding: const EdgeInsets.all(16),
            children: [
              if (settings)
                _CharacterSettings(
                  showAddButton:
                      destination != AppDestination.characterSelection,
                )
              else
                Text(strings.adjustmentOptionsEmpty),
            ],
          ),
        ),
      ],
    );
  }
}

class _CharacterSettings extends ConsumerWidget {
  const _CharacterSettings({required this.showAddButton});

  final bool showAddButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final character = ref.watch(
      characterEditorProvider.select((state) => state.selected),
    );
    final editor = ref.read(characterEditorProvider.notifier);

    return Column(
      key: ValueKey(character?.id),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (character == null) ...[
          Text(strings.characterEmpty),
          if (showAddButton)
            TextButton(
              onPressed: editor.addCharacter,
              child: Text(strings.characterAdd),
            ),
        ] else ...[
          TextFormField(
            initialValue: character.name,
            decoration: InputDecoration(
              labelText: strings.characterName,
              hintText: strings.characterUntitled(character.id),
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.next,
            onChanged: editor.setName,
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: character.notes,
            decoration: InputDecoration(
              labelText: strings.characterNotes,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
            minLines: 3,
            maxLines: 5,
            onChanged: editor.setNotes,
          ),
        ],
      ],
    );
  }
}

class CharacterEditorPageWithOptions extends StatelessWidget {
  const CharacterEditorPageWithOptions({
    super.key,
    required this.destination,
    required this.child,
  });

  final AppDestination destination;
  final Widget child;

  void _openPanel(BuildContext context, CharacterEditorPanel panel) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: .85,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: CharacterEditorSidebar(
              destination: destination,
              panel: panel,
              onClose: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final panelButtons = CharacterEditorPanelButtons(
      onSettings: () => _openPanel(context, CharacterEditorPanel.settings),
      onAdjustments: () =>
          _openPanel(context, CharacterEditorPanel.adjustments),
    );
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: child),
          if (destination.group == null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 12, bottom: 8),
                child: panelButtons,
              ),
            )
          else
            CompactCharacterPreview(
              destination: destination,
              panelButtons: panelButtons,
              availableHeight: constraints.maxHeight,
            ),
        ],
      ),
    );
  }
}

class CharacterEditorPanelButtons extends StatelessWidget {
  const CharacterEditorPanelButtons({
    super.key,
    required this.onSettings,
    required this.onAdjustments,
    this.activePanel,
  });

  final VoidCallback onSettings;
  final VoidCallback onAdjustments;
  final CharacterEditorPanel? activePanel;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return FloatingToolbarSurface(
      children: [
        IconButton(
          tooltip: strings.characterSettings,
          isSelected: activePanel == CharacterEditorPanel.settings,
          icon: const Icon(Icons.manage_accounts_outlined),
          selectedIcon: const Icon(Icons.manage_accounts),
          onPressed: onSettings,
        ),
        IconButton(
          tooltip: strings.adjustmentOptions,
          isSelected: activePanel == CharacterEditorPanel.adjustments,
          icon: const Icon(Icons.tune_outlined),
          selectedIcon: const Icon(Icons.tune),
          onPressed: onAdjustments,
        ),
      ],
    );
  }
}
