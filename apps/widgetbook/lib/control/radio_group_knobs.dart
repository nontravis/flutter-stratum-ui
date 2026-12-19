import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/preset.dart';

/// One field per `StratumRadioGroup` constructor param, the `argsType` of its
/// stories; `children` counts the rows the Playground draws, a mix of the four
/// radio row kinds.
///
/// `onChanged` has no field: the Playground keeps the pick the user makes
/// until a knob changes `groupValue`, and reports `onChanged called`.
class RadioGroupKnobs {
  const RadioGroupKnobs({
    required this.groupValue,
    this.groupLabel = 'How should we reach you?',
    required this.groupHelperText,
    required this.groupErrorText,
    this.children = 4,
    this.style = StratumFieldStyle.outline,
    this.size,
    this.disabled = false,
  });

  final Preset<String> groupValue;
  final String groupLabel;
  final Preset<String> groupHelperText;
  final Preset<String> groupErrorText;
  final int children;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final bool disabled;
}
