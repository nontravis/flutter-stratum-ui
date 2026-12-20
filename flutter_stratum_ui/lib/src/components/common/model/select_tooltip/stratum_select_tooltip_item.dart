import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_select_tooltip_item.freezed.dart';

/// One action of a select tooltip.
///
/// A null [label] takes the built-in label of [action]. A custom item names
/// itself, so its [label] must not be empty. [shortcut] is declared and run by
/// a scope above the tooltip; the list shows its resolved keys and binds none.
@valueModel
abstract class StratumSelectTooltipItem with _$StratumSelectTooltipItem {
  @Assert(
    'action != StratumSelectTooltipAction.custom || '
        '(label != null && label.length > 0)',
    'A custom item needs a non-empty label',
  )
  const factory({
    required StratumSelectTooltipAction action,
    String? label,
    required VoidCallback onPressed,
    StratumKeyboardShortcut? shortcut,
  }) = _StratumSelectTooltipItem;
}
