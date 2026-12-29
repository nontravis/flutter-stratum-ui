import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// Where the gradient leaves clear, and where it is whole at the large and the
/// small step, as shares of the bar's height in Figma.
const double _kShadeStart = 0.131;
const double _kLargeShadeEnd = 0.374;
const double _kSmallShadeEnd = 0.433;

/// The controls of the faded style: the scrubber above the buttons, on a
/// gradient that is [color] from the scrubber's row down at the latest, and
/// fades out above it. A press above the parts goes through to the picture; one between them
/// does not.
///
/// Internal: no barrel exports this file.
@internal
class VideoFadedBar extends StatelessWidget {
  const new({
    super.key,
    required this.child,
    required this.color,
    required this.metrics,
  });

  // MARK: - Properties

  final StratumVideoPlayerMetrics metrics;

  /// The color at the foot of the gradient.
  final Color color;

  /// The controls, or what stands in for them.
  final Widget child;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => StackLayout(
    fit: StackFit.passthrough,
    children: [
      Positioned.fill(
        child: IgnorePointer(
          // One box, so no edge shows where the fade ends.
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Never below the top of the controls, however tall the bar.
              final end = math.min(
                metrics.step == WidgetSize.large
                    ? _kLargeShadeEnd
                    : _kSmallShadeEnd,
                math.min(
                  1.0,
                  metrics.fadedBarPadding.top / constraints.maxHeight,
                ),
              );
              return ContainerLayout(
                style: WidgetStyle(
                  backgroundGradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color.withValues(alpha: 0), color, color],
                    stops: [math.min(_kShadeStart, end), end, 1],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsets.only(top: metrics.fadedBarPadding.top),
        ),
        // A press between the parts is the bar's, not the picture's.
        child: Listener(
          behavior: HitTestBehavior.opaque,
          child: ContainerLayout(
            style: WidgetStyle(
              padding: metrics.fadedBarPadding.copyWith(top: 0),
            ),
            child: child,
          ),
        ),
      ),
    ],
  );
}

/// The parts of the faded style: the [scrubber] on a row of its own, and under
/// it [play] with the times at the start and the [right] group at the end.
///
/// Internal: no barrel exports this file.
@internal
class VideoFadedControls extends StatelessWidget {
  const new({
    super.key,
    required this.play,
    required this.scrubber,
    required this.past,
    required this.separator,
    required this.total,
    required this.right,
    required this.metrics,
  });

  // MARK: - Properties

  final StratumVideoPlayerMetrics metrics;
  final Widget play;
  final Widget scrubber;

  /// The past time; null where there is no room for it.
  final Widget? past;

  /// The mark before [total], and the length; null where no length shows.
  final Widget? separator;
  final Widget? total;

  /// The volume and settings buttons; null where there is room for neither.
  final Widget? right;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final space = StratumTheme.of(context).space;
    final isLarge = metrics.step == WidgetSize.large;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: metrics.controlsGap ?? (isLarge ? space.sm : space.xs2),
      children: [
        ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsets.symmetric(
              horizontal:
                  metrics.fadedTimelineInset ?? (isLarge ? space.md : space.xs),
            ),
          ),
          child: scrubber,
        ),
        RowLayout(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RowLayout(
              mainAxisSize: MainAxisSize.min,
              gap: metrics.leftControlsGap,
              children: [
                play,
                if (past case final past?)
                  RowLayout(
                    mainAxisSize: MainAxisSize.min,
                    gap: metrics.timeGap,
                    children: [past, ?separator, ?total],
                  ),
              ],
            ),
            ?right,
          ],
        ),
      ],
    );
  }
}
