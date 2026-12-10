import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';

/// The opacity of a blocked row's label, as Figma draws it.
///
/// Internal: no barrel exports this file.
const double selectionBlockedLabelOpacity = 0.5;

/// The opacity of a blocked row's helper text, as Figma draws it.
///
/// Internal: no barrel exports this file.
const double selectionBlockedHelperOpacity = 0.7;

/// The opacity of a blocked card's or tile's icon, as Figma draws it.
///
/// Internal: no barrel exports this file.
const double selectionBlockedIconOpacity = 0.5;

/// The opacity Figma draws a disabled selection control at, none of them bound
/// to a token: a selected one at 0.2, an unselected outline one at 0.7, and an
/// unselected shaded one at 0.5.
///
/// Internal: no barrel exports this file.
double selectionDisabledOpacity({
  required bool selected,
  required StratumFieldStyle style,
}) {
  if (selected) return 0.2;
  return style == StratumFieldStyle.outline ? 0.7 : 0.5;
}
