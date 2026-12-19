import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_keys.dart';

/// The index a tab bar reports as selected after the tab at [closed] goes, or
/// null when the selection needs no report.
///
/// [enabled] holds one flag per tab before the close, in order; [selected]
/// indexes that list, and the result indexes the list without the closed tab.
/// Closing the selected tab picks the nearest enabled tab after it, else the
/// nearest enabled one before it, else none; closing a tab before the selected
/// one shifts the selected tab down a slot; closing one after it moves
/// nothing.
int? selectedIndexAfterClose({
  required int closed,
  required int selected,
  required List<bool> enabled,
}) {
  if (closed != selected) return closed < selected ? selected - 1 : null;
  final remaining = [...enabled]..removeAt(closed);
  return nextTabIndex(remaining, closed - 1, TabKey.next) ??
      nextTabIndex(remaining, closed, TabKey.previous);
}
