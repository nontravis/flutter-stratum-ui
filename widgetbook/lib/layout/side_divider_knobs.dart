import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumSideDivider` constructor param, the `argsType` of
/// its stories.
class SideDividerKnobs {
  const SideDividerKnobs({
    this.handle = StratumSideDividerHandle.center,
    required this.state,
    required this.customStyle,
  });

  final StratumSideDividerHandle handle;

  /// `None` leaves the state to the split, which follows the pointer, a drag,
  /// and focus; each other preset pins one state.
  final Preset<SplitDividerState> state;
  final Preset<WidgetStyle> customStyle;
}
