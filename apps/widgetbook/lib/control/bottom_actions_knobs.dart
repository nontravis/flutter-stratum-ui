import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// The `customWidth` presets of the bottom actions: `None`, then 200 and 360 px
/// of bar width.
final bottomActionsCustomWidthPresets = customSizePresets(const [200.0, 360.0]);

/// The `customHeight` presets of the bottom actions: `None`, then 32, 40, and 56
/// px of bar height.
final bottomActionsCustomHeightPresets = customSizePresets(const [
  32.0,
  40.0,
  56.0,
]);

/// One field per `StratumBottomActions` constructor param, the `argsType` of
/// its stories.
class BottomActionsKnobs {
  const BottomActionsKnobs({
    required this.primaryButton,
    required this.secondaryButton,
    required this.tertiaryButton,
    required this.negativeButton,
    required this.slot,
    this.position = StratumBottomActionsPosition.horizontalResponsive,
    this.reverse = false,
    this.safeArea = false,
    this.windowSize,
    this.size = WidgetSize.large,
    required this.customWidth,
    required this.customHeight,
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
  final WidgetSize size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumBottomActionsStyle> customStyle;
}
