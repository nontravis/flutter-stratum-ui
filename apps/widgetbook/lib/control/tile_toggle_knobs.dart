import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTileToggle` constructor param, the `argsType` of its
/// stories.
///
/// `onChanged` has no field: the Playground keeps the value the user switches
/// to until a knob changes `value`, and reports `onChanged called`.
class TileToggleKnobs {
  const TileToggleKnobs({
    this.value = false,
    this.label = 'Wi-Fi',
    this.icon = SlotPreset.icon,
    required this.mixedLabel,
    required this.loadingLabel,
    this.feedbackState,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
  });

  final bool? value;
  final String label;
  final SlotPreset icon;
  final Preset<String> mixedLabel;
  final Preset<String> loadingLabel;
  final FeedbackState? feedbackState;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumToggleCustomStyle> customStyle;
}

/// The `customSize` presets of the tile toggle: `None`, then 84, 120, and
/// 160 px. 84 is the smallest side that holds the icon the Playground shows,
/// below the 96 px Figma draws; the others are above it.
final tileToggleCustomSizePresets = customSizePresets(const [
  84.0,
  120.0,
  160.0,
]);
