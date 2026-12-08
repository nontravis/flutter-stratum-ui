import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/slot_preset.dart';
import 'loading_range_knob.dart';

/// One field per `StratumSkeleton` constructor param, the `argsType` of its
/// stories.
///
/// `shimmerDuration` and `shimmerBand` are no constructor params: they set the
/// theme's skeleton shimmer sweep, in milliseconds, and the share of the sweep
/// its dark band covers, for the story.
class SkeletonKnobs {
  const SkeletonKnobs({
    this.enabled = true,
    this.child = SlotPreset.text,
    this.themeMode,
    this.shimmerDuration = defaultShimmerMilliseconds,
    this.shimmerBand = defaultShimmerBand,
  });

  final bool enabled;
  final SlotPreset child;
  final ThemeMode? themeMode;
  final int shimmerDuration;
  final double shimmerBand;
}
