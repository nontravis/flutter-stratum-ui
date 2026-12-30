import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

/// Shows a [StratumSimpleTooltip] beside [child] on a pointer rest, keyboard
/// focus, or a touch, and names [child] for a screen reader.
///
/// ## Accessibility
///
/// - [triggerLabel] is the trigger's screen-reader name, read once; a [text]
///   that differs is read as its description, and one equal to it adds
///   nothing
/// - The first [StratumInkWell] below [child] carries the name on its own
///   node and replaces its own label; a sibling surface keeps its label
///   until the first one leaves, then the next takes the name
/// - Any other child, and a surface that excludes its semantics, gets one
///   merged node named by [triggerLabel]
/// - Labels that merge up into the named node are dropped; a descendant that
///   forms its own semantics node keeps its label
/// - The bubble stays hidden from the screen reader
/// - [shortcut] ends the trigger's description with its key names while the
///   hint visibility shows hints, unless a control below draws the same
///   shortcut's caps itself and reads them
/// - A null or empty [text] shows nothing and adds no semantics
class StratumSimpleTooltipContainer extends StratumStatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.triggerLabel,
    required this.text,
    this.shortcut,
    this.side = StratumOverlaySide.top,
    this.touchTrigger = StratumTouchTrigger.longPress,
    this.controller,
    super.themeMode,
  });

  /// The control the tooltip points at.
  final Widget child;

  /// The trigger's screen-reader name.
  final String triggerLabel;

  /// The hint; null or empty shows nothing.
  final String? text;

  /// The shortcut a scope above declares, drawn after the text as its
  /// resolved keys; null draws none. A tap on the bubble runs nothing.
  final StratumKeyboardShortcut? shortcut;

  /// The preferred side of [child], flipped when it does not fit.
  ///
  /// Defaults to above; the bubble's body sits the theme's `space.xs2` from
  /// [child], and its tail fills that gap.
  final StratumOverlaySide side;

  /// The touch gesture that opens the tooltip.
  final StratumTouchTrigger touchTrigger;

  /// Opens and closes the tooltip from code; null uses one the widget owns.
  final StratumOverlayController? controller;

  @override
  State<StratumSimpleTooltipContainer> createState() =>
      _StratumSimpleTooltipContainerState();
}

class _StratumSimpleTooltipContainerState
    extends State<StratumSimpleTooltipContainer> {
  StratumOverlayController? _ownedController;

  StratumOverlayController get _controller =>
      widget.controller ?? (_ownedController ??= StratumOverlayController());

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
    return StratumSimpleTooltip(
      text: widget.text,
      shortcut: widget.shortcut,
      tailSide: tailSideToward(side),
      tailOffset: arrowOffset,
      themeMode: widget.themeMode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final shortcut = widget.shortcut;
    final hint = ShortcutHint.of(
      context,
      shortcut,
      componentDisabled: false,
      ownAction: null,
      registersWithTrigger: false,
    );
    final isEnabled = text != null && text.isNotEmpty;
    return TooltipTrigger(
      controller: _controller,
      side: widget.side,
      gap: context.theme.space.xs2 - simpleTooltipTailHeight,
      triggerLabel: widget.triggerLabel,
      description: text,
      shortcutId: shortcut?.id,
      keyPhrase: hint.keyPhrase,
      isEnabled: isEnabled,
      touchTrigger: widget.touchTrigger,
      interactive: false,
      overlayBuilder: _buildBubble,
      child: PressSurface.longPress(
        isPressable:
            isEnabled && widget.touchTrigger == StratumTouchTrigger.longPress,
        child: widget.child,
      ),
    );
  }
}
