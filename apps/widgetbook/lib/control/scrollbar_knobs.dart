import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// What the `child` knob puts in the scrollbar: a scroll view of its own.
enum ScrollbarContent {
  /// A vertical list that overflows its viewport.
  verticalList,

  /// A horizontal list that overflows its viewport.
  horizontalList,

  /// A vertical list that fits its viewport, so the bar draws nothing.
  fittingList,
}

/// One field per `StratumScrollbar` constructor param, the `argsType` of its
/// stories.
///
/// `controller` has no field: the story's scroll view owns its controller.
class ScrollbarKnobs {
  const ScrollbarKnobs({
    this.child = ScrollbarContent.verticalList,
    this.look,
    required this.customWidth,
    required this.customHeight,
    required this.customStyle,
  });

  final ScrollbarContent child;
  final StratumScrollbarLook? look;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final Preset<StratumScrollbarStyle> customStyle;
}

/// The `customWidth` presets of the scrollbar: `None`, then 12 and 20 px of
/// bar thickness.
final scrollbarCustomWidthPresets = customSizePresets(const [12.0, 20.0]);

/// The `customHeight` presets of the scrollbar: `None`, then 120 and 160 px of
/// bar length.
final scrollbarCustomHeightPresets = customSizePresets(const [120.0, 160.0]);

/// `None`, which keeps the look's own values and runs on-scroll, then the two
/// modes and four styles that set one field each.
final scrollbarCustomStylePresets = <Preset<StratumScrollbarStyle>>[
  const Preset.none(),
  Preset(
    'Always visible',
    (context) => const StratumScrollbarStyle(
      visibility: StratumScrollbarVisibility.always,
    ),
  ),
  Preset(
    'On scroll',
    (context) => const StratumScrollbarStyle(
      visibility: StratumScrollbarVisibility.onScroll,
    ),
  ),
  Preset(
    'Windows look',
    (context) =>
        const StratumScrollbarStyle(look: StratumScrollbarLook.windows),
  ),
  Preset(
    'Brand thumb',
    (context) =>
        StratumScrollbarStyle(thumbColor: context.theme.color.icon.color.brand),
  ),
  Preset(
    'Square thumb',
    (context) => const StratumScrollbarStyle(thumbRadius: 0),
  ),
  Preset(
    'Tinted track',
    (context) => StratumScrollbarStyle(
      trackColor: context.theme.color.background.subtle.brand,
    ),
  ),
];
