import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/sample_text.dart';
import 'popup_menu_knobs.dart';

const _copied = SampleText(
  th: 'คัดลอก "แผนงบประมาณ" แล้ว',
  en: 'Copied "Budget plan"',
);
const _pasted = SampleText(
  th: 'วาง "แผนงบประมาณ" แล้ว',
  en: 'Pasted "Budget plan"',
);
const _deleted = SampleText(th: 'ลบตัวกรองแล้ว', en: 'Filters deleted');

/// The edit commands of a document, with a line under the menu that says what
/// the last one did, whether its keys or a press of its row ran it.
class MenuEditorScene extends StatefulWidget {
  const MenuEditorScene({super.key, required this.menuBuilder});

  /// Draws the menu of the commands.
  final Widget Function(BuildContext context, List<StratumMenuItem> items)
  menuBuilder;

  @override
  State<MenuEditorScene> createState() => _MenuEditorSceneState();
}

class _MenuEditorSceneState extends State<MenuEditorScene> {
  /// Null until a command ran.
  SampleText? _result;

  void _show(SampleText result) => setState(() => _result = result);

  @override
  Widget build(BuildContext context) {
    void copy() => _show(_copied);
    void paste() => _show(_pasted);
    return StratumShortcutScope(
      shortcuts: [
        popupMenuCopyShortcut.copyWith(onInvoked: copy),
        popupMenuPasteShortcut.copyWith(onInvoked: paste),
      ],
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        children: [
          Builder(
            builder: (context) => widget.menuBuilder(context, [
              StratumMenuItem.action(
                label: PopupMenuTexts.copy.of(context),
                shortcut: popupMenuCopyShortcut,
                onPressed: copy,
              ),
              StratumMenuItem.action(
                label: PopupMenuTexts.paste.of(context),
                shortcut: popupMenuPasteShortcut,
                onPressed: paste,
              ),
              const StratumMenuItem.divider(),
              StratumMenuItem.action(
                label: PopupMenuTexts.delete.of(context),
                lead: const StratumIconContent.icon(PhosphorIconsRegular.trash),
                isDestructive: true,
                onPressed: () => _show(_deleted),
              ),
            ]),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              _result?.of(context) ?? '',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
