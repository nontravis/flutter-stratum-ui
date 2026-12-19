/// @docImport 'package:flutter_stratum_ui/src/components/feedback/list_skeleton/list_skeleton.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Holds the place of a round item, such as a profile photo or an avatar,
/// while it loads.
///
/// Also called: Shimmer, Content Loader.
///
/// Draws a circle of [dimension] logical px, or an oval that fills the space
/// its parent gives when [dimension] is null, so the parent must bound it.
/// Inside a Column or ListView, which leave a height unbounded, give a
/// [dimension]. Runs its own shimmer on the theme's loading colors when no
/// skeleton mode surrounds it, holds the base color while
/// `context.reducesMotion` is true, and stays out of the semantics tree.
///
/// ## Use when
///
/// - A round picture or avatar arrives after a request and its final
///   dimensions are known
/// - Several shapes show together; wrap them in one [StratumSkeleton], which
///   paints them on one shimmer, where each bare shape runs its own
///
/// ## Don't use when
///
/// - The item is square or rectangular; use [StratumSquareSkeleton] instead
/// - The item is lines of text; use [StratumTextSkeleton] instead
/// - A whole list of rows is loading; use [StratumListSkeleton] instead
///
/// ## Accessibility
///
/// - Hides the shape from screen readers; mark the region busy from the
///   skeleton mode or from the app
/// - Honors reduced motion by showing the shape without the shimmer
class StratumOvalSkeleton extends StratumStatelessWidget {
  const new({
    super.key,
    this.dimension,
    this.shimmerDuration,
    this.shimmerBand,
    super.themeMode,
  }) : assert(
         dimension == null || dimension >= 0,
         'A skeleton dimension cannot be negative.',
       );

  /// The width and height in logical px; null fills the parent's space.
  final double? dimension;

  /// The sweep length of the shape's own shimmer outside a skeleton mode, or
  /// null for the theme's.
  final Duration? shimmerDuration;

  /// The share of the sweep the dark band takes outside a skeleton mode, from
  /// 0 to 1, or null for the theme's.
  final double? shimmerBand;

  /// False: the shape is decoration and adds no node to the semantics tree.
  @override
  bool get contributesSemantics => false;

  @override
  Widget build(BuildContext context) => SkeletonShape(
    radius: StratumTheme.of(context, themeMode: themeMode).radius.full,
    width: dimension,
    height: dimension,
    themeMode: themeMode,
    shimmerDuration: shimmerDuration,
    shimmerBand: shimmerBand,
  );
}
