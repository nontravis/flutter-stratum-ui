import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumBottomActions` constructor param, the `argsType` of
/// its stories.
class BottomActionsKnobs {
  const BottomActionsKnobs({
    required this.primaryButton,
    required this.secondaryButton,
    required this.tertiaryButton,
    required this.negativeButton,
    required this.slot,
    this.position = StratumBottomActionsPosition.horizontal,
    this.reverse = false,
    this.safeArea = false,
    this.windowSize,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
  });

  final Preset<Widget> primaryButton;
  final Preset<Widget> secondaryButton;
  final Preset<Widget> tertiaryButton;
  final Preset<Widget> negativeButton;
  final Preset<Widget> slot;
  final StratumBottomActionsPosition position;
  final bool reverse;
  final bool safeArea;
  final WindowSize? windowSize;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumBottomActionsStyle> customStyle;
}
