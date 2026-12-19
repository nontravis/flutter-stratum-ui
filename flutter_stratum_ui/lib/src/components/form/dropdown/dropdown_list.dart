import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_lead.dart';

/// The rows of a dropdown list: [loadingRowCount] loading rows while
/// [loading], else one disabled row reading [emptyLabel]
/// when [options] is empty, else one radio row per option in order, the first
/// row of [picked]'s value marked. A pick of a radio row calls [onPick] with
/// its value.
///
/// Internal: no barrel exports this file.
List<StratumMenuItem> dropdownMenuItems<T extends Object>({
  required List<StratumDropdownOption<T>> options,
  required T? picked,
  required ValueChanged<T> onPick,
  required String emptyLabel,
  required bool loading,
}) {
  final stateRows = _stateRows(
    options: options,
    emptyLabel: emptyLabel,
    loading: loading,
  );
  if (stateRows != null) return stateRows;
  final pickedIndex = picked == null
      ? -1
      : options.indexWhere((option) => option.value == picked);
  return [
    for (final (index, option) in options.indexed)
      StratumMenuItem.radio(
        label: option.label,
        description: option.description,
        lead: _leadOf(option),
        value: index == pickedIndex,
        disabled: option.disabled,
        onChanged: (_) => onPick(option.value),
      ),
  ];
}

/// The option of [options] whose value is [picked], or null when [picked] is
/// null or no option holds it.
StratumDropdownOption<T>? dropdownPickedOption<T extends Object>({
  required List<StratumDropdownOption<T>> options,
  required T? picked,
}) {
  if (picked == null) return null;
  for (final option in options) {
    if (option.value == picked) return option;
  }
  return null;
}

/// The rows of a multi-pick dropdown list: the loading rows and the empty
/// row of [dropdownMenuItems], else one checkbox row per option in order,
/// ticked when its value is in [picked] and no row before it holds the value.
/// Ticking or unticking a row calls [onToggle] with its value and whether it
/// is now ticked, and keeps the list open.
///
/// Internal: no barrel exports this file.
List<StratumMenuItem> dropdownCheckboxItems<T extends Object>({
  required List<StratumDropdownOption<T>> options,
  required Set<T> picked,
  required void Function(T value, bool isTicked) onToggle,
  required String emptyLabel,
  required bool loading,
}) {
  final stateRows = _stateRows(
    options: options,
    emptyLabel: emptyLabel,
    loading: loading,
  );
  if (stateRows != null) return stateRows;
  final seen = <T>{};
  return [
    for (final option in options)
      StratumMenuItem.checkbox(
        label: option.label,
        description: option.description,
        lead: _leadOf(option),
        value: seen.add(option.value) && picked.contains(option.value),
        disabled: option.disabled,
        onChanged: (isTicked) => onToggle(option.value, isTicked),
      ),
  ];
}

/// The rows that stand in for the options while the list [loading] or has
/// none; null when the options show.
List<StratumMenuItem>? _stateRows<T extends Object>({
  required List<StratumDropdownOption<T>> options,
  required String emptyLabel,
  required bool loading,
}) {
  if (loading) {
    return List.filled(
      loadingRowCount,
      const StratumMenuItem.action(label: '', loading: true),
    );
  }
  if (options.isEmpty) {
    return [StratumMenuItem.action(label: emptyLabel, disabled: true)];
  }
  return null;
}

StratumMenuItemLead? _leadOf(StratumDropdownOption<Object> option) =>
    option.icon == null ? null : StratumMenuItemLead.icon(option.icon!);

/// How many loading rows a loading list shows.
const int loadingRowCount = 3;

/// The index of the row a list opens on: the row of [picked] when it takes
/// focus, else the first row that does; null when none does, and while the
/// list [loading], since its loading rows take no focus.
///
/// Internal: no barrel exports this file.
int? dropdownInitialFocusIndex<T extends Object>({
  required List<StratumDropdownOption<T>> options,
  required T? picked,
  required bool loading,
}) {
  if (loading) return null;
  final pickedIndex = picked == null
      ? -1
      : options.indexWhere((option) => option.value == picked);
  if (pickedIndex >= 0 && !options[pickedIndex].disabled) return pickedIndex;
  final first = options.indexWhere((option) => !option.disabled);
  return first < 0 ? null : first;
}

/// The index of the row a multi-pick list opens on: the first ticked row in
/// list order that takes focus, else the first row that does; null when none
/// does, and while the list [loading].
///
/// Internal: no barrel exports this file.
int? dropdownInitialFocusIndexOfSet<T extends Object>({
  required List<StratumDropdownOption<T>> options,
  required Set<T> picked,
  required bool loading,
}) {
  if (loading) return null;
  final firstPicked = options.indexWhere(
    (option) => !option.disabled && picked.contains(option.value),
  );
  if (firstPicked >= 0) return firstPicked;
  final first = options.indexWhere((option) => !option.disabled);
  return first < 0 ? null : first;
}
