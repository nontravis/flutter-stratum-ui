import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show PassesDisabledBlock;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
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

/// How long a pointer rests on the trigger before the tooltip opens.
const Duration tooltipHoverDelay = Duration(milliseconds: 700);

/// How long the tooltip stays after the pointer leaves the trigger and the
/// bubble.
const Duration tooltipLeaveDelay = Duration(milliseconds: 100);

/// How long after a tooltip closed the next one opens at once.
const Duration tooltipSkipWindow = Duration(milliseconds: 300);

/// How long a tooltip opened by touch stays after the finger lifts.
const Duration tooltipTouchHold = Duration(milliseconds: 1500);

/// How long a finger rests on the trigger before the tooltip opens.
///
/// It runs just past [kLongPressTimeout], so a control's own long press or
/// long-press drag in or around the trigger wins the gesture arena first, and
/// stays under the [kLongPressTimeout] + [kPressTimeout] a long press holds.
final Duration tooltipLongPressTimeout =
    kLongPressTimeout + const Duration(milliseconds: 10);

/// Whether a pointer of [kind] presses as a finger does: a touch or a stylus.
@internal
bool isTouchLikePointer(PointerDeviceKind kind) =>
    kind == PointerDeviceKind.touch ||
    kind == PointerDeviceKind.stylus ||
    kind == PointerDeviceKind.invertedStylus;

/// The name and description a tooltip gives the trigger below it.
///
/// `StratumInkWell` reads it to set its one node's label and tooltip, so a
/// Stratum control gives one node. The bubble and every control inside it see
/// `none`, so a control in a bubble keeps its own name.
@internal
class TriggerSemanticsScope extends InheritedWidget {
  const new({
    super.key,
    required this.label,
    required this.description,
    required this.isExpanded,
    required TriggerClaim this.claim,
    required this.isTooltip,
    required super.child,
    this.onTap,
    this.onPointerTap,
  });

  /// A scope that names nothing.
  const new none({super.key, required super.child})
    : label = null,
      description = null,
      isExpanded = null,
      onTap = null,
      onPointerTap = null,
      claim = null,
      isTooltip = false;

  /// The scope [outer] publishes, passed on unchanged by a trigger that
  /// yields to it.
  new passOn(TriggerSemanticsScope outer, {super.key, required super.child})
    : label = outer.label,
      description = outer.description,
      isExpanded = outer.isExpanded,
      onTap = outer.onTap,
      onPointerTap = outer.onPointerTap,
      claim = outer.claim,
      isTooltip = outer.isTooltip;

  /// The trigger's screen-reader name; null names nothing.
  final String? label;

  /// What the tooltip adds to the name; null when it adds nothing.
  final String? description;

  /// Whether the tooltip is open, for a bubble that holds actions; null when
  /// the trigger has no expanded state.
  final bool? isExpanded;

  /// What a screen reader's tap on the trigger runs besides the control's
  /// own action; null runs nothing more.
  final VoidCallback? onTap;

  /// What a pointer tap on the control that holds the trigger's name runs
  /// besides its own action, given the kind of the pointer; null for a trigger
  /// that decides the tap itself. A trigger that takes its tap in the gesture
  /// arena sets it, since the control below wins the press there.
  final ValueChanged<PointerDeviceKind>? onPointerTap;

  /// Tells the trigger that a control below names its own node.
  final TriggerClaim? claim;

  /// Whether a tooltip trigger publishes it; a tooltip trigger below yields
  /// to that one, opening nothing and naming nothing of its own.
  final bool isTooltip;

  /// The scope above [context] that names a trigger, else null.
  static TriggerSemanticsScope? maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<TriggerSemanticsScope>();
    return scope?.label == null ? null : scope;
  }

  @override
  bool updateShouldNotify(TriggerSemanticsScope oldWidget) =>
      label != oldWidget.label ||
      description != oldWidget.description ||
      isExpanded != oldWidget.isExpanded ||
      onTap != oldWidget.onTap ||
      onPointerTap != oldWidget.onPointerTap ||
      isTooltip != oldWidget.isTooltip;
}

/// Records which `StratumInkWell` below a trigger names its own node, so the
/// trigger names none of its own.
@internal
class TriggerClaim extends ChangeNotifier {
  Object? _owner;

  /// Whether a control below names the trigger's node.
  bool get isHeld => _owner != null;

  /// Gives the name to [owner] unless another control holds it; whether
  /// [owner] holds it afterwards.
  bool take(Object owner) {
    if (_owner == null) {
      _owner = owner;
      notifyListeners();
    }
    return identical(_owner, owner);
  }

  /// Ends [owner]'s hold; another control's hold stays.
  void release(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    notifyListeners();
  }
}

/// Lets a control inside an interactive bubble close it.
///
/// The trigger publishes it above a bubble that holds actions; a bubble shown
/// on its own has none.
@internal
class TooltipActionScope extends InheritedWidget {
  const new({
    super.key,
    required this.triggerLabel,
    required super.child,
    required VoidCallback onClose,
  }) : _onClose = onClose;

  final VoidCallback _onClose;

  /// The screen-reader name of the trigger the bubble belongs to.
  final String triggerLabel;

  /// The scope above [context]; asserts when none holds the bubble.
  static TooltipActionScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No TooltipActionScope above this context.');
    return scope!;
  }

  /// The scope above [context], else null.
  ///
  /// Registers no dependency, since a press handler reads it.
  static TooltipActionScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TooltipActionScope>();

  /// Closes the bubble; focus returns to the trigger when it sat in the bubble.
  void close() => _onClose();

  @override
  bool updateShouldNotify(TooltipActionScope oldWidget) =>
      triggerLabel != oldWidget.triggerLabel;
}

/// Keeps each tooltip trigger below from opening on a touch long press, so a
/// control whose press-and-hold then drags keeps that press; a pointer rest
/// and keyboard focus still open the tooltip.
@internal
class NoLongPressTooltip extends InheritedWidget {
  const new({super.key, required super.child});

  /// Whether a [NoLongPressTooltip] sits above [context].
  static bool isAbove(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NoLongPressTooltip>() != null;

  @override
  bool updateShouldNotify(NoLongPressTooltip oldWidget) => false;
}

/// Names [config]'s node [label], and describes it by [description] when
/// given, in place of every label (and, with a description, tooltip) that
/// merges up from below; a non-null [isExpanded] gives the node an expanded
/// state.
///
/// A config below with nothing to clear merges up as it is, so the nodes that
/// form under it stay as child nodes; one it clears merges up as a copy, which
/// leaves behind the nodes below it. [direction] reads [label] where [config]
/// has none of its own.
@internal
void describeTriggerName(
  SemanticsConfiguration config, {
  required String label,
  required String? description,
  required TextDirection? direction,
  bool? isExpanded,
}) {
  config
    ..label = label
    ..textDirection ??= direction
    ..childConfigurationsDelegate = (children) {
      final result = ChildSemanticsConfigurationsResultBuilder();
      for (final child in children) {
        final clearsTooltip = description != null && child.tooltip.isNotEmpty;
        if (child.label.isEmpty && !clearsTooltip) {
          result.markAsMergeUp(child);
          continue;
        }
        final copy = child.copy()..label = '';
        if (clearsTooltip) copy.tooltip = '';
        result.markAsMergeUp(copy);
      }
      return result.build();
    };
  if (description != null) config.tooltip = description;
  if (isExpanded != null) config.isExpanded = isExpanded;
}

/// Gives the trigger below one merged node that reads [label] and
/// [description], unless [claim] says a control below names its own node.
@internal
class TriggerSemantics extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.isActive,
    required this.label,
    required this.description,
    required this.isExpanded,
    required this.claim,
    this.isDisabled = false,
    super.child,
    this.onTap,
  });

  final bool isActive;
  final String label;
  final String? description;
  final bool? isExpanded;

  /// What a screen reader's tap on the merged node runs; null gives it no
  /// tap action.
  final VoidCallback? onTap;
  final TriggerClaim claim;

  /// Whether the merged node reads as disabled. A control that claims the
  /// node states its own enabled state, so this sets none then.
  final bool isDisabled;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderTriggerSemantics(
        isActive: isActive,
        label: label,
        description: description,
        isExpanded: isExpanded,
        onTap: onTap,
        claim: claim,
        isDisabled: isDisabled,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTriggerSemantics renderObject,
  ) {
    renderObject
      ..isActive = isActive
      ..label = label
      ..description = description
      ..isExpanded = isExpanded
      ..onTap = onTap
      ..claim = claim
      ..isDisabled = isDisabled
      ..textDirection = Directionality.of(context);
  }
}

/// The render object of [TriggerSemantics].
@internal
class RenderTriggerSemantics extends RenderProxyBox {
  new({
    required bool isActive,
    required String label,
    required String? description,
    required bool? isExpanded,
    required VoidCallback? onTap,
    required TriggerClaim claim,
    required bool isDisabled,
    required TextDirection textDirection,
  }) : _isActive = isActive,
       _label = label,
       _description = description,
       _isExpanded = isExpanded,
       _onTap = onTap,
       _claim = claim,
       _isDisabled = isDisabled,
       _textDirection = textDirection;

  bool _isActive;
  String _label;
  String? _description;
  bool? _isExpanded;
  VoidCallback? _onTap;
  TriggerClaim _claim;
  bool _isDisabled;
  TextDirection _textDirection;

  set isActive(bool value) {
    if (_isActive == value) return;
    _isActive = value;
    markNeedsSemanticsUpdate();
  }

  set label(String value) {
    if (_label == value) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  set description(String? value) {
    if (_description == value) return;
    _description = value;
    markNeedsSemanticsUpdate();
  }

  set isExpanded(bool? value) {
    if (_isExpanded == value) return;
    _isExpanded = value;
    markNeedsSemanticsUpdate();
  }

  set onTap(VoidCallback? value) {
    if (_onTap == value) return;
    _onTap = value;
    markNeedsSemanticsUpdate();
  }

  set isDisabled(bool value) {
    if (_isDisabled == value) return;
    _isDisabled = value;
    markNeedsSemanticsUpdate();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  set claim(TriggerClaim value) {
    if (_claim == value) return;
    if (attached) _claim.removeListener(markNeedsSemanticsUpdate);
    _claim = value;
    if (attached) _claim.addListener(markNeedsSemanticsUpdate);
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _claim.addListener(markNeedsSemanticsUpdate);
  }

  @override
  void detach() {
    _claim.removeListener(markNeedsSemanticsUpdate);
    super.detach();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (!_isActive || _claim.isHeld) return;
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
    describeTriggerName(
      config,
      label: _label,
      description: _description,
      direction: _textDirection,
      isExpanded: _isExpanded,
    );
    if (_onTap != null) config.onTap = _onTap;
    if (_isDisabled) config.isEnabled = false;
  }
}

/// The Tab stops below [root] in reading order.
///
/// A stop is a focusable node with no focusable node below it, so a scroll
/// box around the controls is never one. The stops of a scroll view come
/// together, where the view itself stands, and inside it slivers and lazy
/// rows keep the order of the content, so scrolling changes no order.
@internal
List<FocusNode> focusStopsInReadingOrder(
  FocusNode root,
  TextDirection direction,
) => _inReadingOrder([
  for (final node in root.traversalDescendants)
    if (node.traversalDescendants.isEmpty)
      _Stop(node, _holdersOf(node, root: root)),
], direction);

/// How far apart the tops of two parts of one row may lie, in px.
const double _rowTolerance = 1;

/// Sorts [stops], all inside the first [depth] of their holders, the last of
/// which is [holder].
List<FocusNode> _inReadingOrder(
  List<_Stop> stops,
  TextDirection direction, {
  int depth = 0,
  RenderObject? holder,
}) {
  final loose = <_ReadingPart>[];
  final held = <RenderObject, List<_Stop>>{};
  for (final stop in stops) {
    if (stop.holders.length == depth) {
      loose.add(_ReadingPart(stop.box, [stop.node], holder: holder));
    } else {
      (held[stop.holders[depth]] ??= []).add(stop);
    }
  }
  final parts = [
    ...loose,
    for (final MapEntry(key: inner, value: stops) in held.entries)
      _ReadingPart(
        inner,
        _inReadingOrder(stops, direction, depth: depth + 1, holder: inner),
        holder: holder,
      ),
  ];
  final isInContentOrder = parts.every((part) => _placeOf(part.object) != null);
  return [
    if (isInContentOrder)
      for (final part in parts..sort(_byPlace(direction))) ...part.stops
    else
      for (final row in _rowsOf(parts))
        for (final part in row..sort(_byStart(direction))) ...part.stops,
  ];
}

/// What places [stop] below [root], from the outermost: each scroll view, each
/// sliver beside others, each lazy sliver, and the child of one.
List<RenderObject> _holdersOf(FocusNode stop, {required FocusNode root}) {
  final box = stop.context?.findRenderObject();
  final holders = [if (box != null && _placeOf(box) != null) box];
  stop.context?.visitAncestorElements((element) {
    if (element is RenderObjectElement) {
      final object = element.renderObject;
      final isHolder =
          object is RenderAbstractViewport ||
          object is RenderSliverMultiBoxAdaptor ||
          _placeOf(object) != null;
      if (isHolder) holders.add(object);
    }
    return element != root.context;
  });
  return holders.reversed.toList();
}

/// The place of [object] in the content of the sliver or scroll view above it,
/// which no scrolling changes; null where only its rect tells.
int? _placeOf(RenderObject object) => switch (object.parentData) {
  SliverMultiBoxAdaptorParentData(:final index) => index,
  ContainerParentDataMixin<RenderSliver>(previousSibling: null) => 0,
  ContainerParentDataMixin<RenderSliver>(:final previousSibling?) =>
    _placeOf(previousSibling)! + 1,
  _ => null,
};

Comparator<_ReadingPart> _byPlace(TextDirection direction) => (a, b) {
  final byPlace = _placeOf(a.object)!.compareTo(_placeOf(b.object)!);
  final isBackward =
      _runsBackward(a.object, direction) && !_shareGridRow(a.object, b.object);
  return isBackward ? -byPlace : byPlace;
};

/// Whether the content around [object] runs against the reading direction, as
/// in a reversed list.
bool _runsBackward(RenderObject object, TextDirection direction) {
  final axisDirection = switch (object.parent) {
    // Side by side it always starts at the left, in a sideways view at the top.
    RenderSliverCrossAxisGroup(:final constraints) =>
      constraints.axis == Axis.vertical
          ? AxisDirection.right
          : AxisDirection.down,
    RenderViewportBase(:final axisDirection) => axisDirection,
    RenderSliver(:final constraints) => applyGrowthDirectionToAxisDirection(
      constraints.axisDirection,
      constraints.growthDirection,
    ),
    _ => null,
  };
  return switch (axisDirection) {
    null || AxisDirection.down => false,
    AxisDirection.up => true,
    _ => axisDirection != textDirectionToAxisDirection(direction),
  };
}

bool _shareGridRow(RenderObject a, RenderObject b) =>
    switch ((a.parentData, b.parentData)) {
      (
        SliverGridParentData(layoutOffset: final rowOfA),
        SliverGridParentData(layoutOffset: final rowOfB),
      ) =>
        rowOfA == rowOfB,
      _ => false,
    };

/// Splits [parts] into rows from the top. A part joins a row by the row's
/// topmost part alone: a comparison of neighbors would chain rows together and
/// give no consistent order.
List<List<_ReadingPart>> _rowsOf(List<_ReadingPart> parts) {
  final rows = <List<_ReadingPart>>[];
  for (final part in parts..sort((a, b) => a.rect.top.compareTo(b.rect.top))) {
    final row = rows.lastOrNull;
    if (row == null || part.rect.top - row.first.rect.top > _rowTolerance) {
      rows.add([part]);
    } else {
      row.add(part);
    }
  }
  return rows;
}

Comparator<_ReadingPart> _byStart(TextDirection direction) =>
    switch (direction) {
      TextDirection.ltr => (a, b) => a.rect.left.compareTo(b.rect.left),
      TextDirection.rtl => (a, b) => b.rect.right.compareTo(a.rect.right),
    };

/// A Tab stop and what places it, from the outermost.
class _Stop {
  const new(this.node, this.holders);

  final FocusNode node;
  final List<RenderObject> holders;

  RenderObject get box => node.context!.findRenderObject()!;
}

/// A stop, or what holds several, with its [stops] in reading order.
class _ReadingPart {
  new(this.object, this.stops, {required this.holder});

  final RenderObject object;
  final List<FocusNode> stops;

  /// What this part lies in; null for none.
  final RenderObject? holder;

  /// Where the part stands on screen, or inside [holder] while a lazy sliver
  /// keeps that one alive off screen, where it has no place on screen.
  late final Rect rect = _measure();

  Rect _measure() {
    final onScreen = _rectIn(null);
    return onScreen.isFinite || holder == null ? onScreen : _rectIn(holder);
  }

  Rect _rectIn(RenderObject? ancestor) => MatrixUtils.transformRect(
    object.getTransformTo(ancestor),
    object.semanticBounds,
  );
}

/// Opens a tooltip beside [child] on a pointer rest, keyboard focus, or a
/// touch, and closes it when they end.
///
/// A trigger that ignores pointers still opens it on hover and on touch,
/// since the gestures are read beside the child's own, never through it.
///
/// Inside another tooltip trigger that shows a tooltip it yields: it opens
/// nothing and names nothing, so the enclosing trigger's tooltip and
/// description stand, as the Developer placed it on purpose. One that is held
/// open does not yield its bubble.
@internal
class TooltipTrigger extends StatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.overlayBuilder,
    required this.side,
    this.gap = 0,
    required this.triggerLabel,
    this.description,
    this.shortcutId,
    this.keyPhrase,
    this.isEnabled = true,
    this.namesTrigger = true,
    this.hostHasKeyboardFocus,
    required this.controller,
    required this.touchTrigger,
    required this.interactive,
    this.staysOpenUnderRoute = false,
    this.isHeldOpen = false,
    this.onKeptOpen,
  });

  /// The control the tooltip points at.
  final Widget child;

  /// Builds the bubble for the side and pointer offset it gets.
  final OverlayChildBuilder overlayBuilder;

  /// The preferred side of [child].
  final StratumOverlaySide side;

  /// The distance between [child] and the bubble.
  final double gap;

  /// The trigger's screen-reader name.
  final String triggerLabel;

  /// The tooltip text the trigger reads as its description; null or equal to
  /// [triggerLabel] adds none.
  final String? description;

  /// The id of the shortcut the tooltip shows; with [keyPhrase], it lets the
  /// trigger leave the phrase out when [child] draws that shortcut's caps.
  final String? shortcutId;

  /// The key names that end the trigger's description; null adds none.
  final String? keyPhrase;

  /// Whether the tooltip opens and names the trigger; false keeps the child
  /// where it is and does nothing else, so its State and focus survive a
  /// tooltip that comes and goes.
  final bool isEnabled;

  /// Whether the trigger gives [child] a screen-reader name and description;
  /// false leaves [child]'s own nodes as they are, for a child that already
  /// reads the tooltip text.
  final bool namesTrigger;

  /// Whether the control that hosts the trigger holds keyboard focus; null
  /// leaves the trigger's own focus to open it.
  ///
  /// Non-null, it stands in for that focus: true opens the tooltip at once and
  /// keeps it open until it turns false or Escape closes it, and no focus
  /// moves when it closes.
  final bool? hostHasKeyboardFocus;

  /// Opens and closes the tooltip.
  final StratumOverlayController controller;

  /// The touch gesture that opens the tooltip.
  ///
  /// A long-press opens it only when no control in or around the trigger has
  /// a long press or long-press drag of its own, which then runs instead.
  /// A long-press that opens it wins over [child]'s own tap, which then never
  /// runs.
  final StratumTouchTrigger touchTrigger;

  /// Whether the bubble holds actions.
  ///
  /// The tooltip then stays open while the pointer or focus is on the trigger
  /// or the bubble. A touch opens it with no timeout, and an outside tap, an
  /// action (through [TooltipActionScope]), Escape, or back closes it.
  ///
  /// Tab moves from the trigger through the bubble's focusable controls in
  /// reading order; Tab past the last one closes the tooltip and moves on to
  /// the element after the trigger. The trigger reads as expanded while the
  /// bubble is open, and the bubble stays in the screen reader's reach.
  final bool interactive;

  /// Whether a route covering the trigger leaves the tooltip open: no
  /// pointer exit, focus loss, outside press, or overlay opened above that
  /// route closes it.
  final bool staysOpenUnderRoute;

  /// Whether an open tooltip outlasts the pointer, the focus, and the touch
  /// hold; it opens nothing.
  ///
  /// Escape, another tooltip, and a trigger off the screen still close it.
  /// Turning false closes the tooltip, unless the pointer, the focus, or a
  /// touch still keeps it open.
  final bool isHeldOpen;

  /// Called after [isHeldOpen] turned false on a tooltip that stays open.
  final VoidCallback? onKeptOpen;

  @override
  State<TooltipTrigger> createState() => _TooltipTriggerState();
}

class _TooltipTriggerState extends State<TooltipTrigger>
    implements WaitingTooltip {
  final OverlayRegistry _registry = OverlayRegistry.instance;
  Timer? _openTimer;
  Timer? _closeTimer;
  Timer? _holdTimer;
  Timer? _skipTimer;

  /// Opens the tooltip on a touch long-press it wins in the gesture arena, so
  /// a control's tap never runs; a control's own long press, which waits
  /// less, wins over it.
  LongPressGestureRecognizer? _longPress;
  final TriggerClaim _claim = TriggerClaim();
  final FocusNode _bubbleNode = FocusNode(
    debugLabel: 'TooltipTrigger bubble',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusNode _triggerNode = FocusNode(
    debugLabel: 'TooltipTrigger',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final Object _tapGroup = Object();
  FocusNode? _returnFocus;
  bool _wasOpen = false;
  bool _isPointerOnTrigger = false;
  bool _isPointerOnBubble = false;
  bool _isOpenByFocus = false;
  int? _pressPointer;
  Offset _pressOrigin = Offset.zero;
  bool _isPressTap = false;
  bool _isPressOpen = false;
  bool _isPointerPressed = false;
  List<ModalRoute<Object?>> _routes = const [];

  /// Whether a tooltip trigger above shows its tooltip, so this one yields.
  bool _isYielding = false;

  /// Whether a [NoLongPressTooltip] above keeps a touch long press from
  /// opening the tooltip.
  bool _isLongPressOff = false;

  /// Back closes an open interactive tooltip before it pops the route, and
  /// focus that sat in the bubble returns to the trigger.
  late final OverlayBackGuard _backGuard = OverlayBackGuard(
    controller: widget.controller,
    onBack: _closeFromAction,
  );

  void _updateCanPop() {
    _backGuard.isBlocking = _isInteractiveOpen;
  }

  @override
  void initState() {
    super.initState();
    _wasOpen = widget.controller.isOpen;
    widget.controller.addListener(_onControllerChanged);
    _updateCanPop();
    if (widget.hostHasKeyboardFocus ?? false) _followHostFocusAfterFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _backGuard.attach(context);
    _routes = enclosingRoutesOf(context);
    _isYielding = TriggerSemanticsScope.maybeOf(context)?.isTooltip ?? false;
    _isLongPressOff = NoLongPressTooltip.isAbove(context);
    _stopWhenInactive();
  }

  @override
  void didUpdateWidget(TooltipTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    _stopWhenInactive();
    if (oldWidget.hostHasKeyboardFocus != widget.hostHasKeyboardFocus) {
      _followHostFocusAfterFrame();
    }
    if (oldWidget.isHeldOpen && !widget.isHeldOpen) _letGoAfterFrame();
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _backGuard.controller = widget.controller;
      widget.controller.addListener(_onControllerChanged);
      _wasOpen = widget.controller.isOpen;
    }
    _updateCanPop();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    cancelOpen();
    _closeTimer?.cancel();
    _holdTimer?.cancel();
    _longPress?.dispose();
    _endSkipWindow();
    _claim.dispose();
    _bubbleNode.dispose();
    _triggerNode.dispose();
    _backGuard.dispose();
    super.dispose();
  }

  /// Whether the tooltip may open.
  bool get _isActive => widget.isEnabled && (!_isYielding || widget.isHeldOpen);

  /// Leaves a long-press in progress at once, so the press goes back to the
  /// child, and closes an open tooltip once the build that may be running
  /// ends; both only once the tooltip may no longer open.
  void _stopWhenInactive() {
    if (_isActive) return;
    _longPress?.dispose();
    _longPress = null;
    if (!widget.controller.isOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isActive) widget.controller.close();
    });
  }

  void _onControllerChanged() {
    _updateCanPop();
    if (!_isActive && widget.controller.isOpen) {
      widget.controller.close();
      return;
    }
    final isOpen = widget.controller.isOpen;
    if (isOpen == _wasOpen) return;
    _wasOpen = isOpen;
    cancelOpen();
    if (isOpen) {
      _returnFocus = null;
      return;
    }
    _closeTimer?.cancel();
    _closeTimer = null;
    _holdTimer?.cancel();
    _holdTimer = null;
    _isPointerOnBubble = false;
    _isOpenByFocus = false;
    _startSkipWindow();
  }

  void _startSkipWindow() {
    if (_skipTimer == null) _registry.holdSkipWindow();
    _skipTimer?.cancel();
    _skipTimer = Timer(tooltipSkipWindow, _endSkipWindow);
  }

  void _endSkipWindow() {
    if (_skipTimer == null) return;
    _skipTimer!.cancel();
    _skipTimer = null;
    _registry.releaseSkipWindow();
  }

  @override
  void cancelOpen() {
    _openTimer?.cancel();
    _openTimer = null;
    _registry.stopsWaiting(this);
  }

  void _open() {
    cancelOpen();
    if (!_isActive) return;
    widget.controller.open();
  }

  /// Read at call time: the pointer exit and the focus loss of a push arrive
  /// before any rebuild.
  bool get _isHeldUnderRoute =>
      widget.staysOpenUnderRoute && !areAllCurrent(_routes);

  /// Whether no pointer exit and no focus loss closes the tooltip now.
  bool get _isHeld => widget.isHeldOpen || _isHeldUnderRoute;

  /// Whether the pointer or the focus keeps the tooltip open.
  bool get _isInUse =>
      _isOpenByFocus || _isPointerOnTrigger || _isPointerOnBubble;

  void _closeSoon() {
    if (!widget.controller.isOpen || _isHeld || _isInUse) return;
    _closeTimer ??= Timer(tooltipLeaveDelay, () {
      _closeTimer = null;
      if (!_isHeld && !_isInUse) widget.controller.close();
    });
  }

  /// Closes a tooltip that is held no more, once the build that let it go
  /// ends, unless something else keeps it open.
  void _letGoAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isHeld || !widget.controller.isOpen) return;
      final isTouched = _isPressOpen || _holdTimer != null;
      if (_isInUse || isTouched) {
        widget.onKeptOpen?.call();
      } else {
        widget.controller.close();
      }
    });
  }

  void _holdThenClose() {
    _holdTimer?.cancel();
    if (widget.interactive) return;
    _holdTimer = Timer(tooltipTouchHold, () {
      _holdTimer = null;
      if (!widget.isHeldOpen) widget.controller.close();
    });
  }

  void _onTriggerEnter(PointerEnterEvent event) {
    _isPointerOnTrigger = true;
    _closeTimer?.cancel();
    _closeTimer = null;
    _holdTimer?.cancel();
    _holdTimer = null;
    if (widget.controller.isOpen) return;
    cancelOpen();
    if (_registry.isSkipWindowOpen) {
      _open();
    } else {
      _openTimer = Timer(tooltipHoverDelay, _open);
      _registry.waits(this);
    }
  }

  void _onTriggerExit(PointerExitEvent event) {
    _isPointerOnTrigger = false;
    cancelOpen();
    _closeSoon();
  }

  void _onBubbleEnter(PointerEnterEvent event) {
    _isPointerOnBubble = true;
    _closeTimer?.cancel();
    _closeTimer = null;
    _holdTimer?.cancel();
    _holdTimer = null;
  }

  void _onBubbleExit(PointerExitEvent event) {
    _isPointerOnBubble = false;
    _closeSoon();
  }

  void _onFocusChange(bool hasFocus) {
    if (widget.hostHasKeyboardFocus != null) return;
    if (!hasFocus) return _closeByFocusLoss();
    final isKeyboardFocus =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional &&
        !_isPointerPressed;
    if (isKeyboardFocus) _openByFocus();
  }

  /// Acts on a change of the host's focus once the build that reported it
  /// ends.
  void _followHostFocusAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.hostHasKeyboardFocus ?? false) {
        if (!_isPointerPressed) _openByFocus();
      } else {
        _closeByFocusLoss();
      }
    });
  }

  void _openByFocus() {
    _open();
    _isOpenByFocus = widget.controller.isOpen;
  }

  /// Closes the tooltip unless the pointer is on the trigger or the bubble.
  void _closeByFocusLoss() {
    _isOpenByFocus = false;
    if (_isHeld || _isPointerOnTrigger || _isPointerOnBubble) return;
    cancelOpen();
    widget.controller.close();
  }

  void _releasePointerAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _isPointerPressed = false,
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    _isPointerPressed = true;
    // A press acts on the control, so a hover still waiting opens nothing.
    if (event.buttons == kPrimaryButton) cancelOpen();
    if (!isTouchLikePointer(event.kind)) return;
    _resetPress();
    _pressPointer = event.pointer;
    _pressOrigin = event.position;
    _isPressTap = true;
    if (widget.touchTrigger != StratumTouchTrigger.longPress ||
        !_isActive ||
        _isLongPressOff) {
      return;
    }
    (_longPress ??= LongPressGestureRecognizer(
      duration: tooltipLongPressTimeout,
      debugOwner: this,
    )..onLongPress = _openByLongPress).addPointer(event);
  }

  void _openByLongPress() {
    _isPressOpen = true;
    _open();
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _pressPointer) return;
    if ((event.position - _pressOrigin).distance > kTouchSlop) {
      _isPressTap = false;
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    _releasePointerAfterFrame();
    if (event.pointer != _pressPointer) return;
    final isTapOpen =
        _isPressTap && widget.touchTrigger == StratumTouchTrigger.tap;
    if (isTapOpen) _open();
    if (isTapOpen || _isPressOpen) _holdThenClose();
    _resetPress();
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _releasePointerAfterFrame();
    if (event.pointer != _pressPointer) return;
    if (_isPressOpen) _holdThenClose();
    _resetPress();
  }

  void _resetPress() {
    _pressPointer = null;
    _isPressTap = false;
    _isPressOpen = false;
  }

  bool get _isInteractiveOpen => widget.interactive && widget.controller.isOpen;

  /// The Tab stops of the open bubble in reading order.
  ///
  /// A stop is a focusable node with no focusable node below it, so a scroll
  /// box around the actions is never one.
  List<FocusNode> _bubbleStops() =>
      focusStopsInReadingOrder(_bubbleNode, Directionality.of(context));

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_isInteractiveOpen ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.tab) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null ||
        _bubbleStops().isEmpty ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final isBackward = keyboard.isShiftPressed;
    if (!primary.ancestors.contains(_bubbleNode)) {
      if (isBackward) {
        _leave(primary, isForward: false);
      } else {
        _returnFocus = primary;
        _focusStop(_bubbleStops().first);
      }
      return KeyEventResult.handled;
    }
    placeOriginFirst(primary, () {
      _moveFrom(primary, isBackward: isBackward);
      return true;
    }, forward: !isBackward);
    return KeyEventResult.handled;
  }

  /// Moves focus from [node], inside the bubble, to the control beside it, or
  /// out of the bubble past either end.
  void _moveFrom(FocusNode node, {required bool isBackward}) {
    if (!mounted || !_isInteractiveOpen) return;
    final stops = _bubbleStops();
    final index = stops.indexOf(node);
    if (isBackward) {
      if (index > 0) {
        _focusStop(stops[index - 1]);
      } else {
        _focusTarget?.requestFocus();
      }
    } else if (index < stops.length - 1) {
      _focusStop(stops[index + 1]);
    } else {
      final trigger = _focusTarget;
      trigger?.requestFocus();
      _leave(trigger, isForward: true);
    }
  }

  /// The node focus returns to: the one Tab left, else the trigger's first
  /// focusable node, for focus that reached the bubble without Tab.
  FocusNode? get _focusTarget {
    final left = _returnFocus;
    if (left != null && left.context != null) return left;
    return firstFocusableOutside(_triggerNode, _bubbleNode);
  }

  /// Moves focus onto [stop] and reveals it inside a scrolling bubble.
  void _focusStop(FocusNode stop) {
    stop.requestFocus();
    revealInViewports(stop);
  }

  /// Closes the bubble and moves focus on from the trigger's [node], to the
  /// element after it or, when not [isForward], the one before it.
  ///
  /// The move waits a frame, so the closed bubble's stops no longer count.
  void _leave(FocusNode? node, {required bool isForward}) {
    widget.controller.close();
    if (node != null) moveFocusAfterFrame(node, isForward: isForward);
  }

  /// Puts focus back on the trigger when it sits in the bubble about to go.
  void _restoreFocus() {
    final trigger = _focusTarget;
    final primary = FocusManager.instance.primaryFocus;
    if (trigger == null ||
        primary == null ||
        !primary.ancestors.contains(_bubbleNode)) {
      return;
    }
    trigger.requestFocus();
  }

  void _closeFromAction() {
    _restoreFocus();
    widget.controller.close();
  }

  void _onTapOutside(PointerDownEvent event) {
    // A nested route stays current below a route on an outer navigator, so
    // the tap region still reports presses made on that route.
    if (!_isHeldUnderRoute) widget.controller.close();
  }

  Widget _buildBubble(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) {
    var bubble = widget.overlayBuilder(context, side, arrowOffset);
    if (widget.interactive) {
      bubble = TapRegion(
        groupId: _tapGroup,
        behavior: HitTestBehavior.translucent,
        onTapOutside: _onTapOutside,
        child: TooltipActionScope(
          onClose: _closeFromAction,
          triggerLabel: widget.triggerLabel,
          child: Focus(
            focusNode: _bubbleNode,
            child: ListenableBuilder(
              listenable: widget.controller,
              child: bubble,
              builder: (context, child) => ExcludeFocus(
                excluding: !widget.controller.isOpen,
                child: child!,
              ),
            ),
          ),
        ),
      );
      // Opened from a popover's content, the bubble counts as inside every
      // popover above it, so a tap on it leaves them open.
      bubble = PopoverTapGroup.join(context, bubble);
    } else {
      bubble = ExcludeSemantics(child: bubble);
    }
    return MouseRegion(
      opaque: false,
      onEnter: _onBubbleEnter,
      onExit: _onBubbleExit,
      child: TriggerSemanticsScope.none(child: bubble),
    );
  }

  Widget _buildTrigger(BuildContext context, Widget? child) {
    final outer = TriggerSemanticsScope.maybeOf(context);
    if (!widget.namesTrigger) {
      return outer == null
          ? TriggerSemanticsScope.none(child: child!)
          : TriggerSemanticsScope.passOn(outer, child: child!);
    }
    if (outer != null && outer.isTooltip) {
      return TriggerSemanticsScope.passOn(
        outer,
        child: TriggerSemantics(
          isActive: false,
          label: widget.triggerLabel,
          description: null,
          isExpanded: null,
          claim: _claim,
          child: child,
        ),
      );
    }
    final description = widget.description;
    final named = description == widget.triggerLabel ? null : description;
    // A trigger above, such as a popover's, shares the one node: the control
    // below names it once, runs a screen reader's tap for both, and keeps the
    // expanded state of the trigger above.
    final isExpanded =
        outer?.isExpanded ??
        (widget.interactive ? widget.controller.isOpen : null);
    final onTap = outer?.onTap;
    final claim = outer?.claim ?? _claim;
    return _KeyPhraseHost(
      shortcutId: widget.shortcutId,
      keyPhrase: widget.keyPhrase,
      builder: (context, keyPhrase, child) {
        final shown = _describedBy(named, keyPhrase);
        return TriggerSemanticsScope(
          label: widget.isEnabled ? widget.triggerLabel : null,
          description: shown,
          isExpanded: isExpanded,
          onTap: onTap,
          onPointerTap: outer?.onPointerTap,
          claim: claim,
          isTooltip: true,
          child: TriggerSemantics(
            isActive: widget.isEnabled,
            label: widget.triggerLabel,
            description: shown,
            isExpanded: isExpanded,
            onTap: onTap,
            claim: claim,
            child: child,
          ),
        );
      },
      child: child!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _triggerNode,
      onFocusChange: _onFocusChange,
      onKeyEvent: _onKey,
      child: AnchoredOverlay(
        controller: widget.controller,
        staysOpenUnderRoute: widget.staysOpenUnderRoute,
        side: widget.side,
        gap: widget.gap,
        overlayBuilder: _buildBubble,
        onEscape: _restoreFocus,
        child: _TriggerPointerRegion(
          onEnter: _onTriggerEnter,
          onExit: _onTriggerExit,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          child: TapRegion(
            groupId: _tapGroup,
            enabled: widget.interactive,
            onTapOutside: _onTapOutside,
            child: ListenableBuilder(
              listenable: widget.controller,
              builder: _buildTrigger,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The trigger's one pointer region: it reads the hover and the presses
/// that open the tooltip, and a disabled control's pointer block still lets
/// the pointer reach it, so a disabled control shows its tooltip on a rest
/// or a long press alike.
class _TriggerPointerRegion extends MouseRegion {
  const new({
    required PointerEnterEventListener super.onEnter,
    required PointerExitEventListener super.onExit,
    required this.onPointerDown,
    required this.onPointerMove,
    required this.onPointerUp,
    required this.onPointerCancel,
    super.child,
  }) : super(opaque: false);

  final PointerDownEventListener onPointerDown;
  final PointerMoveEventListener onPointerMove;
  final PointerUpEventListener onPointerUp;
  final PointerCancelEventListener onPointerCancel;

  @override
  RenderMouseRegion createRenderObject(BuildContext context) =>
      _RenderTriggerPointerRegion(
        onEnter: onEnter,
        onExit: onExit,
        onPointerDown: onPointerDown,
        onPointerMove: onPointerMove,
        onPointerUp: onPointerUp,
        onPointerCancel: onPointerCancel,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderTriggerPointerRegion renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject
      ..onPointerDown = onPointerDown
      ..onPointerMove = onPointerMove
      ..onPointerUp = onPointerUp
      ..onPointerCancel = onPointerCancel;
  }
}

/// The render object of [_TriggerPointerRegion]; it is hit anywhere in its
/// box, and answers its parent as its child does, so what lies around and
/// below the trigger is hit as though the trigger were not there.
class _RenderTriggerPointerRegion extends RenderMouseRegion
    implements PassesDisabledBlock {
  new({
    super.onEnter,
    super.onExit,
    required this.onPointerDown,
    required this.onPointerMove,
    required this.onPointerUp,
    required this.onPointerCancel,
  }) : super(opaque: false);

  PointerDownEventListener onPointerDown;
  PointerMoveEventListener onPointerMove;
  PointerUpEventListener onPointerUp;
  PointerCancelEventListener onPointerCancel;

  // A mouse region that is not opaque answers false even when its child is
  // hit, which hides the press from a listener around it that defers to its
  // child, such as a reorderable item's long-press drag.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final isChildHit = hitTestChildren(result, position: position);
    result.add(BoxHitTestEntry(this, position));
    return isChildHit;
  }

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    super.handleEvent(event, entry);
    switch (event) {
      case PointerDownEvent():
        onPointerDown(event);
      case PointerMoveEvent():
        onPointerMove(event);
      case PointerUpEvent():
        onPointerUp(event);
      case PointerCancelEvent():
        onPointerCancel(event);
      default:
        break;
    }
  }
}

/// [description] with [keyPhrase] after a comma; the phrase alone when
/// [description] is null.
String? _describedBy(String? description, String? keyPhrase) {
  if (keyPhrase == null) return description;
  if (description == null) return keyPhrase;
  return '$description, $keyPhrase';
}

/// Holds the registry of the shortcuts whose key names [child] reads, and
/// builds the trigger with the key phrase unless [child] already reads the
/// tooltip's shortcut.
class _KeyPhraseHost extends StatefulWidget {
  const new({
    required this.shortcutId,
    required this.keyPhrase,
    required this.builder,
    required this.child,
  });

  final String? shortcutId;

  final String? keyPhrase;

  /// Builds the trigger around its child, given the phrase to read, null
  /// when [child] reads the shortcut itself.
  final Widget Function(BuildContext context, String? keyPhrase, Widget child)
  builder;

  final Widget child;

  @override
  State<_KeyPhraseHost> createState() => _KeyPhraseHostState();
}

class _KeyPhraseHostState extends State<_KeyPhraseHost> {
  final ShownShortcuts _shown = ShownShortcuts();

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _shown,
      child: widget.child,
      builder: (context, child) {
        final id = widget.shortcutId;
        final isDrawn = id != null && _shown.shows(id);
        return widget.builder(
          context,
          isDrawn ? null : widget.keyPhrase,
          ShownShortcutsScope(shortcuts: _shown, child: child!),
        );
      },
    );
  }
}
