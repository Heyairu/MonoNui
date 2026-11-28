import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/features/character_appearance/application/character_editor.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";
import "package:mono_nui/shared/widgets/module_page.dart";

class CharacterSelectionPage extends ConsumerWidget {
  const CharacterSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final roster = ref.watch(characterEditorProvider);
    final editor = ref.read(characterEditorProvider.notifier);

    return ModulePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModuleHeading(
            icon: AppDestination.characterSelection.icon,
            title: strings.characterSelection,
          ),
          const SizedBox(height: 20),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: editor.addCharacter,
              icon: const Icon(Icons.add),
              label: Text(strings.characterAdd),
            ),
          ),
          const SizedBox(height: 12),
          if (roster.characters.isEmpty)
            Text(strings.characterEmpty)
          else
            for (final character in roster.characters)
              Card(
                key: ValueKey(character.id),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(character.label(strings)),
                  selected: character.id == roster.selectedId,
                  selectedColor: colors.onSecondaryContainer,
                  selectedTileColor: colors.secondaryContainer,
                  onTap: () => editor.selectCharacter(character.id),
                ),
              ),
        ],
      ),
    );
  }
}
