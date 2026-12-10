import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumCheckboxCard` constructor param, the `argsType` of
/// its stories.
///
/// `onChanged` has no field: the Playground keeps the value the user ticks
/// until a knob changes `value`, and reports `onChanged called`.
class CheckboxCardKnobs {
  const CheckboxCardKnobs({
    this.value = false,
    this.label = 'Priority support',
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
  });

  final bool value;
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
  final Preset<StratumCheckboxCustomStyle> customStyle;
}
