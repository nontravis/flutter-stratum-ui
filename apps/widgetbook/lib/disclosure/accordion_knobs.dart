import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumAccordion` constructor param, the `argsType` of its
/// stories.
///
/// `onExpansionChanged` has no field: the story passes a callback that
/// reports `onExpansionChanged called`.
class AccordionKnobs {
  const AccordionKnobs({
    required this.label,
    required this.body,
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
  final RequiredPreset<Widget> body;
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

/// The `customWidth` presets of the accordion: `None`, then 240, 320, 480 px.
///
/// The first wraps the header texts, the last gives the body room.
final accordionCustomWidthPresets = customSizePresets(const [
  240.0,
  320.0,
  480.0,
]);

/// The `customHeight` presets of the accordion: `None`, then 30, 48, 60, 80
/// px.
///
/// One sits under the small header, the rest between the steps and above the
/// largest.
final accordionCustomHeightPresets = customSizePresets(const [
  30.0,
  48.0,
  60.0,
  80.0,
]);
