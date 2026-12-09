import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The Figma Space helper: an empty box of [gap] logical px that a tap never
/// reaches.
class ButtonSpace extends StatelessWidget {
  const new({super.key, required this.gap});

  /// The side of the box in logical px.
  final double gap;

  @override
  Widget build(BuildContext context) => Space.box(gap);
}

/// [button] with the Figma Space helper beside it: an 8 px [ButtonSpace] on
/// the start side when [start], on the end side when [end], mirrored under
/// right-to-left text.
///
/// The `ghost` style draws none, and the space is a sibling of [button], so a
/// tap on it never reaches the button's tap surface.
Widget spacedButton({
  required Widget button,
  required StratumButtonStyle style,
  required StratumTheme theme,
  required bool start,
  required bool end,
}) {
  if (style == StratumButtonStyle.ghost || !(start || end)) return button;
  final space = ButtonSpace(gap: theme.space.xs2);
  return RowLayout(
    mainAxisSize: MainAxisSize.min,
    children: [if (start) space, button, if (end) space],
  );
}
