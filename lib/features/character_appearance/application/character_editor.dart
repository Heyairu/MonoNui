import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";

class EditorCharacter {
  const EditorCharacter({required this.id, this.name = "", this.notes = ""});

  final int id;
  final String name;
  final String notes;

  String label(AppLocalizations strings) =>
      name.trim().isEmpty ? strings.characterUntitled(id) : name.trim();

  EditorCharacter copyWith({String? name, String? notes}) => EditorCharacter(
    id: id,
    name: name ?? this.name,
    notes: notes ?? this.notes,
  );
}

class CharacterEditorState {
  const CharacterEditorState({this.characters = const [], this.selectedId});

  final List<EditorCharacter> characters;
  final int? selectedId;

  EditorCharacter? get selected =>
      characters.where((character) => character.id == selectedId).firstOrNull;
}

final characterEditorProvider =
    NotifierProvider<CharacterEditor, CharacterEditorState>(
      CharacterEditor.new,
    );

class CharacterEditor extends Notifier<CharacterEditorState> {
  @override
  CharacterEditorState build() => const CharacterEditorState();

  void addCharacter() {
    final character = EditorCharacter(id: state.characters.length + 1);
    state = CharacterEditorState(
      characters: List.unmodifiable([...state.characters, character]),
      selectedId: character.id,
    );
  }

  void selectCharacter(int id) {
    if (state.selectedId != id) {
      state = CharacterEditorState(
        characters: state.characters,
        selectedId: id,
      );
    }
  }

  void setName(String name) =>
      _updateSelected((character) => character.copyWith(name: name));

  void setNotes(String notes) =>
      _updateSelected((character) => character.copyWith(notes: notes));

  void _updateSelected(EditorCharacter Function(EditorCharacter) update) {
    final selected = state.selected;
    if (selected == null) return;
    state = CharacterEditorState(
      characters: List.unmodifiable([
        for (final character in state.characters)
          character.id == selected.id ? update(character) : character,
      ]),
      selectedId: selected.id,
    );
  }
}
