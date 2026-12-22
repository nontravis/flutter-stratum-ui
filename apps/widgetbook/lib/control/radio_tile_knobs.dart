import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumRadioTile` constructor param, the `argsType` of its
/// stories.
///
/// The tile reports a pick through the `RadioGroup` above it, so the story
/// wraps it in one that reports `onChanged called`. `selected` has no param:
/// it decides whether the group value equals `value` when the story starts, and
/// the Playground keeps the pick the user makes until a knob changes it.
class RadioTileKnobs {
  const RadioTileKnobs({
    this.value = 'car',
    this.label = 'Car',
    this.icon = SlotPreset.icon,
    this.feedbackState,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    this.selected = false,
  });

  final String value;
  final String label;
  final SlotPreset icon;
  final FeedbackState? feedbackState;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumRadioCustomStyle> customStyle;
  final bool selected;
}

/// The `customSize` presets of the radio tile: `None`, then 96, 120, and
/// 160 px. 96 is the Figma side and also the smallest side that holds the icon
/// the Playground shows; the others are above it.
final radioTileCustomSizePresets = customSizePresets(const [
  96.0,
  120.0,
  160.0,
]);
