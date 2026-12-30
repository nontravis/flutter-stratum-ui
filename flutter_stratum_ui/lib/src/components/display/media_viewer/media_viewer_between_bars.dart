import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/gestures.dart' show VelocityTracker;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_gestures.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Builds a page's content for [room], the height between the viewer's bars;
/// [middle] is how far under the top bar the side buttons' middle lies.
typedef MediaViewerFittedBuilder = Widget Function(
  BuildContext context, {
  required double room,
  required double middle,
});

/// Centers [child] between the viewer's bars, shown or hidden, and scrolls one
/// that does not fit there over the whole window.
///
/// The bars' room is scroll padding, as on a text page, so every part scrolls
/// clear of them, however little they leave free. A control that takes focus
/// scrolls out from under them on its own. A downward drag that started at the
/// top pulls the viewer's [MediaViewerDismiss], as on a text page.
class MediaViewerBetweenBars extends StatefulWidget {
  const new({super.key, required this.isInView, required Widget this.child})
    : builder = null;

  /// Builds a child that fits itself to what the viewer's controls leave.
  const new fitted({
    super.key,
    required this.isInView,
    required MediaViewerFittedBuilder this.builder,
  }) : child = null;

  /// Whether the page is the item in view; another one keeps the room it had,
  /// so a neighbor's caption never moves it.
  final bool isInView;

  final Widget? child;

  final MediaViewerFittedBuilder? builder;

  @override
  State<MediaViewerBetweenBars> createState() => _MediaViewerBetweenBarsState();
}

class _MediaViewerBetweenBarsState extends State<MediaViewerBetweenBars> {
  final _scroll = ScrollController();

  /// Stands in for the chrome of a page shown outside a viewer.
  final _noChrome = MediaViewerChromeExtents();

  /// The room the bars take, as of the last time the page was in view.
  EdgeInsets? _room;

  /// The padding the page scrolls clear of now.
  EdgeInsets _padding = EdgeInsets.zero;

  final _pointers = <int>{};

  /// The speed of the lone finger down, which ends a pull.
  VelocityTracker? _finger;

  /// Whether the drag started at the top, so it may pull the viewer away.
  bool _isPullAllowed = false;

  /// The viewer's dismiss drag this page pulls now, else null.
  MediaViewerDismissState? _dismissing;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_showFocused);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_showFocused);
    _dismissing?.cancel();
    _scroll.dispose();
    _noChrome.dispose();
    super.dispose();
  }

  /// Scrolls the control that took focus clear of the bars, since the focus
  /// itself scrolls it no further than into the window.
  void _showFocused() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted || !_scroll.hasClients) return;
    final owner = focused
        .findAncestorStateOfType<_MediaViewerBetweenBarsState>();
    if (!identical(owner, this)) return;
    final box = focused.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final viewport = RenderAbstractViewport.of(box);
    final atTop = viewport.getOffsetToReveal(box, 0).offset - _padding.top;
    final atBottom =
        viewport.getOffsetToReveal(box, 1).offset + _padding.bottom;
    final position = _scroll.position;
    final target = clampDouble(
      clampDouble(
        position.pixels,
        math.min(atTop, atBottom),
        math.max(atTop, atBottom),
      ),
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target != position.pixels) position.jumpTo(target);
  }

  /// Runs before [_onPointerDown], for a press on the content alone.
  void _onContentDown(PointerDownEvent event) => _isPullAllowed =
      _scroll.position.pixels <= _scroll.position.minScrollExtent;

  void _onPointerDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    if (_pointers.length == 1) {
      _finger = VelocityTracker.withKind(event.kind)
        ..addPosition(event.timeStamp, event.position);
      return;
    }
    _isPullAllowed = false;
    _dismissing?.cancel();
    _dismissing = null;
  }

  void _onPointerMove(PointerMoveEvent event) =>
      _finger?.addPosition(event.timeStamp, event.position);

  void _onPointerEnd(PointerEvent event) {
    _pointers.remove(event.pointer);
    _isPullAllowed = false;
    final dismiss = _dismissing;
    _dismissing = null;
    if (event is PointerCancelEvent) {
      dismiss?.cancel();
    } else {
      dismiss?.release(_finger?.getVelocity().pixelsPerSecond.dy ?? 0);
    }
  }

  /// Takes the part of the drag's [offset], positive downward, that pulls the
  /// viewer or takes a pull back, and returns it.
  double _takeDrag(ScrollMetrics metrics, double offset) {
    final pulled = _dismissing;
    if (pulled != null && offset < 0) {
      final back = math.max(offset, -pulled.offset.value);
      pulled.dragBy(back);
      return back;
    }
    final past = offset - (metrics.pixels - metrics.minScrollExtent);
    if (!_isPullAllowed || past <= 0) return 0;
    final dismiss = _dismissing ??= _grabDismiss();
    if (dismiss == null) return 0;
    dismiss.dragBy(past);
    return past;
  }

  MediaViewerDismissState? _grabDismiss() {
    final dismiss = context.findAncestorStateOfType<MediaViewerDismissState>();
    return dismiss != null && dismiss.grab() ? dismiss : null;
  }

  @override
  Widget build(BuildContext context) {
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    final insets = MediaQuery.viewPaddingOf(context);
    return ValueListenableBuilder(
      valueListenable: viewer?.chromeExtents ?? _noChrome,
      builder: (context, extents, child) {
        if (widget.isInView || _room == null) _room = extents;
        final room = _room!;
        _padding = EdgeInsets.fromLTRB(
          insets.left,
          room.top,
          insets.right,
          math.max(room.bottom, insets.bottom),
        );
        return LayoutBuilder(
          // Outside the scroll view, whose content hears no second finger
          // while a first one drags it.
          builder: (context, constraints) => Listener(
            onPointerDown: _onPointerDown,
            onPointerMove: _onPointerMove,
            onPointerUp: _onPointerEnd,
            onPointerCancel: _onPointerEnd,
            child: SingleChildScrollView(
              controller: _scroll,
              physics: MediaViewerHandOffPhysics(_takeDrag),
              // Inside the scroll view, where a press on its scrollbar never
              // comes, so a drag of the thumb pulls nothing.
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: _onContentDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: _padding,
                    child: switch (widget.builder) {
                      final builder? => Center(
                        child: builder(
                          context,
                          room: math.max(
                            0,
                            constraints.maxHeight - _padding.vertical,
                          ),
                          middle:
                              (constraints.maxHeight +
                                      insets.top -
                                      insets.bottom) /
                                  2 -
                              _padding.top,
                        ),
                      ),
                      null => child,
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: Center(child: widget.child),
    );
  }
}
