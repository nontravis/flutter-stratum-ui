import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_region_name.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_trigger.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

/// Opens a [StratumPopover] beside [child] on a tap, a click, or Enter or
/// Space, and names [child] for a screen reader.
///
/// ## Accessibility
///
/// - [triggerLabel] is the trigger's screen-reader name, and the trigger reads
///   as expanded while the popover is open
/// - The open popover reads as a region named by the popover's title, or by
///   [triggerLabel] when it has none or draws none, as the compact look
/// - A tap, a click, Enter, or Space opens the popover and moves focus to its
///   first control, or to the popover itself when it holds none; a pointer
///   resting on [child] opens nothing
/// - A tall popover opens at its top: with its first control out of view, focus
///   starts on the popover itself on Android and iOS, and on its scroll on web
///   and desktop
/// - The popover shrinks to the safe-area width less 8 px on each side, and a
///   tall popover stops 8 px short of the safe-area edge and scrolls its
///   content, the buttons staying in place
/// - While [disabled] is true a press leaves the popover closed
class StratumPopoverContainer extends StratumStatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.triggerLabel,
    required this.popover,
    this.side = StratumOverlaySide.bottom,
    this.touchTrigger = StratumTouchTrigger.tap,
    this.controller,
    super.disabled,
    super.themeMode,
  });

  /// The control the popover points at.
  final Widget child;

  /// The trigger's screen-reader name.
  final String triggerLabel;

  /// The popover's content; the container sets its theme mode when it has
  /// none of its own.
  ///
  /// The container draws the tail, so the popover leaves `tailSide` and
  /// `tailOffset` unset; a debug build asserts on either.
  final StratumPopover popover;

  /// The preferred side of [child], flipped when it does not fit.
  ///
  /// Defaults to below; the popover's body sits the theme's `space.sm` from
  /// [child], and its tail fills that gap.
  final StratumOverlaySide side;

  /// The touch gesture that opens the popover.
  final StratumTouchTrigger touchTrigger;

  /// Opens and closes the popover from code; null uses one the widget owns.
  final StratumOverlayController? controller;

  @override
  State<StratumPopoverContainer> createState() =>
      _StratumPopoverContainerState();
}

class _StratumPopoverContainerState extends State<StratumPopoverContainer> {
  Widget _buildPopover(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) {
    final popover = widget.popover;
    return PopoverRegionName(
      isNamingRegion: true,
      child: StratumPopover(
        title: popover.title,
        description: popover.description,
        image: popover.image,
        link: popover.link,
        content: popover.content,
        primaryLabel: popover.primaryLabel,
        secondaryLabel: popover.secondaryLabel,
        tertiaryLabel: popover.tertiaryLabel,
        negativeLabel: popover.negativeLabel,
        tailSide: tailSideToward(side),
        tailOffset: arrowOffset,
        type: popover.type,
        primaryClosesPopover: popover.primaryClosesPopover,
        secondaryClosesPopover: popover.secondaryClosesPopover,
        tertiaryClosesPopover: popover.tertiaryClosesPopover,
        negativeClosesPopover: popover.negativeClosesPopover,
        reverse: popover.reverse,
        customWidth: popover.customWidth,
        themeMode: popover.themeMode ?? widget.themeMode,
        onPrimaryPressed: popover.onPrimaryPressed,
        onSecondaryPressed: popover.onSecondaryPressed,
        onTertiaryPressed: popover.onTertiaryPressed,
        onNegativePressed: popover.onNegativePressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.popover.tailSide == null && widget.popover.tailOffset == 0.5,
      'StratumPopoverContainer draws the tail itself: leave tailSide and '
      'tailOffset of its popover unset.',
    );
    final popover = widget.popover;
    return PopoverTrigger(
      controller: widget.controller,
      side: widget.side,
      gap: context.theme.space.sm - popoverTailHeight,
      title: popover.type == StratumPopoverType.compact ? null : popover.title,
      triggerLabel: widget.triggerLabel,
      touchTrigger: widget.touchTrigger,
      disabled: widget.disabled,
      popoverBuilder: _buildPopover,
      child: widget.child,
    );
  }
}
