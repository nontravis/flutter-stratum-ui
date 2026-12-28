import 'package:flutter/rendering.dart'
    show OrdinalSortKey, SemanticsProperties;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:meta/meta.dart';

/// The wide layout of a floated audio player, one row: the cover and the
/// title, then back, play, and next, the scrubber with its times, and the
/// volume, then close. After a failure, the failure line stands between back
/// and next, and the scrubber and the volume are gone. Where [isStacked], the
/// scrubber, or the failure line, takes a second line.
///
/// Tab goes through them in the order they are drawn.
///
/// Internal: no barrel exports this file.
@internal
class FloatedAudioPlayerDesktop extends StatelessWidget {
  const new({
    super.key,
    required this.minHeight,
    required this.titleInset,
    required this.titleWidth,
    required this.sectionGap,
    required this.controlsGap,
    required this.navigationGap,
    required this.volumeGap,
    required this.endPadding,
    required this.isStacked,
    required this.stackedPadding,
    required this.stackedGap,
    required this.coverSide,
    required this.cover,
    required this.title,
    required this.back,
    required this.play,
    required this.next,
    required this.timeline,
    required this.volumeButton,
    required this.volumeTrack,
    required this.close,
    required this.failure,
  });

  // MARK: - Properties

  final double minHeight;

  /// The space before the title.
  final double titleInset;

  final double titleWidth;

  /// The space between the title, the controls, and close.
  final double sectionGap;

  /// The space between back and next, the scrubber, and the volume.
  final double controlsGap;

  final double navigationGap;

  /// The space between the volume button and its track.
  final double volumeGap;

  final double endPadding;

  final bool isStacked;

  /// The space over and under the two lines.
  final double stackedPadding;

  /// The space between the two lines.
  final double stackedGap;

  final double coverSide;

  /// Takes the height of the bar.
  final Widget? cover;
  final Widget? title;
  final Widget? back;

  /// Null after a failure, as are [timeline] and the volume.
  final Widget? play;

  final Widget? next;
  final Widget? timeline;
  final Widget? volumeButton;
  final Widget? volumeTrack;
  final Widget? close;
  final Widget? failure;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final cover = this.cover;
    final hasHead = cover != null || title != null;
    final padding = EdgeInsetsDirectional.only(
      start: hasHead ? 0 : endPadding,
      end: endPadding,
    );
    final head = !hasHead
        ? null
        : RowLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Holds the place of the cover, which is as high as the bar.
              if (cover != null) SizedBox.square(dimension: coverSide),
              if (title case final title?)
                ContainerLayout(
                  style: WidgetStyle(
                    width: titleWidth + titleInset,
                    // A title that is not drawn leaves the space before it
                    // to the box a screen reader finds it in.
                    padding: EdgeInsetsDirectional.only(
                      start: titleWidth > 0 ? titleInset : 0,
                    ),
                  ),
                  child: title,
                ),
            ],
          );
    final closeButton = switch (close) {
      final close? => _ordered(7, close),
      null => null,
    };
    final bar = ContainerLayout(
      style: WidgetStyle(
        minHeight: minHeight,
        padding: isStacked
            ? padding.add(EdgeInsets.symmetric(vertical: stackedPadding))
            : padding,
      ),
      child: isStacked
          ? _buildStacked(head, closeButton)
          : RowLayout(
              gap: sectionGap,
              children: [
                ?head,
                Expanded(child: _buildControls()),
                ?closeButton,
              ],
            ),
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: cover == null
          ? bar
          : Stack(
              fit: StackFit.passthrough,
              children: [
                bar,
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: coverSide,
                  child: cover,
                ),
              ],
            ),
    );
  }

  Widget _buildStacked(Widget? head, Widget? closeButton) {
    final failure = this.failure;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: stackedGap,
      children: [
        RowLayout(
          children: [
            ?head,
            const Expanded(child: SizedBox.shrink()),
            _buildNavigation(),
            ?closeButton,
          ],
        ),
        ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsetsDirectional.only(
              start: head == null ? 0 : endPadding,
            ),
          ),
          // Under close, so after it in the Tab order; Retry takes play's.
          child: failure != null
              ? _ordered(2, failure)
              : _ordered(8, timeline!),
        ),
      ],
    );
  }

  Widget _buildNavigation() => RowLayout(
    mainAxisSize: MainAxisSize.min,
    gap: navigationGap,
    children: [
      if (back case final back?) _ordered(1, back),
      if (play case final play?) _ordered(2, play),
      if (next case final next?) _ordered(3, next),
    ],
  );

  Widget _buildControls() {
    final failure = this.failure;
    if (failure != null) {
      return RowLayout(
        gap: navigationGap,
        children: [
          if (back case final back?) _ordered(1, back),
          Flexible(child: _ordered(2, failure)),
          if (next case final next?) _ordered(3, next),
        ],
      );
    }
    return RowLayout(
      gap: controlsGap,
      children: [
        _buildNavigation(),
        Expanded(child: _ordered(4, timeline!)),
        if (volumeButton case final button?)
          RowLayout(
            mainAxisSize: MainAxisSize.min,
            gap: volumeGap,
            children: [
              _ordered(5, button),
              if (volumeTrack case final track?) _ordered(6, track),
            ],
          ),
      ],
    );
  }

  // MARK: - Private Methods

  /// Tab and a screen reader take the parts in this order, also where a part
  /// stands higher than one before it.
  static Widget _ordered(double order, Widget child) => FocusTraversalOrder(
    order: NumericFocusOrder(order),
    child: SliderNodeRoom(
      properties: SemanticsProperties(sortKey: OrdinalSortKey(order)),
      child: child,
    ),
  );
}
