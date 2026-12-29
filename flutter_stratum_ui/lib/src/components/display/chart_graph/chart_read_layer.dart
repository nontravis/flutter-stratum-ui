import 'dart:async';
import 'dart:ui' show SemanticsHitTestBehavior;

import 'package:flutter/foundation.dart'
    show ValueListenable, defaultTargetPlatform, internal;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey, SemanticsBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';

/// Makes [child], a whole chart, one Tab stop with the theme's focus ring, and
/// turns keys into items of [reader], and Enter or Space into a pick when it
/// takes one.
///
/// Left and Right go by the screen, so right-to-left text turns them around.
/// While semantics is on, Up and Down go along the data on a chart with no
/// other use for them.
/// A key the chart has no use for, or one held with Alt, Control, or Meta, goes
/// on to the page. What the keys or a screen reader read clears when the focus
/// leaves.
///
/// It adds no semantics: a [ChartReaderNode] below it stands for the stop.
@internal
class ChartFocus extends StatefulWidget {
  const new({
    super.key,
    required this.reader,
    required this.child,
    this.borderRadius,
  });

  final ChartReader reader;
  final Widget child;

  /// The corners of [child], which the ring follows.
  final BorderRadiusGeometry? borderRadius;

  @override
  State<ChartFocus> createState() => _ChartFocusState();
}

class _ChartFocusState extends State<ChartFocus>
    with AutomaticKeepAliveClientMixin {
  /// The key whose press did something once, so its repeats, while it is held,
  /// must do nothing more, here or around the chart.
  LogicalKeyboardKey? _spentKey;

  /// Keeps the focus of a chart that its own page scrolls out of sight.
  @override
  bool get wantKeepAlive => widget.reader.focusNode.hasFocus;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final node = widget.reader.focusNode;
    return Focus(
      focusNode: node,
      canRequestFocus: widget.reader.isStop,
      includeSemantics: false,
      onKeyEvent: _handleKey,
      onFocusChange: _handleFocus,
      child: ListenableBuilder(
        listenable: Listenable.merge([node, FocusVisibility.instance]),
        builder: (context, child) => StratumFocusBorder(
          state:
              node.hasFocus &&
                  FocusVisibility.instance.showsRing(FocusType.focusedVisible)
              ? FullWidgetState.focused
              : FullWidgetState.normal,
          borderRadius: widget.borderRadius,
          child: child!,
        ),
        child: widget.child,
      ),
    );
  }

  void _handleFocus(bool hasFocus) {
    updateKeepAlive();
    widget.reader.hasFocus.value = hasFocus;
    if (!hasFocus) widget.reader.endFocusReading();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final isUsed = switch (event.logicalKey) {
      LogicalKeyboardKey.escape => _useOnce(event, widget.reader.clearOnEscape),
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter ||
      LogicalKeyboardKey.space => _useOnce(event, widget.reader.pickMarked),
      final key => _handleStep(key),
    };
    return isUsed ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  /// Runs [use] at the press of a key; true also for the repeats of a press
  /// that had a use.
  bool _useOnce(KeyEvent event, bool Function() use) {
    if (event is KeyDownEvent) _spentKey = use() ? event.logicalKey : null;
    return _spentKey == event.logicalKey;
  }

  bool _handleStep(LogicalKeyboardKey key) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final step = switch (key) {
      LogicalKeyboardKey.arrowLeft =>
        isRtl ? ChartReadStep.right : ChartReadStep.left,
      LogicalKeyboardKey.arrowRight =>
        isRtl ? ChartReadStep.left : ChartReadStep.right,
      LogicalKeyboardKey.arrowUp => ChartReadStep.up,
      LogicalKeyboardKey.arrowDown => ChartReadStep.down,
      LogicalKeyboardKey.home => ChartReadStep.first,
      LogicalKeyboardKey.end => ChartReadStep.last,
      _ => null,
    };
    if (step == null) return false;
    if (widget.reader.readStep(step)) return true;
    final sliderStep = _sliderStepOf(step);
    return sliderStep != null && widget.reader.readStep(sliderStep);
  }

  /// The step Up or Down takes on a chart with no level above or below, null
  /// for no use: with semantics on, the [ChartReaderNode] is a slider, which
  /// answers all four arrows.
  ChartReadStep? _sliderStepOf(ChartReadStep step) {
    if (!SemanticsBinding.instance.semanticsEnabled) return null;
    return switch (step) {
      ChartReadStep.up => ChartReadStep.next,
      ChartReadStep.down => ChartReadStep.previous,
      _ => null,
    };
  }
}

/// The node a screen reader steps through the items of [reader] with, one at a
/// time in the data's order. A double tap picks the item when the reader takes
/// a pick.
///
/// It is the stop [ChartFocus] gives the keys. It fills its parent, draws
/// nothing, and takes no pointer; it builds again alone when the item changes.
@internal
class ChartReaderNode extends StatelessWidget {
  const new({
    super.key,
    required this.reader,
    required this.label,
    required this.restingValue,
    required this.wordsOf,
  });

  final ChartReader reader;
  final String label;

  /// The value while no item is announced. Never empty, as a node that can
  /// increase needs a value.
  final String restingValue;

  /// What is heard for the item at an index; never empty.
  final String Function(int index) wordsOf;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([reader, reader.hasFocus]),
      builder: (context, child) => Semantics(
        container: true,
        slider: true,
        // The point nodes beside it count from 0.
        sortKey: const OrdinalSortKey(-1),
        // On the web a slider would take the pointer from the plot.
        hitTestBehavior: SemanticsHitTestBehavior.transparent,
        focusable: true,
        focused: reader.hasFocus.value,
        // Flutter's own Focus takes no focus action on iOS either.
        onFocus: defaultTargetPlatform == TargetPlatform.iOS
            ? null
            : reader.focusNode.requestFocus,
        onDidLoseAccessibilityFocus: reader.endReadingAloud,
        selected: reader.selectedStateOf(reader.announcedIndex),
        // Kept with no item to pick, as a reader would else tap the plot.
        onTap: reader.takesSelection ? reader.pickAnnounced : null,
        label: label,
        value: _wordsAt(reader.announcedIndex),
        increasedValue: _wordsAt(reader.indexAfter(ChartReadStep.next)),
        decreasedValue: _wordsAt(reader.indexAfter(ChartReadStep.previous)),
        onIncrease: () => reader.readStepAloud(ChartReadStep.next),
        onDecrease: () => reader.readStepAloud(ChartReadStep.previous),
        child: child,
      ),
      child: const SizedBox.expand(),
    );
  }

  String _wordsAt(int? index) => index == null ? restingValue : wordsOf(index);
}

/// Builds [builder] with what [valueOf] takes from the view of [reader], and
/// again by itself only when that value changes.
@internal
class ChartViewBuilder<T> extends StatefulWidget {
  const new({
    super.key,
    required this.reader,
    required this.valueOf,
    required this.builder,
  });

  final ChartReader reader;
  final T Function(ChartReadView view) valueOf;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<ChartViewBuilder<T>> createState() => _ChartViewBuilderState<T>();
}

class _ChartViewBuilderState<T> extends State<ChartViewBuilder<T>> {
  late T _value = widget.valueOf(widget.reader.value);

  @override
  void initState() {
    super.initState();
    widget.reader.addListener(_sync);
  }

  @override
  void didUpdateWidget(ChartViewBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.reader, widget.reader)) {
      oldWidget.reader.removeListener(_sync);
      widget.reader.addListener(_sync);
    }
    _value = widget.valueOf(widget.reader.value);
  }

  @override
  void dispose() {
    widget.reader.removeListener(_sync);
    super.dispose();
  }

  void _sync() {
    final value = widget.valueOf(widget.reader.value);
    if (value != _value) setState(() => _value = value);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}

/// Turns pointers over [child], a plot, into items of [reader].
///
/// A mouse reads the item it rests on until it leaves. A finger or a pen reads
/// by a tap, which its parents hear too, and by a sideways drag; what it read
/// stays until a press elsewhere or a scroll of the page. A press elsewhere
/// ends what the keys or a screen reader read too.
///
/// When the reader takes a pick, a click or a tap picks the item under it, and
/// the parents hear no tap.
///
/// Right-to-left text draws the plot from its other side, [isMirrored].
@internal
class ChartReadLayer extends StatefulWidget {
  const new({
    super.key,
    required this.reader,
    required this.child,
    this.isMirrored = false,
  });

  final ChartReader reader;
  final Widget child;
  final bool isMirrored;

  @override
  State<ChartReadLayer> createState() => _ChartReadLayerState();
}

class _ChartReadLayerState extends State<ChartReadLayer> {
  DeviceGestureSettings? _gestureSettings;

  /// The last pointer that came down on the plot.
  int? _lastPressed;

  /// The finger that is down, while it may still be a tap.
  _Press? _press;
  bool _isDragging = false;

  /// Whether a mouse is over the plot. One pressed there sends its moves here
  /// after it left, too.
  bool _isMouseInside = false;

  /// The scroll views above, while an item that no mouse read stays; else null.
  List<ValueListenable<bool>>? _watchedScrolls;

  @override
  void initState() {
    super.initState();
    widget.reader.addListener(_syncWatch);
  }

  @override
  void didUpdateWidget(ChartReadLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.reader, widget.reader)) {
      oldWidget.reader.removeListener(_syncWatch);
      widget.reader.addListener(_syncWatch);
    }
    // The recognizer goes with no end call when the chart can read no more.
    if (!widget.reader.canRead) _isDragging = false;
    _syncWatch();
  }

  @override
  void dispose() {
    widget.reader.removeListener(_syncWatch);
    _stopWatching();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ChartReader(:canRead, :takesSelection) = widget.reader;
    _gestureSettings = MediaQuery.maybeGestureSettingsOf(context);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _handleDown,
      onPointerMove: _handleMove,
      onPointerUp: _handleUp,
      onPointerCancel: (_) => _press = null,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {
          if (canRead)
            _SidewaysDrag: GestureRecognizerFactoryWithHandlers<_SidewaysDrag>(
              _SidewaysDrag.new,
              (drag) => drag
                ..gestureSettings = _gestureSettings
                ..onStart = _handleDragStart
                ..onUpdate = _handleDragUpdate
                ..onEnd = _handleDragEnd,
            ),
          if (takesSelection)
            TapGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  TapGestureRecognizer.new,
                  (tap) => tap
                    ..gestureSettings = _gestureSettings
                    ..onTapUp = _handleTap,
                ),
        },
        child: MouseRegion(
          opaque: false,
          cursor: takesSelection
              ? WidgetStateMouseCursor.adaptiveClickable
              : canRead
              ? SystemMouseCursors.basic
              : MouseCursor.defer,
          onEnter: _handleEnter,
          onHover: _handleHover,
          onExit: _handleExit,
          child: widget.child,
        ),
      ),
    );
  }

  int? _indexAt(Offset local) {
    final size = context.size!;
    return widget.reader.indexAt(
      widget.isMirrored ? Offset(size.width - local.dx, local.dy) : local,
      size,
    );
  }

  /// Reads the item under a finger at [local], and ticks at a new one.
  void _readByTouch(Offset local) {
    final reader = widget.reader;
    if (!reader.canRead) return;
    final index = _indexAt(local);
    if (index != null && index != reader.value.read) {
      unawaited(HapticFeedback.selectionClick());
    }
    reader.read(index, ChartReadSource.touch);
  }

  void _handleEnter(PointerEnterEvent event) {
    _isMouseInside = true;
    _handleHover(event);
  }

  void _handleExit(PointerExitEvent event) {
    _isMouseInside = false;
    widget.reader.readUnderMouse(null);
  }

  // A pen that hovers is told here too; it reads as a finger does.
  void _handleHover(PointerEvent event) {
    if (event.kind == PointerDeviceKind.mouse) {
      widget.reader.readUnderMouse(_indexAt(event.localPosition));
    }
  }

  void _handleDown(PointerDownEvent event) {
    _lastPressed = event.pointer;
    if (_press == null && _touchDevices.contains(event.kind)) {
      _press = _Press(event.pointer, event.position);
    }
  }

  void _handleMove(PointerMoveEvent event) {
    // A mouse with a button down moves and does not hover.
    if (_isMouseInside) _handleHover(event);
    final press = _press;
    if (press == null || press.pointer != event.pointer) return;
    final moved = (event.position - press.origin).distance;
    if (moved > computeHitSlop(event.kind, _gestureSettings)) {
      press.hasMoved = true;
    }
  }

  void _handleUp(PointerUpEvent event) {
    final press = _press;
    if (press == null || press.pointer != event.pointer) return;
    _press = null;
    if (!press.hasMoved) _readByTouch(event.localPosition);
  }

  /// Picks the item under the pointer; what the keys stand on elsewhere ends,
  /// so the mark and the card follow the pick.
  void _handleTap(TapUpDetails details) {
    final index = _indexAt(details.localPosition);
    // A second finger may tap while the first one still drags.
    if (index == null || _isDragging) return;
    widget.reader
      ..endFocusReading()
      ..pick(index);
  }

  void _handleDragStart(DragStartDetails details) {
    _isDragging = true;
    _syncWatch();
    _readByTouch(details.localPosition);
  }

  void _handleDragUpdate(DragUpdateDetails details) =>
      _readByTouch(details.localPosition);

  void _handleDragEnd(DragEndDetails details) {
    _isDragging = false;
    _syncWatch();
  }

  /// Watches for what ends the item a key or a screen reader read, or a finger
  /// that is up.
  void _syncWatch() {
    final reader = widget.reader;
    final isKept =
        reader.cursor != null ||
        reader.isOwnReading &&
            switch (reader.value.source) {
              ChartReadSource.touch => !_isDragging,
              ChartReadSource.key || ChartReadSource.screenReader => true,
              _ => false,
            };
    if (isKept == (_watchedScrolls != null)) return;
    if (!isKept) return _stopWatching();
    final scrolls = _scrollsAbove();
    for (final isScrolling in scrolls) {
      isScrolling.addListener(_handleScroll);
    }
    _watchedScrolls = scrolls;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_handleAnyPointer);
  }

  void _stopWatching() {
    final scrolls = _watchedScrolls;
    if (scrolls == null) return;
    for (final isScrolling in scrolls) {
      isScrolling.removeListener(_handleScroll);
    }
    _watchedScrolls = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_handleAnyPointer);
  }

  List<ValueListenable<bool>> _scrollsAbove() {
    final scrolls = <ValueListenable<bool>>[];
    var above = context.findAncestorStateOfType<ScrollableState>();
    while (above != null) {
      scrolls.add(above.position.isScrollingNotifier);
      above = above.context.findAncestorStateOfType<ScrollableState>();
    }
    return scrolls;
  }

  void _handleScroll() {
    final isScrolling = _watchedScrolls?.any((scroll) => scroll.value) ?? false;
    if (isScrolling) widget.reader.read(null, ChartReadSource.touch);
  }

  /// Global routes run after the plot's own listener, so a press on the plot is
  /// known by now.
  void _handleAnyPointer(PointerEvent event) {
    if (event is PointerDownEvent && event.pointer != _lastPressed) {
      widget.reader
        ..read(null, ChartReadSource.touch)
        ..endFocusReading();
    }
  }
}

/// What drags to read: a mouse reads by resting, and a trackpad scrolls.
const Set<PointerDeviceKind> _touchDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.unknown,
};

/// A finger that came down at [origin].
class _Press {
  new(this.pointer, this.origin);

  final int pointer;
  final Offset origin;
  bool hasMoved = false;
}

/// A drag of the first finger whose way starts longer across than down.
///
/// Any other way gives the finger up for good, so the page can scroll. With no
/// other recognizer on the page this one wins before the finger moves; it then
/// still calls back only once the way is known to go sideways.
class _SidewaysDrag extends HorizontalDragGestureRecognizer {
  new() : super(supportedDevices: _touchDevices) {
    onlyAcceptDragOnThreshold = true;
  }

  int? _pointer;
  Offset _origin = Offset.zero;

  /// Null until the finger went past the slop.
  bool? _isSideways;

  // A drag recognizer takes any pointer event here, its base only a down.
  @override
  bool isPointerAllowed(PointerEvent event) =>
      _pointer == null && super.isPointerAllowed(event as PointerDownEvent);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _pointer = event.pointer;
    _origin = event.position;
    _isSideways = null;
    super.addAllowedPointer(event);
  }

  // The default rejects every pointer the recognizer tracks.
  @override
  void handleNonAllowedPointer(PointerDownEvent event) {}

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent && _isSideways == null) {
      _isSideways = _wayOf(event);
      if (_isSideways == false) {
        resolvePointer(event.pointer, GestureDisposition.rejected);
        // Already won with no other recognizer, it keeps the finger, unused.
        if (_pointer == null) return;
      }
    }
    super.handleEvent(event);
  }

  bool? _wayOf(PointerMoveEvent event) {
    final way = event.position - _origin;
    final across = way.dx.abs();
    final down = way.dy.abs();
    final slop = computeHitSlop(event.kind, gestureSettings);
    if (across <= slop && down <= slop) return null;
    return across > down;
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) => _isSideways ?? false;

  @override
  void didStopTrackingLastPointer(int pointer) {
    _pointer = null;
    super.didStopTrackingLastPointer(pointer);
  }
}
