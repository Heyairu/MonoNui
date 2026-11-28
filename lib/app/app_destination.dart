import "package:flutter/material.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";

enum AppDestination {
  home(Icons.home),
  characterSelection(Icons.people_outline),
  settings(Icons.settings),
  help(Icons.help_outline),
  about(Icons.info),
  faceShape(Icons.face_outlined, ModuleGroup.body),
  eyes(Icons.visibility_outlined, ModuleGroup.body),
  mouthShape(Icons.sentiment_satisfied_alt, ModuleGroup.body),
  hairstyle(Icons.content_cut, ModuleGroup.hair),
  frontHair(Icons.vertical_align_top, ModuleGroup.hair),
  backHair(Icons.vertical_align_bottom, ModuleGroup.hair),
  sideHair(Icons.waves, ModuleGroup.hair),
  ahoge(Icons.fiber_manual_record_outlined, ModuleGroup.hair),
  outfit(Icons.checkroom, ModuleGroup.clothing),
  top(Icons.dry_cleaning, ModuleGroup.clothing),
  bottoms(Icons.style_outlined, ModuleGroup.clothing),
  socks(Icons.texture, ModuleGroup.clothing),
  shoes(Icons.directions_walk, ModuleGroup.clothing),
  headwear(Icons.auto_awesome_outlined, ModuleGroup.accessories),
  glasses(Icons.remove_red_eye_outlined, ModuleGroup.accessories),
  necklace(Icons.diamond_outlined, ModuleGroup.accessories),
  bracelet(Icons.radio_button_unchecked, ModuleGroup.accessories),
  otherAccessories(Icons.more_horiz, ModuleGroup.accessories);

  const AppDestination(this.icon, [this.group]);

  static const primary = [home, settings, help, about];

  final IconData icon;
  final ModuleGroup? group;

  bool get hasCharacterEditor => this == characterSelection || group != null;

  String label(AppLocalizations strings) => switch (this) {
    home => strings.home,
    characterSelection => strings.characterSelection,
    settings => strings.settings,
    help => strings.help,
    about => strings.about,
    faceShape => strings.moduleFaceShape,
    eyes => strings.moduleEyes,
    mouthShape => strings.moduleMouthShape,
    hairstyle => strings.moduleHairstyle,
    frontHair => strings.moduleFrontHair,
    backHair => strings.moduleBackHair,
    sideHair => strings.moduleSideHair,
    ahoge => strings.moduleAhoge,
    outfit => strings.moduleOutfit,
    top => strings.moduleTop,
    bottoms => strings.moduleBottoms,
    socks => strings.moduleSocks,
    shoes => strings.moduleShoes,
    headwear => strings.moduleHeadwear,
    glasses => strings.moduleGlasses,
    necklace => strings.moduleNecklace,
    bracelet => strings.moduleBracelet,
    otherAccessories => strings.moduleOtherAccessories,
  };
}

enum ModuleGroup {
  body(Icons.accessibility_new),
  hair(Icons.face_retouching_natural),
  clothing(Icons.dry_cleaning_outlined),
  accessories(Icons.interests_outlined);

  const ModuleGroup(this.icon);

  final IconData icon;

  Iterable<AppDestination> get destinations =>
      AppDestination.values.where((destination) => destination.group == this);

  String label(AppLocalizations strings) => switch (this) {
    body => strings.moduleGroupBody,
    hair => strings.moduleGroupHair,
    clothing => strings.moduleGroupClothing,
    accessories => strings.moduleGroupAccessories,
  };
}
