import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip_builders.dart';

/// The `contextMenuBuilder` of a Stratum editor: [custom] when set, else the
/// select tooltip with the field's [actionsBuilder].
///
/// Internal: no barrel exports this file.
EditableTextContextMenuBuilder selectTooltipMenuOf({
  EditableTextContextMenuBuilder? custom,
  SelectTooltipActionsBuilder? actionsBuilder,
}) =>
    custom ??
    (context, state) => selectTooltipForEditableText(
      context,
      state,
      actionsBuilder: actionsBuilder,
    );

/// Records the input that last pressed or keyed an editor and opens the
/// toolbar of the `EditableText` behind [editableTextKey] on the menu key.
///
/// The editor wraps its whole field in it, so every part that selects text
/// reports its presses.
///
/// Internal: no barrel exports this file.
class SelectTooltipEditorScope extends StatelessWidget {
  const new({super.key, required this.editableTextKey, required this.child});

  /// The key the editor gives its `EditableText`.
  final GlobalKey<EditableTextState> editableTextKey;

  final Widget child;

  @override
  Widget build(BuildContext context) => SelectTooltipInputScope(
    onMenuKey: () => editableTextKey.currentState?.showToolbar(),
    child: child,
  );
}
