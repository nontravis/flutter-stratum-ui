import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumCheckboxTile` constructor param, the `argsType` of
/// its stories.
///
/// `onChanged` has no field: the Playground keeps the value the user ticks
/// until a knob changes `value`, and reports `onChanged called`.
class CheckboxTileKnobs {
  const CheckboxTileKnobs({
    this.value = false,
    this.label = 'Wi-Fi',
    this.icon = SlotPreset.icon,
    this.feedbackState,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
  });

  final bool value;
  final String label;
  final SlotPreset icon;
  final FeedbackState? feedbackState;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumCheckboxCustomStyle> customStyle;
}

/// The `customSize` presets of the checkbox tile: `None`, then 96, 120, and
/// 160 px. 96 is the Figma side and also the smallest side that holds the icon
/// the Playground shows; the others are above it.
final checkboxTileCustomSizePresets = customSizePresets(const [
  96.0,
  120.0,
  160.0,
]);
