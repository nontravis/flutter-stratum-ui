import 'package:flutter/widgets.dart' show EditableTextContextMenuBuilder;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumStepper` constructor param, the `argsType` of its
/// stories.
///
/// `onChanged` has no field: the story passes a callback that keeps the
/// number and reports `onChanged called`. `value` is the number the stepper
/// shows, held inside `min` and `max`; the Playground keeps the number the
/// user steps to until a knob changes `value`. `onRemovePressed` has no field:
/// `removable` decides whether the story passes a callback that reports
/// `onRemovePressed called`.
class StepperKnobs {
  const StepperKnobs({
    this.value = 3,
    required this.min,
    required this.max,
    required this.step,
    required this.unit,
    required this.label,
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
    this.removable = false,
  });

  final int value;
  final Preset<num> min;
  final Preset<num> max;
  final RequiredPreset<num> step;
  final Preset<String> unit;
  final Preset<String> label;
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
  final bool removable;
}

/// The `min` presets of the stepper: `None`, then 0 and 1.
final stepperMinPresets = <Preset<num>>[
  const Preset.none(),
  Preset('0', (context) => 0),
  Preset('1', (context) => 1),
];

/// The `max` presets of the stepper: `None`, then 5 and 10.
final stepperMaxPresets = <Preset<num>>[
  const Preset.none(),
  Preset('5', (context) => 5),
  Preset('10', (context) => 10),
];

/// The `step` presets of the stepper: 1, then 2 and a half.
final stepperStepPresets = <RequiredPreset<num>>[
  RequiredPreset('1', (context) => 1),
  RequiredPreset('2', (context) => 2),
  RequiredPreset('0.5', (context) => 0.5),
];

/// The `customWidth` presets of the stepper: `None`, then 100 and 240 px of
/// least box width; a long number still widens the box.
final stepperCustomWidthPresets = customSizePresets(const [100.0, 240.0]);

/// The `customHeight` presets of the stepper: `None`, then 32, 40, and 56 px
/// of box height; the buttons follow the step the height picks.
final stepperCustomHeightPresets = customSizePresets(const [32.0, 40.0, 56.0]);
