import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumAccordion.text` constructor param, the `argsType` of
/// its stories.
///
/// `onExpansionChanged` has no field: the story passes a callback that
/// reports `onExpansionChanged called`.
class TextAccordionKnobs {
  const TextAccordionKnobs({
    required this.label,
    required this.content,
    required this.helperText,
    required this.helperEndText,
    required this.icon,
    this.caretSide = StratumAccordionCaretSide.start,
    required this.expanded,
    this.initiallyExpanded = false,
    required this.expandedLabel,
    required this.collapsedLabel,
    required this.loadingLabel,
    this.windowSize,
    this.style,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final RequiredPreset<String> content;
  final Preset<String> helperText;
  final Preset<String> helperEndText;
  final Preset<Widget> icon;
  final StratumAccordionCaretSide caretSide;

  /// `None` leaves the section self-managed; `Open` and `Closed` hand the
  /// state to the story, which never changes it.
  final Preset<bool> expanded;
  final bool initiallyExpanded;
  final Preset<String> expandedLabel;
  final Preset<String> collapsedLabel;
  final Preset<String> loadingLabel;
  final WindowSize? windowSize;
  final StratumAccordionStyle? style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumAccordionCustomStyle> customStyle;
}
