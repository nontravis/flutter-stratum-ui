import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumRadioCard` constructor param, the `argsType` of its
/// stories.
///
/// The card reports a pick through the `RadioGroup` above it, so the story
/// wraps it in one that reports `onChanged called`. `selected` has no param:
/// it decides whether the group value equals `value` when the story starts, and
/// the Playground keeps the pick the user makes until a knob changes it.
class RadioCardKnobs {
  const RadioCardKnobs({
    this.value = 'starter',
    this.label = 'Starter plan',
    required this.helperText,
    required this.errorText,
    this.icon = SlotPreset.icon,
    this.showSplit = false,
    this.feedbackState,
    this.style = StratumFieldStyle.outline,
    this.size,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    this.selected = false,
  });

  final String value;
  final String label;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final SlotPreset icon;
  final bool showSplit;
  final FeedbackState? feedbackState;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumRadioCustomStyle> customStyle;
  final bool selected;
}
