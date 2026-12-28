import 'package:flutter/rendering.dart'
    show OrdinalSortKey, SemanticsProperties;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:meta/meta.dart';

/// The narrow layout of a floated audio player: the title with back, next,
/// play, and close, over the scrubber with its times. It draws no cover and
/// no volume. After a failure the failure line takes the scrubber's place.
///
/// Tab goes through them in the order they are drawn; Retry takes play's.
///
/// Internal: no barrel exports this file.
@internal
class FloatedAudioPlayerMobile extends StatelessWidget {
  const new({
    super.key,
    required this.padding,
    required this.rowGap,
    required this.navigationGap,
    required this.title,
    required this.back,
    required this.play,
    required this.next,
    required this.timeline,
    required this.close,
    required this.failure,
  });

  // MARK: - Properties

  final EdgeInsetsGeometry padding;

  /// The space between the title's row and the scrubber's.
  final double rowGap;

  /// The space between the back and next pair and play.
  final double navigationGap;

  final Widget? title;
  final Widget? back;

  /// Null after a failure, as is [timeline].
  final Widget? play;

  final Widget? next;
  final Widget? timeline;
  final Widget? close;
  final Widget? failure;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final back = this.back;
    final next = this.next;
    final play = this.play;
    final hasRow =
        title != null || back != null || play != null || close != null;
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: ContainerLayout(
        style: WidgetStyle(padding: padding),
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: rowGap,
          children: [
            if (hasRow)
              RowLayout(
                children: [
                  Expanded(child: title ?? const SizedBox.shrink()),
                  RowLayout(
                    mainAxisSize: MainAxisSize.min,
                    gap: navigationGap,
                    children: [
                      if (back != null && next != null)
                        RowLayout(
                          mainAxisSize: MainAxisSize.min,
                          children: [_ordered(1, back), _ordered(2, next)],
                        ),
                      if (play != null) _ordered(3, play),
                    ],
                  ),
                  if (close case final close?) _ordered(4, close),
                ],
              ),
            if (failure case final failure?)
              _ordered(3, failure)
            else
              _ordered(5, timeline!),
          ],
        ),
      ),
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
