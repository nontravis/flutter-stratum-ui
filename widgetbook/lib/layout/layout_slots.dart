import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// [count] slot placeholders named `child 1` to `child $count`, the children
/// a layout page's stories arrange; a [height] gives each a fixed height, for a
/// page that must overflow to scroll.
List<Widget> slotChildren(int count, {double? height}) => [
  for (var i = 1; i <= count; i++)
    StratumSlot(name: 'child $i', height: height),
];
