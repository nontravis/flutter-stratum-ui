import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';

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
