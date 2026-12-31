import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

/// Shows a [StratumRichTooltip] beside [child] on a pointer rest, keyboard
/// focus, or a touch, and names [child] for a screen reader.
///
/// ## Accessibility
///
/// - [triggerLabel] is the trigger's screen-reader name, read once; with no
///   action, the tooltip's title and description read as its description
/// - A preview that opens counts as an action in every line here, except that
///   a press on it leaves the tooltip open
/// - While a route covers a tooltip with such a preview, such as the media
///   viewer, nothing closes it; a callback that leaves the page closes it by
///   [controller] first
/// - With an action, the tooltip stays open while the pointer or focus is on
///   the trigger or the bubble, and a touch opens it with no timeout: an
///   outside tap, an action, or back closes it
/// - With an action, the trigger reads as expanded while the tooltip is open,
///   and Tab moves from the trigger through the actions; Tab past the last
///   one closes the tooltip and moves on to the element after the trigger,
///   and Escape closes it and returns focus to the trigger
/// - With an action, a back press while the tooltip is open closes the tooltip
///   first and leaves the route; the next back pops it. A pressed action
///   closes the tooltip, then runs its handler, so a handler that pops the
///   route pops it at once
/// - With an action, the bubble reads as a region named by the tooltip's
///   title, or by [triggerLabel] when it has none
/// - With no action, the bubble stays hidden from the screen reader and takes
///   no Tab stop
/// - The tooltip's shortcut ends the trigger's description with its key names
///   while the hint visibility shows hints, unless a control below draws the
///   same shortcut's caps itself and reads them; a tooltip holding only a
///   shortcut opens nothing while the hint visibility hides it
class StratumRichTooltipContainer extends StratumStatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.triggerLabel,
    required this.tooltip,
    this.side = StratumOverlaySide.top,
    this.touchTrigger = StratumTouchTrigger.longPress,
    this.controller,
    super.themeMode,
  });

  /// The control the tooltip points at.
  final Widget child;

  /// The trigger's screen-reader name.
  final String triggerLabel;

  /// The bubble's content; the container sets its tail and, when it has none
  /// of its own, its theme mode.
  final StratumRichTooltip tooltip;

  /// The preferred side of [child], flipped when it does not fit.
  ///
  /// Defaults to above; the bubble's body sits the theme's `space.sm` from
  /// [child], and its tail fills that gap.
  final StratumOverlaySide side;

  /// The touch gesture that opens the tooltip.
  final StratumTouchTrigger touchTrigger;

  /// Opens and closes the tooltip from code; null uses one the widget owns.
  final StratumOverlayController? controller;

  @override
  State<StratumRichTooltipContainer> createState() =>
      _StratumRichTooltipContainerState();
}

bool _isShown(String? text) => text != null && text.isNotEmpty;

class _StratumRichTooltipContainerState
    extends State<StratumRichTooltipContainer> {
  StratumOverlayController? _ownedController;

  StratumOverlayController get _controller =>
      widget.controller ?? (_ownedController ??= StratumOverlayController());

  bool _hasContent(ShortcutHint hint) {
    final tooltip = widget.tooltip;
    return _isShown(tooltip.title) ||
        _isShown(tooltip.description) ||
        tooltip.image != null ||
        hint.capsKeys != null ||
        tooltip.holdsControls;
  }

  /// The words a hint with no control shows, which the trigger reads as its
  /// description; null when it shows none. A title the trigger's name already
  /// holds is left out, so it reads once.
  String? get _hintText {
    final tooltip = widget.tooltip;
    final words = [
      if (_isShown(tooltip.title) && tooltip.title != widget.triggerLabel)
        tooltip.title!,
      if (_isShown(tooltip.description)) tooltip.description!,
    ];
    return words.isEmpty ? null : words.join('\n');
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  Widget _buildBubble(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) {
    final tooltip = widget.tooltip;
    return StratumRichTooltip(
      title: tooltip.title,
      description: tooltip.description,
      image: tooltip.image,
      shortcut: tooltip.shortcut,
      primaryActionLabel: tooltip.primaryActionLabel,
      secondaryActionLabel: tooltip.secondaryActionLabel,
      tailSide: tailSideToward(side),
      tailOffset: arrowOffset,
      customWidth: tooltip.customWidth,
      themeMode: tooltip.themeMode ?? widget.themeMode,
      onPrimaryPressed: tooltip.onPrimaryPressed,
      onSecondaryPressed: tooltip.onSecondaryPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.tooltip.tailSide == null && widget.tooltip.tailOffset == 0.5,
      'StratumRichTooltipContainer draws the tail itself: leave tailSide and '
      'tailOffset of its tooltip unset.',
    );
    final holdsControls = widget.tooltip.holdsControls;
    final shortcut = widget.tooltip.shortcut;
    final hint = ShortcutHint.of(
      context,
      shortcut,
      componentDisabled: false,
      ownAction: null,
      registersWithTrigger: false,
    );
    final isEnabled = _hasContent(hint);
    return TooltipTrigger(
      controller: _controller,
      side: widget.side,
      gap: context.theme.space.sm - richTooltipTailHeight,
      triggerLabel: widget.triggerLabel,
      description: holdsControls ? null : _hintText,
      shortcutId: shortcut?.id,
      keyPhrase: hint.keyPhrase,
      isEnabled: isEnabled,
      touchTrigger: widget.touchTrigger,
      interactive: holdsControls,
      staysOpenUnderRoute: widget.tooltip.image?.opensViewer ?? false,
      overlayBuilder: _buildBubble,
      child: PressSurface.longPress(
        isPressable:
            isEnabled && widget.touchTrigger == StratumTouchTrigger.longPress,
        child: widget.child,
      ),
    );
  }
}
