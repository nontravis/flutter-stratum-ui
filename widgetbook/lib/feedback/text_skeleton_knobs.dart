import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import 'loading_range_knob.dart';

/// One field per `StratumTextSkeleton` constructor param, the `argsType` of
/// its stories.
///
/// `shimmerDuration` and `shimmerBand` are no constructor params: they set the
/// theme's skeleton shimmer sweep, in milliseconds, and the share of the sweep
/// its dark band covers, for the story.
class TextSkeletonKnobs {
  const TextSkeletonKnobs({
    this.themeMode,
    this.fontSize = FontSize.s16,
    this.length = StratumTextSkeletonLength.threeFifths,
    this.align = StratumTextSkeletonAlign.start,
    this.lines = 1,
    this.seed = 0,
    this.shimmerDuration = defaultShimmerMilliseconds,
    this.shimmerBand = defaultShimmerBand,
  });

  final ThemeMode? themeMode;
  final FontSize fontSize;
  final StratumTextSkeletonLength length;
  final StratumTextSkeletonAlign align;
  final int lines;
  final int seed;
  final int shimmerDuration;
  final double shimmerBand;
}
