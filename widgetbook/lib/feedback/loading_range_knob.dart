import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// The `value` knob of a determinate loading component: a slider from 0.0 to
/// 1.0 in steps of 0.01, starting at [initial].
NullableDoubleArg loadingValueKnob({double initial = 0.4}) => NullableDoubleArg(
  initial,
  name: 'value',
  style: const SliderDoubleArgStyle(min: 0, max: 1, divisions: 100),
);

/// A nullable slider knob that rests on its own minimum while unset.
///
/// Widgetbook draws a nullable double slider at `0.0` while unset, which
/// asserts when the slider starts above zero.
class _MinRestingSliderArg extends NullableDoubleArg {
  _MinRestingSliderArg(
    super.value, {
    super.name,
    required SliderDoubleArgStyle super.style,
  });

  @override
  Field<double> get field {
    final slider = style as SliderDoubleArgStyle;
    return DoubleSliderField(
      name: 'value',
      initialValue: value ?? slider.min,
      min: slider.min,
      max: slider.max,
      divisions: slider.divisions,
    );
  }
}

/// The `dimension` knob of a skeleton shape: a slider from [min] to [max] px
/// in steps of [step], starting at [initial].
NullableDoubleArg skeletonDimensionKnob({
  required double initial,
  double min = 8,
  double max = 128,
  double step = 4,
}) => _MinRestingSliderArg(
  initial,
  name: 'dimension',
  style: SliderDoubleArgStyle(
    min: min,
    max: max,
    divisions: ((max - min) / step).round(),
  ),
);

/// The sizes the `customSize` knob of the indeterminate spinner offers, in px.
const _spinnerCustomSizes = [8.0, 16.0, 24.0, 32.0, 48.0, 64.0, 96.0, 128.0];

/// `None`, which leaves the spinner at its own size, then each of
/// [_spinnerCustomSizes]; a preset needs no slider position for an unset size.
final spinnerCustomSizePresets = customSizePresets(_spinnerCustomSizes);

/// `None`, which leaves a spinner on the step its size picks, then two models
/// built by `copyWith`: the small step, and the medium step with a 6 px
/// stroke. Shared by the spinners and the loading more row; a model's own side
/// sizes the box unless a custom size is set.
final spinnerMetricsPresets = <Preset<StratumSpinnerMetrics>>[
  const Preset.none(),
  Preset('Small step', (context) => StratumSpinnerMetrics.of(WidgetSize.small)),
  Preset(
    'Thick arc',
    (context) =>
        StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(stroke: 6),
  ),
];

/// `None`, which leaves a bar on the step its size picks, then two models built
/// by `copyWith`: the thin step, and the medium step at 16 px. Shared by the
/// four bars; a custom height still wins.
final barMetricsPresets = <Preset<StratumProgressBarMetrics>>[
  const Preset.none(),
  Preset(
    'Thin track',
    (context) => StratumProgressBarMetrics.of(WidgetSize.small),
  ),
  Preset(
    'Thick track',
    (context) =>
        StratumProgressBarMetrics.of(WidgetSize.medium).copyWith(thickness: 16),
  ),
];

/// The track thicknesses the `customHeight` knob of the four bars offers, in
/// px: one under the thinnest step, two between steps, and one above the
/// thickest.
const _barCustomHeights = [1.0, 4.0, 12.0, 32.0];

/// `None`, which leaves a bar at its `size` step, then each of
/// [_barCustomHeights], shared by the four bars as their steps are.
final barCustomHeights = customSizePresets(_barCustomHeights);

/// The track lengths the `customWidth` knob of the four bars offers, in px:
/// one narrower than a bar's default length, the rest wider.
const _barCustomWidths = [80.0, 160.0, 240.0];

/// `None`, which leaves a bar at the width its parent gives, then each of
/// [_barCustomWidths], shared by the four bars.
final barCustomWidths = customSizePresets(_barCustomWidths);

/// The shimmer sweep length, in milliseconds, a skeleton story's
/// `shimmerDuration` knob starts at: the default theme's own.
const defaultShimmerMilliseconds = 1250;

/// The `shimmerDuration` knob of a skeleton story: a slider from 300 to
/// 3000 ms in steps of 100, one sweep of the shimmer.
IntArg shimmerDurationKnob() => IntArg(
  defaultShimmerMilliseconds,
  name: 'shimmerDuration',
  style: const SliderIntArgStyle(min: 300, max: 3000, divisions: 27),
);

/// [child] under the nearest theme with each `component.<key>` duration of
/// [milliseconds] and each `component.<key>` percent of [fractions] set, so
/// the story shows another loop speed or look; [child] as it is when no theme
/// application sits above.
Widget _withComponentScalars(
  BuildContext context,
  Widget child, {
  Map<String, int> milliseconds = const {},
  Map<String, double> fractions = const {},
}) {
  final application = context
      .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
  if (application == null) return child;
  StratumThemeData? retimed(StratumThemeData? data) => data?.copyWith(
    componentDurations: {
      ...data.componentDurations,
      for (final MapEntry(:key, :value) in milliseconds.entries)
        key: Duration(milliseconds: value),
    },
    componentFractions: {...data.componentFractions, ...fractions},
  );
  final themes = application.themes;
  return StratumThemeApplication(
    themes: StratumThemeSet(
      light: retimed(themes.light)!,
      dark: retimed(themes.dark),
      highContrastLight: retimed(themes.highContrastLight),
      highContrastDark: retimed(themes.highContrastDark),
    ),
    themeMode: application.themeMode,
    highContrast: application.highContrast,
    child: child,
  );
}

/// The share of the sweep a skeleton story's `shimmerBand` knob starts at: the
/// default theme's own.
const defaultShimmerBand = 0.8;

/// The `shimmerBand` knob of a skeleton story: a slider from 0.1 to 1.0 in
/// steps of 0.05, the share of the sweep the dark band of the shimmer covers.
DoubleArg shimmerBandKnob() => DoubleArg(
  defaultShimmerBand,
  name: 'shimmerBand',
  style: const SliderDoubleArgStyle(min: 0.1, max: 1, divisions: 18),
);

/// The story setup of the skeleton mode page: [child] under the nearest theme
/// with `component.skeleton.shimmer-duration` set to [milliseconds] and
/// `component.skeleton.shimmer-band` set to [band], so the story shows
/// another shimmer speed and band, then Widgetbook's own setup that rebuilds
/// the story when an arg changes.
Widget skeletonStorySetup(
  BuildContext context,
  Widget child,
  StoryArgs args, {
  required int milliseconds,
  required double band,
}) => Story.defaultSetup(
  context,
  _withComponentScalars(
    context,
    child,
    milliseconds: {'skeleton.shimmer-duration': milliseconds},
    fractions: {'skeleton.shimmer-band': band},
  ),
  args,
);

/// The cycle, in milliseconds, an indeterminate progress bar story's `cycle`
/// knob starts at: the default theme's own.
const defaultIndeterminateCycleMilliseconds = 1800;

/// The cycle, in milliseconds, a buffering bar story's `cycle` knob starts
/// at: the default theme's own.
const defaultBufferingCycleMilliseconds = 400;

/// The `cycle` knob of a bar story: a slider from 300 to 3000 ms in steps of
/// 100, starting at [initial], the `cycle` the story passes to its bar.
IntArg barCycleKnob(int initial) => IntArg(
  initial,
  name: 'cycle',
  style: const SliderIntArgStyle(min: 300, max: 3000, divisions: 27),
);

/// The story setup of a looping story: [child] with the app's
/// reduced-motion flag set when [animated] is false, so the loop holds still,
/// then Widgetbook's own setup that rebuilds the story when an arg changes.
Widget loopingStorySetup(
  BuildContext context,
  Widget child,
  StoryArgs args, {
  required bool animated,
}) => Story.defaultSetup(
  context,
  animated
      ? child
      : MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child,
        ),
  args,
);

/// The `segmentCount` knob of a segmented bar: a slider from 1 to 12.
IntArg segmentCountKnob() => IntArg(
  6,
  name: 'segmentCount',
  style: const SliderIntArgStyle(min: 1, max: 12, divisions: 11),
);

/// The `completedCount` knob of a segmented bar: a slider from 0 to 12.
NullableIntArg completedCountKnob() => NullableIntArg(
  2,
  name: 'completedCount',
  style: const SliderIntArgStyle(min: 0, max: 12, divisions: 12),
);

/// The `lines` knob of a text skeleton: a slider from 1 to 8.
IntArg textSkeletonLinesKnob() => IntArg(
  1,
  name: 'lines',
  style: const SliderIntArgStyle(min: 1, max: 8, divisions: 7),
);

/// The `seed` knob of a text skeleton: a slider from 0 to 99.
IntArg textSkeletonSeedKnob() => IntArg(
  0,
  name: 'seed',
  style: const SliderIntArgStyle(min: 0, max: 99, divisions: 99),
);

/// `None`, which leaves a text skeleton on the Figma row of its font size,
/// then the 16 px row, and a 40 px row built by `copyWith` at the
/// 16 px font size.
final textSkeletonMetricsPresets = <Preset<StratumTextSkeletonMetrics>>[
  const Preset.none(),
  Preset('Tight row', (context) => StratumTextSkeletonMetrics.of(FontSize.s10)),
  Preset(
    'Tall row',
    (context) =>
        StratumTextSkeletonMetrics.of(FontSize.s16).copyWith(rowHeight: 40),
  ),
];
