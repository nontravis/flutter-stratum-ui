import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/pin_input/stratum_pin_input_custom_style.dart';

import '../kit/preset.dart';

/// One field per `StratumPinInput` constructor param, the `argsType` of its
/// stories.
///
/// `controller`, `focusNode`, `onChanged`, and `onCompleted` have no field:
/// the story passes no controller and no focus node, and each callback reports
/// itself on screen. `referenceLabel`, `codeLengthLabel`, and
/// `filledCountLabel` are content: each picks the function that writes one built
/// text.
class PinInputKnobs {
  const PinInputKnobs({
    required this.semanticLabel,
    required this.length,
    this.autofocus = false,
    this.secure = true,
    required this.errorText,
    required this.reference,
    required this.referenceLabel,
    required this.codeLengthLabel,
    required this.filledCountLabel,
    this.style = StratumFieldStyle.outline,
    this.disabled = false,
    required this.customStyle,
  });

  final RequiredPreset<String> semanticLabel;
  final RequiredPreset<int> length;
  final bool autofocus;
  final bool secure;
  final Preset<String> errorText;
  final Preset<String> reference;
  final Preset<String Function(String reference)> referenceLabel;
  final Preset<String Function(int length)> codeLengthLabel;
  final Preset<String Function(int filled, int length)> filledCountLabel;
  final StratumFieldStyle style;
  final bool disabled;
  final Preset<StratumPinInputCustomStyle> customStyle;
}

/// The `length` presets of the pin input: 6 cells first, then the other counts
/// the widget takes.
final pinInputLengthPresets = <RequiredPreset<int>>[
  RequiredPreset('6', (context) => 6),
  RequiredPreset('4', (context) => 4),
  RequiredPreset('5', (context) => 5),
  RequiredPreset('7', (context) => 7),
  RequiredPreset('8', (context) => 8),
];
