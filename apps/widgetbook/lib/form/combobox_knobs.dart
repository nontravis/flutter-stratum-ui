import 'dart:async';

import 'package:flutter/widgets.dart' show EditableTextContextMenuBuilder;
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// What a story's `optionsBuilder` knob puts in the combobox.
typedef ComboboxOptions = FutureOr<Iterable<String>> Function(String query);

/// One field per `StratumCombobox` constructor param, the `argsType` of its
/// stories.
///
/// `displayStringForOption`, `onSelected`, `onChanged`, and `onCleared` have no
/// field: the options are plain city names, and the story passes callbacks that
/// keep the pick and report `onSelected called`, `onChanged called`, and
/// `onCleared called`; `clearable` decides whether the story passes
/// `onCleared`. `value` is the city the field shows; the Playground keeps the
/// city the user picks until a knob changes `value`.
class ComboboxKnobs {
  const ComboboxKnobs({
    required this.optionsBuilder,
    required this.value,
    required this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    required this.placeholder,
    required this.label,
    required this.helperText,
    required this.errorText,
    required this.warningText,
    required this.successText,
    required this.selectionActionsBuilder,
    required this.contextMenuBuilder,
    this.menuStyle,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.clearable = false,
  });

  final RequiredPreset<ComboboxOptions> optionsBuilder;
  final Preset<String> value;
  final Preset<StratumIconContent> lead;
  final StratumIconStyle leadStyle;
  final Preset<String> placeholder;
  final Preset<String> label;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final Preset<SelectTooltipActionsBuilder> selectionActionsBuilder;
  final Preset<EditableTextContextMenuBuilder> contextMenuBuilder;
  final StratumMenuStyle? menuStyle;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final bool clearable;
}

/// `None`, which draws no lead, then one content of each kind: a glyph, an
/// emoji, a square avatar holding a country code, and a circle avatar.
final comboboxLeadPresets = <Preset<StratumIconContent>>[
  const Preset.none(),
  Preset(
    'Glyph',
    (context) => const StratumIconContent.icon(
      PhosphorIconsRegular.mapPin,
      filled: PhosphorIconsFill.mapPin,
    ),
  ),
  Preset('Emoji', (context) => const StratumIconContent.emoji('🌍')),
  Preset(
    'Square avatar',
    (context) => const StratumIconContent.squareAvatar(
      initials: 'DE',
      color: StratumBadgeColor.blue,
    ),
  ),
  Preset(
    'Circle avatar',
    (context) => const StratumIconContent.circleAvatar(
      initials: 'JC',
      color: StratumBadgeColor.blue,
    ),
  ),
];

/// The `customWidth` presets of the combobox: `None`, then 200 and 360 px of
/// field width.
final comboboxCustomWidthPresets = customSizePresets(const [200.0, 360.0]);

/// The `customHeight` presets of the combobox: `None`, then 24, 32, 40, and 56
/// px of box height.
final comboboxCustomHeightPresets = customSizePresets(const [
  24.0,
  32.0,
  40.0,
  56.0,
]);
