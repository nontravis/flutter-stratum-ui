import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import 'loading_range_knob.dart';

/// One field per `StratumSquareSkeleton` constructor param, the `argsType` of its
/// stories.
///
/// `dimension` starts at 48: a null one fills the space its parent gives,
/// which the Playground's own frame would have to bound.
///
/// `shimmerDuration` is the sweep length in milliseconds, which the story
/// passes to the shape as a `Duration`. `shimmerBand` is the share of the sweep
/// its dark band covers.
class SquareSkeletonKnobs {
  const SquareSkeletonKnobs({
    this.dimension = 48,
    this.shimmerDuration = defaultShimmerMilliseconds,
    this.shimmerBand = defaultShimmerBand,
    this.themeMode,
  });

  final double? dimension;
  final int shimmerDuration;
  final double shimmerBand;
  final ThemeMode? themeMode;
}
