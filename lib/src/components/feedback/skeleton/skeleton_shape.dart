import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart' hide ShimmerEffect;
import 'package:skeletonizer/skeletonizer.dart'
    as skeletonizer
    show ShimmerEffect;

/// Marks the subtree of a skeleton mode, where one shared shimmer already
/// paints every [SkeletonShape] while [enabled], so a shape adds no zone of
/// its own; a disabled mode leaves each shape its own zone.
///
/// Private to the skeleton shapes and the skeleton mode, imported by path,
/// never through the barrel.
class SkeletonModeScope extends InheritedWidget {
  const new({super.key, this.enabled = true, required super.child});

  /// Whether the mode paints its subtree as skeleton shapes.
  final bool enabled;

  /// Whether an enabled skeleton mode sits above [context]; depends on the
  /// scope, so a shape rebuilds when the mode switches.
  static bool isActive(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SkeletonModeScope>()
          ?.enabled ??
      false;

  @override
  bool updateShouldNotify(SkeletonModeScope oldWidget) =>
      enabled != oldWidget.enabled;
}

/// The share of the band, from its start, at which the shimmer is at its
/// darkest: the asymmetric ramp skeletonizer's own shimmer draws.
const double _bandPeak = 2 / 3;

/// The painting effect of every skeleton shape: a shimmer from
/// `background.control.loading-1` through `background.control.loading-2`,
/// swept at constant speed over [shimmerDuration], else the theme's
/// `component.skeleton.shimmer-duration`, its dark band as wide as
/// [shimmerBand], else the theme's `component.skeleton.shimmer-band`, share of
/// the sweep, or the plain `loading-1` while `context.reducesMotion` is true or
/// that duration is zero.
PaintingEffect skeletonEffect(
  BuildContext context, {
  ThemeMode? themeMode,
  Duration? shimmerDuration,
  double? shimmerBand,
}) {
  final theme = StratumTheme.of(context, themeMode: themeMode);
  final control = theme.color.background.control;
  final cycle = shimmerDuration ?? theme.component.skeleton.shimmerDuration;
  if (context.reducesMotion || cycle == Duration.zero) {
    return SolidColorEffect(color: control.skeletonLoading1);
  }
  final band = shimmerBand ?? theme.component.skeleton.shimmerBand;
  // The gradient runs level, so the band starts at the gradient's start and
  // sits fully off the shape at both ends of the sweep: the sweep runs from
  // one band back to one shape width on.
  return skeletonizer.ShimmerEffect.raw(
    colors: [
      control.skeletonLoading1,
      control.skeletonLoading2,
      control.skeletonLoading1,
    ],
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    stops: [0, band * _bandPeak, band],
    lowerBound: -band,
    upperBound: 1,
    duration: cycle,
  );
}

/// The one shimmer zone of a group of [SkeletonShape]s.
///
/// Inside an active [SkeletonModeScope] it returns [child], which that mode
/// already paints; alone it sits [child] in a `Skeletonizer.zone` with
/// [skeletonEffect], so every [SkeletonShape] below it is a bare bone of that
/// one zone.
///
/// Private to the skeleton shapes, imported by path, never through the
/// barrel.
class SkeletonZone extends StatelessWidget {
  const new({
    super.key,
    this.shimmerDuration,
    this.shimmerBand,
    required this.child,
    this.themeMode,
  });

  /// The theme mode the shimmer colors read, or null for the app's.
  final ThemeMode? themeMode;

  /// The sweep length of the zone's own shimmer, at least zero, or null for
  /// the theme's.
  final Duration? shimmerDuration;

  /// The share of the sweep the dark band takes, from 0 to 1, or null for the
  /// theme's.
  final double? shimmerBand;

  /// The shapes the zone paints.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    assert(
      shimmerDuration?.isNegative != true,
      'A skeleton shimmer duration cannot be negative.',
    );
    assert(
      (shimmerBand ?? 0) >= 0 && (shimmerBand ?? 0) <= 1,
      'A skeleton shimmer band must lie from 0 to 1.',
    );
    if (SkeletonModeScope.isActive(context)) return child;
    return Skeletonizer.zone(
      effect: skeletonEffect(
        context,
        themeMode: themeMode,
        shimmerDuration: shimmerDuration,
        shimmerBand: shimmerBand,
      ),
      child: SkeletonModeScope(child: child),
    );
  }
}

/// One rounded skeleton bar, hidden from screen readers.
///
/// Inside a [SkeletonModeScope] it is a bare `Bone` that the mode paints;
/// alone it sits in its own [SkeletonZone]. A null [width] or [height] fills
/// the space the parent gives on that axis, so the parent must bound it.
///
/// Private to the skeleton shapes, imported by path, never through the
/// barrel.
class SkeletonShape extends StatelessWidget {
  const new({
    super.key,
    required this.radius,
    this.width,
    this.height,
    this.shimmerDuration,
    this.shimmerBand,
    this.themeMode,
  });

  /// The corner radius in logical px.
  final double radius;

  /// The width in logical px; null fills the parent's.
  final double? width;

  /// The height in logical px; null fills the parent's.
  final double? height;

  /// The theme mode the shimmer colors read, or null for the app's.
  final ThemeMode? themeMode;

  /// The sweep length of the shape's own shimmer, or null for the theme's.
  final Duration? shimmerDuration;

  /// The share of the sweep the dark band takes, or null for the theme's.
  final double? shimmerBand;

  @override
  Widget build(BuildContext context) {
    // The Align loosens a tight parent, which would otherwise override the
    // size, and shrinks to the shape when the parent is loose.
    return SkeletonZone(
      themeMode: themeMode,
      shimmerDuration: shimmerDuration,
      shimmerBand: shimmerBand,
      child: ExcludeSemantics(
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: width ?? double.infinity,
            height: height ?? double.infinity,
            child: Bone(uniRadius: radius),
          ),
        ),
      ),
    );
  }
}
