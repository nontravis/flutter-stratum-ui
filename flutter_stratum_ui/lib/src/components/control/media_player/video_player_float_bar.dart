import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:meta/meta.dart';

/// The controls of the floating style: a blurred panel that floats over the
/// foot of the picture.
///
/// Internal: no barrel exports this file.
@internal
class VideoFloatBar extends StatelessWidget {
  const new({
    super.key,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.child,
    required this.color,
    required this.metrics,
  });

  // MARK: - Properties

  final StratumVideoPlayerMetrics metrics;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius borderRadius;

  /// The controls, or what stands in for them.
  final Widget child;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: WidgetStyle(padding: EdgeInsets.all(metrics.floatBarMargin)),
    // The panel is painted beside the controls, not around them: its clip
    // would cut the targets that reach past it for a screen reader.
    child: StackLayout(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ContainerLayout(
            style: WidgetStyle(
              backgroundColor: color,
              borderRadius: borderRadius,
              border: Border.all(color: borderColor, width: borderWidth),
              // Figma draws a blur by its radius, twice the sigma.
              backgroundBlur: ImageBlurFilter(
                sigmaX: metrics.floatBarBlur / 2,
                sigmaY: metrics.floatBarBlur / 2,
                tileMode: TileMode.clamp,
              ),
              clipBehavior: Clip.antiAlias,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        ContainerLayout(
          style: WidgetStyle(padding: EdgeInsets.all(metrics.floatBarPadding)),
          child: child,
        ),
      ],
    ),
  );
}

/// The parts of the floating style, in one row: [play], the [timeline], and
/// the [right] group.
///
/// Internal: no barrel exports this file.
@internal
class VideoFloatControls extends StatelessWidget {
  const new({
    super.key,
    required this.play,
    required this.timeline,
    required this.right,
    required this.metrics,
  });

  // MARK: - Properties

  final StratumVideoPlayerMetrics metrics;
  final Widget play;

  /// The times and the scrubber.
  final Widget timeline;

  /// The volume and settings buttons; null where there is room for neither.
  final Widget? right;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => RowLayout(
    gap: metrics.floatRowGap,
    children: [
      play,
      Expanded(
        child: ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.floatTimelineInset,
            ),
          ),
          child: timeline,
        ),
      ),
      ?right,
    ],
  );
}
