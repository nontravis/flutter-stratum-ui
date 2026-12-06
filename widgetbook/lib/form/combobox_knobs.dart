import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// What a story's `optionsBuilder` knob puts in the combobox.
typedef ComboboxOptions = FutureOr<Iterable<String>> Function(String query);

/// One field per `StratumCombobox` constructor param, the `argsType` of its
/// stories.
///
/// `displayStringForOption`, `onSelected`, and `onChanged` have no field: the
/// options are plain city names, and the story passes callbacks that keep the
/// pick and report `onSelected called` and `onChanged called`. `value` is the
/// city the field shows; the Playground keeps the city the user picks until a
/// knob changes `value`.
class ComboboxKnobs {
  const ComboboxKnobs({
    required this.optionsBuilder,
    required this.value,
    required this.onCleared,
    this.icon = SlotPreset.none,
    this.size,
    required this.placeholder,
    required this.label,
    required this.helperText,
    required this.errorText,
    required this.warningText,
    required this.successText,
    this.style = StratumFieldStyle.outline,
    this.disabled = false,
    required this.customWidth,
    required this.customHeight,
  });

  final RequiredPreset<ComboboxOptions> optionsBuilder;
  final Preset<String> value;
  final Preset<VoidCallback> onCleared;
  final SlotPreset icon;
  final WidgetSize? size;
  final Preset<String> placeholder;
  final Preset<String> label;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final StratumFieldStyle style;
  final bool disabled;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
}

/// The `customWidth` presets of the combobox: `None`, then 200 and 360 px of
/// field width.
final comboboxCustomWidthPresets = customSizePresets(const [200.0, 360.0]);

/// The `customHeight` presets of the combobox: `None`, then 32, 40, and 56 px
/// of box height.
final comboboxCustomHeightPresets = customSizePresets(const [32.0, 40.0, 56.0]);
