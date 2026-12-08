import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import 'loading_range_knob.dart';

/// One field per `StratumTextSkeleton` constructor param, the `argsType` of
/// its stories.
///
/// `shimmerDuration` is the sweep length in milliseconds, which the story
/// passes to the skeleton as a `Duration`. `shimmerBand` is the share of the
/// sweep its dark band covers.
class TextSkeletonKnobs {
  const TextSkeletonKnobs({
    this.fontSize = FontSize.s16,
    this.length = StratumTextSkeletonLength.threeFifths,
    this.align = StratumTextSkeletonAlign.start,
    this.lines = 1,
    this.seed = 0,
    this.shimmerDuration = defaultShimmerMilliseconds,
    this.shimmerBand = defaultShimmerBand,
    this.themeMode,
    required this.metrics,
  });

  final FontSize fontSize;
  final StratumTextSkeletonLength length;
  final StratumTextSkeletonAlign align;
  final int lines;
  final int seed;
  final int shimmerDuration;
  final double shimmerBand;
  final ThemeMode? themeMode;
  final Preset<StratumTextSkeletonMetrics> metrics;
}
