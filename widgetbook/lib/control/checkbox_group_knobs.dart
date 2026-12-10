import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/preset.dart';

/// One field per `StratumCheckboxGroup` constructor param, the `argsType` of
/// its stories; `children` counts the rows the Playground draws, a mix of the
/// four checkbox row kinds.
class CheckboxGroupKnobs {
  const CheckboxGroupKnobs({
    this.groupLabel = 'How should we reach you?',
    required this.groupHelperText,
    required this.groupErrorText,
    this.children = 4,
    this.style = StratumFieldStyle.outline,
    this.size,
    this.disabled = false,
  });

  final String groupLabel;
  final Preset<String> groupHelperText;
  final Preset<String> groupErrorText;
  final int children;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final bool disabled;
}
