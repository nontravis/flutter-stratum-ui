import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, internal;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';

/// Turns pointers over [child], a plot, into items of [reader].
///
/// A mouse reads the item it rests on until it leaves. A finger or a pen reads
/// by a tap, which its parents hear too, and by a sideways drag; what it read
/// stays until a press elsewhere or a scroll of the page.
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

  /// The scroll views above, while an item a finger read stays; else null.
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
    final canRead = widget.reader.canRead;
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
        },
        child: MouseRegion(
          opaque: false,
          cursor: canRead ? SystemMouseCursors.basic : MouseCursor.defer,
          onEnter: _handleEnter,
          onHover: _handleHover,
          onExit: _handleExit,
          child: widget.child,
        ),
      ),
    );
  }

  /// Reads the item at [local], and ticks when a finger reaches a new one.
  void _read(Offset local, ChartReadSource source) {
    final size = context.size!;
    final reader = widget.reader;
    final index = reader.indexAt(
      widget.isMirrored ? Offset(size.width - local.dx, local.dy) : local,
      size,
    );
    final isNew = index != null && index != reader.value.read;
    if (isNew && source == ChartReadSource.touch) {
      unawaited(HapticFeedback.selectionClick());
    }
    reader.read(index, source);
  }

  void _handleEnter(PointerEnterEvent event) {
    _isMouseInside = true;
    _handleHover(event);
  }

  void _handleExit(PointerExitEvent event) {
    _isMouseInside = false;
    widget.reader.read(null, ChartReadSource.mouse);
  }

  // A pen that hovers is told here too; it reads as a finger does.
  void _handleHover(PointerEvent event) {
    if (event.kind == PointerDeviceKind.mouse) {
      _read(event.localPosition, ChartReadSource.mouse);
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
    if (!press.hasMoved) _read(event.localPosition, ChartReadSource.touch);
  }

  void _handleDragStart(DragStartDetails details) {
    _isDragging = true;
    _syncWatch();
    _read(details.localPosition, ChartReadSource.touch);
  }

  void _handleDragUpdate(DragUpdateDetails details) =>
      _read(details.localPosition, ChartReadSource.touch);

  void _handleDragEnd(DragEndDetails details) {
    _isDragging = false;
    _syncWatch();
  }

  /// Watches for what ends the item a finger read, once the finger is up.
  void _syncWatch() {
    final reader = widget.reader;
    final isKept =
        !_isDragging &&
        reader.isOwnReading &&
        reader.value.source == ChartReadSource.touch;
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
      widget.reader.read(null, ChartReadSource.touch);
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
