import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:material_ribbon/material_ribbon.dart";
import "package:mono_nui/app/toolbar_mode.dart";
import "package:mono_nui/l10n/generated/app_localizations.dart";

enum FileRibbonAction {
  save(Icons.save_outlined),
  create(Icons.note_add_outlined),
  open(Icons.folder_open_outlined),
  saveAs(Icons.save_as_outlined),
  importData(Icons.input),
  exportData(Icons.output);

  const FileRibbonAction(this.icon);

  final IconData icon;

  String label(AppLocalizations strings) => switch (this) {
    save => strings.fileSave,
    create => strings.fileNew,
    open => strings.fileOpen,
    saveAs => strings.fileSaveAs,
    importData => strings.fileImport,
    exportData => strings.fileExport,
  };
}

class FileRibbon extends StatelessWidget {
  const FileRibbon({
    super.key,
    required this.collapsed,
    required this.onCollapsedChanged,
    required this.mode,
    this.actions = const {},
  }) : assert(mode != ToolbarMode.automatic);

  final bool collapsed;
  final ValueChanged<bool>? onCollapsedChanged;
  final ToolbarMode mode;
  final Map<FileRibbonAction, AsyncCallback> actions;

  @override
  Widget build(BuildContext context) {
    const groupRows = 3;
    final strings = AppLocalizations.of(context)!;
    final full = mode == ToolbarMode.full;

    RibbonCommand command(FileRibbonAction action) {
      final invoke = actions[action];
      return RibbonCommand(
        id: action.name,
        label: action.label(strings),
        icon: action.icon,
        size:
            (full && action == FileRibbonAction.save) ||
                mode == ToolbarMode.moderate
            ? RibbonCommandSize.large
            : RibbonCommandSize.medium,
        isEnabled: (_) => invoke != null,
        disabledReason: (_) => strings.fileActionUnavailable,
        onInvoked: (_) async {
          await invoke?.call();
        },
      );
    }

    return MaterialRibbon(
      key: const ValueKey("file-ribbon"),
      collapsed: collapsed,
      onCollapsedChanged: onCollapsedChanged,
      compact: !full,
      context: const RibbonContext(),
      localizations: RibbonLocalizations(
        expandRibbon: strings.ribbonExpand,
        collapseRibbon: strings.ribbonCollapse,
        ribbonTabs: strings.ribbonTabs,
        tabSemanticsPattern: strings.ribbonTabSemantics("{label}"),
        commandsSemanticsPattern: strings.ribbonCommandsSemantics("{label}"),
        groupSemanticsPattern: strings.ribbonGroupSemantics("{label}"),
        tabNavigationSuffix: strings.ribbonTabNavigation,
      ),
      tabs: [
        RibbonTab(
          id: "file",
          label: strings.fileRibbon,
          keyTip: "F",
          groups: [
            RibbonGroup(
              id: "project",
              label: strings.fileProjectGroup,
              rows: groupRows,
              commands: [
                if (full) command(FileRibbonAction.save),
                command(FileRibbonAction.create),
                command(FileRibbonAction.open),
                if (!full) command(FileRibbonAction.save),
                command(FileRibbonAction.saveAs),
              ],
            ),
            RibbonGroup(
              id: "transfer",
              label: strings.fileTransferGroup,
              rows: groupRows,
              commands: [
                command(FileRibbonAction.importData),
                command(FileRibbonAction.exportData),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
