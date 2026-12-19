import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws the action row of a rich tooltip: a shaded primary and a ghost
/// secondary button in one start-aligned row that wraps.
///
/// The buttons keep the dark theme's look whatever theme the bubble reads,
/// since the bubble's fill is dark in every theme. A null or empty label
/// draws no button, and an action without a handler draws its button disabled.
///
/// A press closes the bubble when a trigger holds it, then runs its handler,
/// so a handler that pops the route is not refused by the open tooltip.
class TooltipAction extends StatelessWidget {
  const new({
    super.key,
    this.primaryLabel,
    this.secondaryLabel,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  /// The label of the first action.
  final String? primaryLabel;

  /// The label of the second action.
  final String? secondaryLabel;

  /// Runs when the first action is pressed.
  final VoidCallback? onPrimaryPressed;

  /// Runs when the second action is pressed.
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return WrapLayout(
      gap: theme.space.sm,
      runGap: theme.space.xs2,
      children: [
        ?_button(
          context,
          primaryLabel,
          StratumButtonStyle.shaded,
          onPrimaryPressed,
        ),
        ?_button(
          context,
          secondaryLabel,
          StratumButtonStyle.ghost,
          onSecondaryPressed,
        ),
      ],
    );
  }

  Widget? _button(
    BuildContext context,
    String? label,
    StratumButtonStyle style,
    VoidCallback? onPressed,
  ) {
    if (label == null || label.isEmpty) return null;
    return StratumButton(
      label: label,
      style: style,
      size: WidgetSize.small,
      themeMode: ThemeMode.dark,
      onPressed: onPressed == null
          ? null
          : () {
              TooltipActionScope.maybeOf(context)?.close();
              onPressed();
            },
    );
  }
}
