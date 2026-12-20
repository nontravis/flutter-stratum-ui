import 'package:flutter/widgets.dart' show EditableTextContextMenuBuilder;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumNumberInput` constructor param, the `argsType` of
/// its stories.
///
/// `onChanged` has no field: the story passes a callback that keeps the
/// number and reports `onChanged called`. `value` is the number the field
/// shows, held inside `min` and `max`; the Playground keeps the number the user
/// steps to until a knob changes `value`.
class NumberInputKnobs {
  const NumberInputKnobs({
    this.value = 5,
    required this.min,
    required this.max,
    required this.step,
    this.isLoading = false,
    required this.label,
    required this.helperText,
    required this.errorText,
    required this.warningText,
    required this.successText,
    required this.selectionActionsBuilder,
    required this.contextMenuBuilder,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
  });

  final int value;
  final Preset<num> min;
  final Preset<num> max;
  final RequiredPreset<num> step;
  final bool isLoading;
  final Preset<String> label;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final Preset<SelectTooltipActionsBuilder> selectionActionsBuilder;
  final Preset<EditableTextContextMenuBuilder> contextMenuBuilder;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
}

/// The `min` presets of the number input: `None`, then 0, 1, and -10.
final numberInputMinPresets = <Preset<num>>[
  const Preset.none(),
  Preset('0', (context) => 0),
  Preset('1', (context) => 1),
  Preset('-10', (context) => -10),
];

/// The `max` presets of the number input: `None`, then 10 and 100.
final numberInputMaxPresets = <Preset<num>>[
  const Preset.none(),
  Preset('10', (context) => 10),
  Preset('100', (context) => 100),
];

/// The `step` presets of the number input: 1, then a half and 5.
final numberInputStepPresets = <RequiredPreset<num>>[
  RequiredPreset('1', (context) => 1),
  RequiredPreset('0.5', (context) => 0.5),
  RequiredPreset('5', (context) => 5),
];

/// The `customWidth` presets of the number input: `None`, then 200 and 360 px
/// of field width.
final numberInputCustomWidthPresets = customSizePresets(const [200.0, 360.0]);

/// The `customHeight` presets of the number input: `None`, then 24, 32, 40,
/// and 56 px of box height; the step chips keep their drawn size.
final numberInputCustomHeightPresets = customSizePresets(const [
  24.0,
  32.0,
  40.0,
  56.0,
]);
