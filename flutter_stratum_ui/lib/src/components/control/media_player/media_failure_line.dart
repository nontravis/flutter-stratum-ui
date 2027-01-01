import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:meta/meta.dart';

/// The failure a player shows for [value]; null while the clip has not failed.
/// A failed value that names none can not be tried again.
@internal
MediaPlaybackFailure? mediaFailureOf(MediaPlaybackValue value) =>
    value.phase == MediaPlaybackPhase.failed
    ? value.failure ?? const MediaPlaybackFailure(canRetry: false)
    : null;

/// The least width of a message beside the warning mark.
const double _kLeastMessageWidth = 48;

/// What a failed media player shows in place of its controls: the message and,
/// where a new try can help, a button with the Retry word, which goes under the
/// message where both do not fit one line; else a warning mark, then the
/// message.
///
/// Internal: no barrel exports this file.
@internal
class MediaFailureLine extends StatelessWidget {
  const new({
    super.key,
    required this.message,
    required this.messageStyle,
    required this.retryLabel,
    required this.gap,
    this.messageStartGap,
    this.spreads = false,
    required this.size,
    required this.onRetry,
  });

  // MARK: - Properties

  final String message;

  /// The style of the message; its color also paints the warning mark.
  final TextStyle messageStyle;

  final String retryLabel;

  /// Loads the clip again; null where that can not help.
  final Future<void> Function()? onRetry;

  /// The step of the player's buttons, which keeps its drawn height.
  final WidgetSize size;

  final double gap;

  /// The space before the message; null keeps `space.2xs` beside Retry, and
  /// [gap] after the warning mark.
  final double? messageStartGap;

  /// Whether Retry stands at the end of the line, and not beside the message.
  final bool spreads;

  // MARK: - Public Methods

  /// The height this line draws in [width], for a parent that asks before the
  /// line is laid out.
  static double heightFor(
    BuildContext context, {
    required double width,
    required String message,
    required TextStyle messageStyle,
    required String? retryLabel,
    required WidgetSize size,
    required double gap,
  }) {
    double messageHeight(double maxWidth) => measureMediaText(
      context,
      message,
      messageStyle,
      maxWidth: maxWidth,
    ).height;

    if (retryLabel == null) {
      final side = StratumIconButtonMetrics.of(size).side;
      return math.max(side, messageHeight(width - side - gap));
    }
    final space = StratumTheme.of(context).space;
    final button = StratumButtonMetrics.of(size);
    final sides = 2 * (button.labelPadding + _sidePadding(space, size));
    // The button wraps a label wider than the line.
    final label = _labelSize(
      context,
      retryLabel,
      size,
      maxWidth: width - sides,
    );
    final buttonWidth = label.width + sides;
    final buttonHeight = math.max(
      button.height,
      label.height + 2 * _verticalPadding(space, size),
    );
    final text = measureMediaText(context, message, messageStyle);
    return space.xs2 + text.width + space.xs2 + buttonWidth <= width
        ? math.max(text.height, buttonHeight)
        : messageHeight(width - space.xs2) + space.xs2 + buttonHeight;
  }

  /// The width under which the line has no room beside other parts: that of
  /// its button on one line, or of its mark and a short message.
  static double leastWidthFor(
    BuildContext context, {
    required String? retryLabel,
    required WidgetSize size,
  }) {
    if (retryLabel == null) {
      return StratumIconButtonMetrics.of(size).side + _kLeastMessageWidth;
    }
    final space = StratumTheme.of(context).space;
    return _labelSize(context, retryLabel, size).width +
        2 *
            (StratumButtonMetrics.of(size).labelPadding +
                _sidePadding(space, size));
  }

  static Size _labelSize(
    BuildContext context,
    String label,
    WidgetSize size, {
    double maxWidth = double.infinity,
  }) => measureMediaText(
    context,
    label,
    StratumTextStyle.body
        .size(StratumButtonMetrics.of(size).labelSize.value)
        .semiBold
        .build(context),
    maxWidth: maxWidth,
  );

  /// The side padding the button takes at [size].
  static double _sidePadding(StratumSpaceTokens space, WidgetSize size) =>
      switch (size) {
        WidgetSize.large => space.md,
        WidgetSize.medium => space.sm,
        WidgetSize.tiny || WidgetSize.extraTiny => space.xs3,
        _ => space.xs,
      };

  /// The padding the button takes above and below its label at [size].
  static double _verticalPadding(StratumSpaceTokens space, WidgetSize size) =>
      switch (size) {
        WidgetSize.large => space.sm,
        WidgetSize.tiny || WidgetSize.extraTiny => space.xs4,
        _ => space.xs2,
      };

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    // The message before Retry, which stands higher where its target reaches
    // past a message that it shares a line with, or stands under.
    // Android reads the failure from the live region of the player.
    final text = Semantics(
      container: true,
      sortKey: const OrdinalSortKey(0),
      child: ExcludeSemantics(
        excluding: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
        child: OwnTextLines(child: Text(message, style: messageStyle)),
      ),
    );
    if (retry == null) {
      final metrics = StratumIconButtonMetrics.of(size);
      final line = RowLayout(
        gap: messageStartGap ?? gap,
        children: [
          ContainerLayout(
            style: WidgetStyle(
              width: metrics.side,
              height: metrics.side,
              alignment: Alignment.center,
            ),
            child: Icon(
              PhosphorIconsFill.warningCircle,
              size: metrics.glyphSide,
              color: messageStyle.color,
            ),
          ),
          Expanded(child: text),
        ],
      );
      final node = ButtonFocusNode.maybeOf(context);
      // With no button, the line holds the node, so the focus stays in the
      // player.
      return node == null
          ? line
          : Focus(
              focusNode: node,
              skipTraversal: true,
              includeSemantics: false,
              child: line,
            );
    }
    final space = StratumTheme.of(context).space.xs2;
    // The box keeps its drawn height, and the hit area still grows.
    return TapTargetRoom(
      explicitChildNodes: true,
      child: ButtonBarScope(
        tapTargetSize: TapTargetSize.hitOnly,
        child: WrapLayout(
          alignment: spreads ? WrapAlignment.spaceBetween : WrapAlignment.start,
          gap: space,
          runAlignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ContainerLayout(
              style: WidgetStyle(
                padding: EdgeInsetsDirectional.only(
                  start: messageStartGap ?? space,
                ),
              ),
              child: text,
            ),
            TapTargetRoom(
              properties: const SemanticsProperties(sortKey: OrdinalSortKey(1)),
              child: StratumButton(
                label: retryLabel,
                size: size,
                onPressed: () => unawaited(retry()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
