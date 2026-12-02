import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/custom_size_presets.dart';

/// The `value` knob of a determinate loading component: a slider from 0.0 to
/// 1.0 in steps of 0.01, starting at [initial].
NullableDoubleArg loadingValueKnob({double initial = 0.4}) => NullableDoubleArg(
  initial,
  name: 'value',
  style: const SliderDoubleArgStyle(min: 0, max: 1, divisions: 100),
);

/// The `dimension` knob of a skeleton shape: a slider from [min] to [max] px
/// in steps of [step], starting at [initial].
NullableDoubleArg skeletonDimensionKnob({
  required double initial,
  double min = 8,
  double max = 128,
  double step = 4,
}) => NullableDoubleArg(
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

/// The story setup of a skeleton story: [child] under the nearest theme with
/// `component.skeleton.shimmer-duration` set to [milliseconds] and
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
/// 100, starting at [initial], one cycle of the bar's loop.
IntArg barCycleKnob(int initial) => IntArg(
  initial,
  name: 'cycle',
  style: const SliderIntArgStyle(min: 300, max: 3000, divisions: 27),
);

/// The story setup of a bar story: [child] under the nearest theme with
/// `component.<durationKey>` set to [milliseconds], so the story shows
/// another cycle length, and with the app's reduced-motion flag set when
/// [animated] is false, then Widgetbook's own setup that rebuilds the story
/// when an arg changes.
Widget barStorySetup(
  BuildContext context,
  Widget child,
  StoryArgs args, {
  required String durationKey,
  required int milliseconds,
  bool animated = true,
}) => loopingStorySetup(
  context,
  _withComponentScalars(
    context,
    child,
    milliseconds: {durationKey: milliseconds},
  ),
  args,
  animated: animated,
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
