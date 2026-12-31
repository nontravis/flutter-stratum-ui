import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart'
    show placeOriginFirst;
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/enclosing_routes.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_back_guard.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_tap_group.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/stratum_popover_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';

/// Marks [child] as a control that a popover's opening focus passes over, such
/// as a destructive action, unless it is the popover's only control.
///
/// Tab order and reading order stay as drawn.
@internal
class OpeningFocusSkip extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  /// Whether an [OpeningFocusSkip] sits above [node]'s widget.
  static bool isAbove(FocusNode node) =>
      node.context?.findAncestorWidgetOfExactType<OpeningFocusSkip>() != null;

  @override
  Widget build(BuildContext context) => child;
}

/// The primary scroll controller of a popover, which stores no offset, so each
/// opening starts at the top.
///
/// The type tells it from the controller of the page the popover sits on.
@internal
class PopoverScrollController extends ScrollController {
  new() : super(keepScrollOffset: false);

  /// Called at each opening of the popover, once its first control was asked to
  /// take focus; set by the content that may move that focus.
  VoidCallback? onOpened;
}

/// Opens a popover beside [child] on a tap, a click, or Enter or Space, and
/// moves focus into it: to its first control, unless its content moves the
/// opening focus, as a tall popover does to open at its top.
///
/// A pointer resting on [child] opens nothing. On touch, [touchTrigger] picks
/// the tap or the long-press; a click, Enter, and Space always open it. A
/// second press closes it. The popover reads as a region named by [title], else
/// by [triggerLabel], and the trigger reads [triggerLabel] with whether it is
/// expanded.
///
/// Opening it closes the open tooltips and every popover it does not sit
/// inside; a popover opened from a control inside another one leaves that one
/// open. While a route covers it, no press there and no overlay opened above
/// that route closes it.
///
/// An outside tap, Escape, or [StratumPopoverScope.close] closes it, and focus
/// that sat inside returns to the trigger. Focus is never trapped: Tab past the
/// last control closes it and moves on to the element after the trigger, and
/// Shift+Tab before the first control returns to the trigger, the popover
/// staying open.
///
/// The popover has a primary scroll controller of its own, so a page key
/// pressed in it moves its scroll and never the page's.
@internal
class PopoverTrigger extends StatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.popoverBuilder,
    required this.side,
    this.gap = 0,
    this.touchTrigger = StratumTouchTrigger.tap,
    this.controller,
    this.title,
    required this.triggerLabel,
    this.disabled = false,
  });

  /// The control the popover points at.
  final Widget child;

  /// Builds the popover content, given the side of [child] it opened on and
  /// where its tail sits along the edge facing [child].
  final OverlayChildBuilder popoverBuilder;

  /// The preferred side of [child].
  final StratumOverlaySide side;

  /// The distance between [child] and the popover.
  final double gap;

  /// The touch gesture that opens the popover.
  final StratumTouchTrigger touchTrigger;

  /// Opens and closes the popover from code; null uses one the widget owns.
  final StratumOverlayController? controller;

  /// The popover's name for a screen reader; null or empty reads
  /// [triggerLabel].
  final String? title;

  /// The trigger's screen-reader name.
  final String triggerLabel;

  /// Whether a press leaves the popover closed, set by the container and never
  /// read from [child]; an open popover closes when it turns true. The
  /// controller still opens it from code.
  final bool disabled;

  @override
  State<PopoverTrigger> createState() => _PopoverTriggerState();
}

class _PopoverTriggerState extends State<PopoverTrigger> {
  StratumOverlayController? _ownedController;
  final TriggerClaim _claim = TriggerClaim();
  final FocusNode _triggerNode = FocusNode(
    debugLabel: 'PopoverTrigger trigger',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusNode _popoverNode = FocusNode(
    debugLabel: 'PopoverTrigger popover',
    skipTraversal: true,
  );
  final PopoverScrollController _scrollController = PopoverScrollController();
  final Object _tapGroup = Object();
  FocusNode? _returnFocus;
  late final OverlayBackGuard _backGuard = OverlayBackGuard(
    controller: _controller,
    onBack: _close,
  );
  bool _wasOpen = false;
  bool _isListeningForKeys = false;
  List<ModalRoute<Object?>> _routes = const [];

  /// The activation key pressed while focus sat in the trigger, whose release
  /// toggles the popover; null while none is down.
  PhysicalKeyboardKey? _activationKey;

  StratumOverlayController get _controller =>
      widget.controller ?? (_ownedController ??= StratumOverlayController());

  @override
  void initState() {
    super.initState();
    _wasOpen = _controller.isOpen;
    _backGuard.isBlocking = _wasOpen;
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _backGuard.attach(context);
    _routes = enclosingRoutesOf(context);
  }

  @override
  void didUpdateWidget(PopoverTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final old = oldWidget.controller ?? _ownedController;
      old?.removeListener(_onControllerChanged);
      _controller.addListener(_onControllerChanged);
      _backGuard.controller = _controller;
      _wasOpen = _controller.isOpen;
      _backGuard.isBlocking = _wasOpen;
    }
    if (widget.disabled && _controller.isOpen) {
      // The build may be running, so the overlay closes after it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.disabled) _controller.close();
      });
    }
  }

  @override
  void dispose() {
    if (_isListeningForKeys) {
      FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    }
    _controller.removeListener(_onControllerChanged);
    _backGuard.dispose();
    _ownedController?.dispose();
    _claim.dispose();
    _triggerNode.dispose();
    _popoverNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final isOpen = _controller.isOpen;
    _backGuard.isBlocking = isOpen;
    if (isOpen == _wasOpen) return;
    _wasOpen = isOpen;
    if (isOpen) {
      _returnFocus = _focusedInTrigger();
      // A popover opened again while it fades out is still built.
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
      _moveFocusIn();
    } else {
      _restoreFocus();
      _returnFocus = null;
    }
  }

  /// The focused node when it sits in the trigger, outside the popover.
  FocusNode? _focusedInTrigger() {
    final primary = FocusManager.instance.primaryFocus;
    final isInTrigger =
        primary != null &&
        primary.ancestors.contains(_triggerNode) &&
        !_isInPopover(primary);
    return isInTrigger ? primary : null;
  }

  bool _isInPopover(FocusNode? node) => isFocusWithin(node, _popoverNode);

  /// The node focus returns to: the one that held it before the popover took
  /// it, else the trigger's first focusable node.
  FocusNode? get _focusTarget {
    final left = _returnFocus;
    if (left != null && left.context != null) return left;
    return firstFocusableOutside(_triggerNode, _popoverNode);
  }

  /// Puts focus back on the trigger when it sits in the popover about to go,
  /// whichever way the popover closed.
  void _restoreFocus() {
    if (_isInPopover(FocusManager.instance.primaryFocus)) {
      _focusTarget?.requestFocus();
    }
  }

  /// Moves focus to the popover's first control outside an [OpeningFocusSkip],
  /// else to its first control, else to the popover itself, once the popover
  /// has been laid out. Nothing scrolls: a tall popover opens at its top and,
  /// later in the same frame, asks for another node when that control does not
  /// show there.
  void _moveFocusIn() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.isOpen || _popoverNode.context == null) {
        return;
      }
      final stops = _stops;
      final stop =
          stops.where((stop) => !OpeningFocusSkip.isAbove(stop)).firstOrNull ??
          stops.firstOrNull;
      (stop ?? _popoverNode).requestFocus();
      _scrollController.onOpened?.call();
    });
  }

  /// Opens or closes the popover. It ends the Enter or Space press it
  /// overlaps, so that key's release toggles nothing a second time.
  void _toggle() {
    _activationKey = null;
    if (widget.disabled) return;
    _controller.isOpen ? _controller.close() : _controller.open();
  }

  /// Follows keys only while focus sits in the trigger or its popover, since a
  /// tap surface below handles Enter and Space itself, before a handler on the
  /// trigger's own focus node could see them.
  void _onFocusChange(bool hasFocus) {
    if (hasFocus == _isListeningForKeys) return;
    _isListeningForKeys = hasFocus;
    _activationKey = null;
    if (hasFocus) {
      FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    } else {
      FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    }
  }

  /// Toggles on the release of Enter or Space pressed in the trigger, as the
  /// trigger's own control completes its press, so focus moves into the
  /// popover only after that control ran its action. A chord with a modifier
  /// arms nothing. Every key passes on.
  KeyEventResult _onKey(KeyEvent event) {
    if (event.physicalKey == _activationKey) {
      if (event is KeyUpEvent) {
        _activationKey = null;
        if (!event.synthesized) _toggle();
      }
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final isActivation =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space;
    final keyboard = HardwareKeyboard.instance;
    final isChord =
        keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
    final isPressInTrigger =
        event is KeyDownEvent &&
        !event.synthesized &&
        isActivation &&
        !isChord &&
        !_isInPopover(FocusManager.instance.primaryFocus);
    if (isPressInTrigger) _activationKey = event.physicalKey;
    return KeyEventResult.ignored;
  }

  /// Keeps Tab and Shift+Tab moving through the popover's controls in reading
  /// order while it is open, and out of it past either end.
  KeyEventResult _onTab(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final primary = FocusManager.instance.primaryFocus;
    if (!_controller.isOpen ||
        primary == null ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.tab ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final isBackward = keyboard.isShiftPressed;
    if (_isInPopover(primary)) {
      placeOriginFirst(primary, () {
        _moveFrom(primary, isBackward: isBackward);
        return true;
      }, forward: !isBackward);
    } else if (isBackward) {
      _leave(primary, isForward: false);
    } else {
      _returnFocus = primary;
      final first = _stops.firstOrNull;
      first == null ? _popoverNode.requestFocus() : _focusStop(first);
    }
    return KeyEventResult.handled;
  }

  /// The popover's Tab stops in reading order.
  List<FocusNode> get _stops =>
      focusStopsInReadingOrder(_popoverNode, Directionality.of(context));

  /// Moves focus from [node], inside the popover, to the control beside it, or
  /// out of the popover past either end.
  void _moveFrom(FocusNode node, {required bool isBackward}) {
    if (!mounted || !_controller.isOpen) return;
    final stops = _stops;
    final index = stops.indexOf(node);
    if (isBackward) {
      index > 0 ? _focusStop(stops[index - 1]) : _focusTarget?.requestFocus();
    } else if (index < 0 && stops.isNotEmpty) {
      _focusStop(stops.first);
    } else if (index >= 0 && index < stops.length - 1) {
      _focusStop(stops[index + 1]);
    } else {
      final target = _focusTarget;
      target?.requestFocus();
      _leave(target, isForward: true);
    }
  }

  /// Moves focus onto [stop] and reveals it inside a scrolling popover.
  void _focusStop(FocusNode stop) {
    stop.requestFocus();
    revealInViewports(stop);
  }

  /// Closes the popover and moves focus on from the trigger's [node], to the
  /// element after it or, when not [isForward], the one before it.
  void _leave(FocusNode? node, {required bool isForward}) {
    _controller.close();
    if (node != null) moveFocusAfterFrame(node, isForward: isForward);
  }

  void _close() => _controller.close();

  void _onTapOutside(PointerDownEvent event) {
    // A nested route stays current below a route on an outer navigator, so
    // the tap region still reports presses made on that route.
    if (areAllCurrent(_routes)) _controller.close();
  }

  /// Toggles on a tap the trigger wins in the gesture arena: a click, or a
  /// touch while a tap is the touch trigger.
  void _onTap(PointerDeviceKind kind) {
    if (isTouchLikePointer(kind) &&
        widget.touchTrigger != StratumTouchTrigger.tap) {
      return;
    }
    _toggle();
  }

  /// The tap, and while a long press is the touch trigger a touch long press,
  /// both decided in the gesture arena, so a control nested in the trigger
  /// that claims the press keeps it.
  Map<Type, GestureRecognizerFactory> get _gestures => {
    TapGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          TapGestureRecognizer.new,
          (recognizer) =>
              recognizer.onTapUp = (details) => _onTap(details.kind),
        ),
    if (widget.touchTrigger == StratumTouchTrigger.longPress)
      LongPressGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(
              supportedDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
            ),
            (recognizer) => recognizer.onLongPress = _toggle,
          ),
  };

  Widget _buildPopover(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) {
    final title = widget.title;
    final name = title == null || title.isEmpty ? widget.triggerLabel : title;
    // A popover opened from inside another one counts as inside every popover
    // above it, so a tap in the inner popover leaves them open.
    final outer = PopoverTapGroup.of(context);
    final popover = PopoverTapGroup.join(
      context,
      TapRegion(
        groupId: _tapGroup,
        behavior: HitTestBehavior.translucent,
        onTapOutside: _onTapOutside,
        child: PopoverTapGroup(
          groups: [...outer, _tapGroup],
          child: StratumPopoverScope(
            onClose: _close,
            child: Builder(
              builder: (context) =>
                  widget.popoverBuilder(context, side, arrowOffset),
            ),
          ),
        ),
      ),
    );
    return TriggerSemanticsScope.none(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.region,
        label: name,
        child: PrimaryScrollController(
          controller: _scrollController,
          child: Focus(
            focusNode: _popoverNode,
            child: ListenableBuilder(
              listenable: _controller,
              child: popover,
              builder: (context, child) =>
                  ExcludeFocus(excluding: !_controller.isOpen, child: child!),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrigger(BuildContext context, Widget? child) {
    final isExpanded = _controller.isOpen;
    final outer = TriggerSemanticsScope.maybeOf(context);
    final isTooltip = outer?.isTooltip ?? false;
    final description = isTooltip ? outer?.description : null;
    return TriggerSemanticsScope(
      label: widget.triggerLabel,
      description: description,
      isExpanded: isExpanded,
      onTap: _toggle,
      onPointerTap: _onTap,
      claim: _claim,
      isTooltip: isTooltip,
      child: TriggerSemantics(
        isActive: true,
        label: widget.triggerLabel,
        description: description,
        isExpanded: isExpanded,
        onTap: _toggle,
        claim: _claim,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _triggerNode,
      onFocusChange: _onFocusChange,
      onKeyEvent: _onTab,
      child: AnchoredOverlay(
        controller: _controller,
        kind: OverlayKind.popover,
        staysOpenUnderRoute: true,
        side: widget.side,
        gap: widget.gap,
        overlayBuilder: _buildPopover,
        child: TapRegion(
          groupId: _tapGroup,
          child: MouseRegion(
            hitTestBehavior: HitTestBehavior.translucent,
            cursor: WidgetStateMouseCursor.adaptiveClickable,
            child: RawGestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              gestures: _gestures,
              child: ListenableBuilder(
                listenable: _controller,
                builder: _buildTrigger,
                child: PressSurface(child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
