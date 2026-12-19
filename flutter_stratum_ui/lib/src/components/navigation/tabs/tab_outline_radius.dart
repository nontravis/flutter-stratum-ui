import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';

/// The corners of the outline tab at [index] of [count] in a bar along
/// [direction], each rounded by [corner] or square.
///
/// Along a horizontal bar the first tab rounds its start corners and the last
/// its end corners, so right-to-left text mirrors them; along a vertical bar
/// the first rounds its two top corners and the last its two bottom corners. A
/// lone tab rounds all four, and every other corner is square.
BorderRadiusDirectional outlineTabRadius({
  required StratumTabsDirection direction,
  required int index,
  required int count,
  required Radius corner,
}) {
  if (count <= 1) return BorderRadiusDirectional.all(corner);
  final first = index == 0 ? corner : Radius.zero;
  final last = index == count - 1 ? corner : Radius.zero;
  return switch (direction) {
    StratumTabsDirection.horizontal => BorderRadiusDirectional.only(
      topStart: first,
      bottomStart: first,
      topEnd: last,
      bottomEnd: last,
    ),
    StratumTabsDirection.vertical => BorderRadiusDirectional.only(
      topStart: first,
      topEnd: first,
      bottomStart: last,
      bottomEnd: last,
    ),
  };
}
