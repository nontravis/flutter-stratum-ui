import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import 'loading_range_knob.dart';

/// One field per `StratumListSkeleton` constructor param, the `argsType` of its
/// stories.
///
/// `dimension` starts at 24: a null one fills the space its parent gives,
/// which the Playground's own frame would have to bound.
///
/// `shimmerDuration` and `shimmerBand` are no constructor params: they set the
/// theme's skeleton shimmer sweep, in milliseconds, and the share of the sweep
/// its dark band covers, for the story.
class ListSkeletonKnobs {
  const ListSkeletonKnobs({
    this.themeMode,
    this.dimension = 24,
    this.shimmerDuration = defaultShimmerMilliseconds,
    this.shimmerBand = defaultShimmerBand,
  });

  final ThemeMode? themeMode;
  final double? dimension;
  final int shimmerDuration;
  final double shimmerBand;
}
