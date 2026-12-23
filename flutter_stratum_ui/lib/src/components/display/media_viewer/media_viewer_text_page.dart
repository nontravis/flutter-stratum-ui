import 'dart:async' show unawaited;
import 'dart:collection' show SplayTreeMap;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart'
    show
        Drag,
        GestureBinding,
        PointerDeviceKind,
        PointerScrollEvent,
        PointerSignalEvent,
        TapGestureRecognizer,
        VelocityTracker,
        kDoubleTapSlop,
        kDoubleTapTimeout,
        kPrecisePointerHitSlop,
        kPrimaryButton;
import 'package:flutter/rendering.dart'
    show ClearSelectionEvent, SelectedContent, SelectionEvent, SelectionResult;
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_block_list.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_touch_recognizer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A text file as plain, selectable text that scrolls, on the dark theme's
/// ground, laid out only near the screen.
///
/// One finger scrolls or pages, by the way it first moves, and two fingers
/// always zoom. What the scroll cannot use pans a zoomed page, and at 1× a
/// downward drag that started at the top pulls the viewer's
/// [MediaViewerDismiss].
class MediaViewerTextPage extends StatefulWidget {
  const new({
    super.key,
    required this.blocks,
    required this.scroll,
    required this.chrome,
    this.tooLongLabel,
    this.zoom,
    this.handOff,
    this.onTap,
    this.onMultiClick,
  });

  /// The text in pieces that lay out alone; one that ends a line ends in a
  /// line feed, and one cut inside a long line does not.
  final List<String> blocks;

  /// Scrolls the text; the zoom around the page reads it for keys and wheel.
  final ScrollController scroll;

  /// The room the viewer's chrome takes, which both ends scroll clear of.
  final ValueListenable<EdgeInsets> chrome;

  /// The line after a text cut short; null for a whole text.
  final String? tooLongLabel;

  /// The zoom around the page; null on a page that is not in view.
  final MediaViewerZoomController? zoom;

  /// The pager a sideways drag on the text goes to.
  final MediaViewerHandOff? handOff;

  /// Runs on a tap on the text, which the selection would else keep.
  final VoidCallback? onTap;

  /// Runs on the second and third click of a row, which select, after
  /// [onTap] ran for the first.
  final VoidCallback? onMultiClick;

  @override
  State<MediaViewerTextPage> createState() => _MediaViewerTextPageState();
}

class _MediaViewerTextPageState extends State<MediaViewerTextPage> {
  /// Holds a selection's focus without adding a Tab stop to the viewer.
  final _selectionFocus = FocusNode(skipTraversal: true);

  final _selection = GlobalKey<SelectionAreaState>();
  late final _joined = _JoinedSelection(_selectedText);

  /// The selections of the blocks built now, by place.
  final _built = SplayTreeMap<int, SelectionContainerDelegate>();

  final _pointers = <int>{};

  /// The pager a sideways drag moves now, else null.
  MediaViewerHandOff? _pager;
  VelocityTracker? _finger;

  /// Whether the drag started at the top, so it may pull the viewer away.
  bool _isPullAllowed = false;

  MediaViewerDismissState? _dismissing;

  /// Where a lone finger came down; null once a second one has.
  Offset? _press;

  /// Where the one-finger drag's travel counts from, and its last place.
  Offset _dragOrigin = Offset.zero;
  Offset _dragAt = Offset.zero;

  /// The way the one-finger drag first moved; null until it has.
  Axis? _dragAxis;

  /// Stops a fling while a finger rests, and the drag that then scrolls.
  ScrollHoldController? _hold;
  Drag? _drag;

  /// Whether the finger down stopped a fling, so its tap does nothing else.
  bool _didStopFling = false;

  /// The point of the page a pinch took hold of; null while none runs.
  Offset? _pinched;

  /// The last mouse press, and how many came in a row at one spot.
  PointerDownEvent? _click;
  int _clicks = 0;

  /// The pointer that last pressed the button after the text, whose click is
  /// no click on the text.
  int? _buttonPress;

  /// The chrome's room as of the last time this page was in view, so another
  /// item's caption or title never moves this text.
  EdgeInsets? _room;

  @override
  void didUpdateWidget(MediaViewerTextPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zoom == null || widget.zoom != null) return;
    oldWidget.zoom?.isSelecting = false;
    // The page left the view; its handles and its copy key must not stay.
    WidgetsBinding.instance.addPostFrameCallback((_) => _clearSelection());
  }

  @override
  void dispose() {
    _dismissing?.cancel();
    _releasePager(0);
    widget.zoom?.isSelecting = false;
    _selectionFocus.dispose();
    _joined.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: theme.color.background.defaults.normal,
      ),
      child: Listener(
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerEnd,
        onPointerCancel: _onPointerEnd,
        child: SelectionArea(
          key: _selection,
          focusNode: _selectionFocus,
          child: SelectionContainer(
            delegate: _joined,
            child: _touches(
              context,
              ValueListenableBuilder(
                valueListenable: widget.chrome,
                builder: (context, chrome, _) {
                  if (widget.zoom != null || _room == null) _room = chrome;
                  return _list(context, theme, _room!);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Takes every finger on the page. It sits inside the selection, whose
  /// recognizers would else take the tap that toggles the chrome and the
  /// sideways drag that pages.
  Widget _touches(BuildContext context, Widget child) {
    const fingers = {
      PointerDeviceKind.touch,
      PointerDeviceKind.stylus,
      PointerDeviceKind.invertedStylus,
    };
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        MediaViewerTouchRecognizer:
            GestureRecognizerFactoryWithHandlers<MediaViewerTouchRecognizer>(
              () => MediaViewerTouchRecognizer(
                debugOwner: this,
                supportedDevices: fingers,
              ),
              (recognizer) => recognizer
                ..useSettings(MediaQuery.maybeGestureSettingsOf(context))
                // The scrollbar keeps the finger that drags its thumb.
                ..canShare = ((event) => !_isOnBar(event.position))
                ..onSharedPinch = _takeBackLongPress
                ..onStart = _onTouchStart
                ..onUpdate = _onTouchUpdate
                ..onEnd = _onTouchEnd,
            ),
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              () => TapGestureRecognizer(
                debugOwner: this,
                supportedDevices: fingers,
              ),
              (recognizer) => recognizer
                ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
                ..onTap = _onTap,
            ),
      },
      child: child,
    );
  }

  Widget _list(BuildContext context, StratumTheme theme, EdgeInsets room) {
    final sides = MediaQuery.viewPaddingOf(context);
    final gap = theme.space.lg;
    final tooLongLabel = widget.tooLongLabel;
    final style = StratumTextStyle.body.s14.darkTheme;
    final last = widget.blocks.length - (tooLongLabel == null ? 1 : 0);
    // The chrome's room already holds the top and bottom insets.
    return ScrollConfiguration(
      // [MediaViewerTouchRecognizer] owns the fingers, so the list drags by a
      // trackpad only. A `ListViewLayout` takes the theme's drag devices and
      // offers no other, so this list resolves the same behavior itself.
      behavior: resolveScrollBehavior(
        context,
        // The viewer draws the bar outside the zoom.
        scrollbars: false,
      ).copyWith(dragDevices: const {PointerDeviceKind.trackpad}),
      child: MediaViewerBlockList.builder(
        controller: widget.scroll,
        physics: _HandOffPhysics(
          _takeDrag,
          parent: const AlwaysScrollableScrollPhysics(),
        ),
        // The chrome's room already holds the top and bottom insets.
        padding: EdgeInsets.zero,
        itemCount: last + 1,
        itemBuilder: (context, index) => Listener(
          behavior: HitTestBehavior.opaque,
          onPointerSignal: _onSignal,
          child: Padding(
            padding: EdgeInsets.only(
              left: sides.left + gap,
              right: sides.right + gap,
              top: index == 0 ? room.top + gap : 0,
              bottom: index == last
                  ? math.max(room.bottom, sides.bottom) + gap
                  : 0,
            ),
            child: index < widget.blocks.length
                ? _block(context, index, style)
                : Padding(
                    padding: EdgeInsets.only(top: gap),
                    child: _cutEnd(context, theme, tooLongLabel!),
                  ),
          ),
        ),
      ),
    );
  }

  /// The end of a text cut short: the line that says so, then the Open with
  /// button when the viewer lists one.
  Widget _cutEnd(
    BuildContext context,
    StratumTheme theme,
    String tooLongLabel,
  ) {
    final openWith = MediaViewerFilePage.openWithOf(context);
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.md,
      children: [
        Semantics(
          container: true,
          child: Text(
            tooLongLabel,
            textAlign: TextAlign.center,
            style: StratumTextStyle.body.s14.darkTheme.colorSecondary.build(
              context,
            ),
          ),
        ),
        if (openWith != null)
          Listener(
            onPointerDown: (event) => _buttonPress = event.pointer,
            child: SelectionContainer.disabled(child: openWith),
          ),
      ],
    );
  }

  Widget _block(BuildContext context, int index, StratumTextStyle style) {
    final text = widget.blocks[index];
    return Listener(
      onPointerDown: _onTextDown,
      onPointerUp: (_) => widget.zoom?.isSelecting = false,
      onPointerCancel: (_) => widget.zoom?.isSelecting = false,
      child: _SelectableBlock(
        index: index,
        built: _built,
        child: Semantics(
          container: true,
          // The text takes the selection style's cursor.
          child: DefaultSelectionStyle.merge(
            mouseCursor: SystemMouseCursors.text,
            child: Text(
              // The next block starts the next line on its own.
              _endsLine(text) ? text.substring(0, text.length - 1) : text,
              style: style.colorPrimary.build(context),
            ),
          ),
        ),
      ),
    );
  }

  static bool _endsLine(String block) => block.endsWith('\n');

  /// The selected text, with the line ends between blocks that no block draws;
  /// null when nothing is selected.
  String? _selectedText() {
    final parts = {
      for (final MapEntry(key: index, value: block) in _built.entries)
        index: ?block.getSelectedContent()?.plainText,
    };
    if (parts.isEmpty) return null;
    final last = parts.keys.last;
    final joined = StringBuffer();
    // A blank block between two selected ones selects nothing of its own.
    for (var index = parts.keys.first; index <= last; index++) {
      joined.write(parts[index] ?? '');
      if (index < last && _endsLine(widget.blocks[index])) joined.write('\n');
    }
    return joined.toString();
  }

  void _clearSelection() =>
      _selection.currentState?.selectableRegion.clearSelection();

  /// Drops what a long press selected, and keeps that press, which goes on
  /// until its finger lifts, from selecting during the pinch.
  void _takeBackLongPress() {
    _clearSelection();
    _joined.isHeld = true;
  }

  void _onTap() {
    if (_didStopFling) return;
    _clearSelection();
    widget.onTap?.call();
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    if (_pointers.length == 1) {
      _finger = VelocityTracker.withKind(event.kind)
        ..addPosition(event.timeStamp, event.position);
      _press = event.position;
      final scroll = widget.scroll;
      _isPullAllowed =
          scroll.hasClients &&
          scroll.position.pixels <= scroll.position.minScrollExtent;
      if (event.kind == PointerDeviceKind.mouse) {
        final isOnButton = event.pointer == _buttonPress;
        if (!isOnButton && !_isOnBar(event.position)) _countClick(event);
      } else if (scroll.hasClients) {
        _didStopFling = scroll.position.isScrollingNotifier.value;
        _hold = scroll.position.hold(() => _hold = null);
      }
      return;
    }
    _press = null;
    _isPullAllowed = false;
    _dismissing?.cancel();
    _dismissing = null;
  }

  void _onPointerMove(PointerMoveEvent event) =>
      _finger?.addPosition(event.timeStamp, event.position);

  void _onPointerEnd(PointerEvent event) {
    _pointers.remove(event.pointer);
    _isPullAllowed = false;
    if (_pointers.isEmpty) {
      _hold?.cancel();
      _joined.isHeld = false;
    }
    final dismiss = _dismissing;
    _dismissing = null;
    if (event is PointerCancelEvent) {
      dismiss?.cancel();
      _drag?.cancel();
      _releasePager(0);
      return;
    }
    dismiss?.release(_finger?.getVelocity().pixelsPerSecond.dy ?? 0);
  }

  /// Whether a press at [global] belongs to the scrollbar over the text.
  bool _isOnBar(Offset global) =>
      context.findAncestorStateOfType<MediaViewerScrollbarState>()?.holds(
        global,
      ) ??
      false;

  void _countClick(PointerDownEvent event) {
    final last = _click;
    final isNext =
        last != null &&
        event.timeStamp - last.timeStamp < kDoubleTapTimeout &&
        (event.position - last.position).distance <= kDoubleTapSlop;
    _clicks = isNext ? _clicks + 1 : 1;
    _click = event;
    GestureBinding.instance.pointerRouter.addRoute(event.pointer, _endClick);
  }

  /// Reads a click as a tap. The selection keeps the mouse, for its double,
  /// triple, and shift click, so no recognizer here may compete for it. The
  /// route runs after every listener, so the viewer has heard the release.
  void _endClick(PointerEvent event) {
    if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
    GestureBinding.instance.pointerRouter.removeRoute(event.pointer, _endClick);
    if (!mounted || event is PointerCancelEvent) return;
    final press = _click;
    if (press == null || press.buttons != kPrimaryButton) return;
    if ((event.position - press.position).distance > kPrecisePointerHitSlop) {
      return;
    }
    if (_clicks > 1) {
      widget.onMultiClick?.call();
    } else if (!HardwareKeyboard.instance.isShiftPressed) {
      widget.onTap?.call();
    }
  }

  void _onTouchStart(ScaleStartDetails details) {
    if (details.pointerCount > 1) {
      final zoom = widget.zoom?..startGesture();
      final at = _toViewport(details.focalPoint);
      if (at != null) _pinched = zoom?.transformation.toScene(at);
      return;
    }
    _dragAxis = null;
    _dragAt = details.focalPoint;
    // The finger a pinch left behind counts from where it is.
    _dragOrigin = _press ?? details.focalPoint;
  }

  void _onTouchUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount > 1) {
      _pinch(details);
      return;
    }
    final moved = details.focalPoint - _dragOrigin;
    if (moved == Offset.zero) return;
    final delta = details.focalPoint - _dragAt;
    _dragAt = details.focalPoint;
    final isFirst = _dragAxis == null;
    final axis = _dragAxis ??= moved.dx.abs() > moved.dy.abs()
        ? Axis.horizontal
        : Axis.vertical;
    switch (axis) {
      case Axis.horizontal:
        // The first move carries the travel the recognizer's slop kept back.
        _dragSideways(isFirst ? moved.dx : delta.dx);
      case Axis.vertical:
        _dragScroll(details, delta.dy / _scale);
    }
  }

  void _onTouchEnd(ScaleEndDetails details) {
    if (_pinched != null) {
      _pinched = null;
      widget.zoom?.endPinch();
      return;
    }
    final velocity = details.velocity.pixelsPerSecond;
    _releasePager(velocity.dx);
    final speed = velocity.dy / _scale;
    _drag?.end(
      DragEndDetails(
        velocity: Velocity(pixelsPerSecond: Offset(0, speed)),
        primaryVelocity: speed,
      ),
    );
  }

  double get _scale => widget.zoom?.scale ?? 1;

  Offset? _toViewport(Offset global) => context
      .findAncestorStateOfType<MediaViewerZoomState>()
      ?.toViewport(global);

  /// Zooms by the fingers' span, and keeps the point they took hold of
  /// between them as far as the bounds allow.
  void _pinch(ScaleUpdateDetails details) {
    final zoom = widget.zoom;
    final pinched = _pinched;
    final at = _toViewport(details.focalPoint);
    if (zoom == null || pinched == null || at == null) return;
    zoom.updatePinch(details.scale, at);
    final shown = MatrixUtils.transformPoint(
      zoom.transformation.value,
      pinched,
    );
    zoom.panBy(at - shown);
  }

  /// Scrolls by [dy] of the text's own pixels, through [_takeDrag].
  void _dragScroll(ScaleUpdateDetails details, double dy) {
    if (!widget.scroll.hasClients) return;
    _drag ??= widget.scroll.position.drag(
      DragStartDetails(
        globalPosition: details.focalPoint,
        sourceTimeStamp: details.sourceTimeStamp,
      ),
      () => _drag = null,
    );
    _drag?.update(
      DragUpdateDetails(
        globalPosition: details.focalPoint,
        sourceTimeStamp: details.sourceTimeStamp,
        delta: Offset(0, dy),
        primaryDelta: dy,
      ),
    );
  }

  /// Moves a zoomed page sideways by [moved], and past its bound the pager,
  /// as a drag on a picture does.
  void _dragSideways(double moved) {
    final zoom = widget.zoom;
    final pager = _pager ??= widget.handOff;
    if (pager == null) return;
    if (zoom == null) {
      pager.drag(moved);
      return;
    }
    final dx = pager.isDisplaced ? pager.drag(moved) : moved;
    final before = zoom.transformation.value.getTranslation().x;
    zoom.panBy(Offset(dx, 0));
    final rest = dx - (zoom.transformation.value.getTranslation().x - before);
    if (rest.abs() > _panTolerance) pager.drag(rest);
  }

  void _releasePager(double velocityX) {
    final pager = _pager;
    _pager = null;
    if (pager != null) unawaited(pager.release(velocityX));
  }

  /// Takes the part of the drag's [offset], positive downward, that the
  /// scroll cannot use, and returns it.
  double _takeDrag(ScrollMetrics metrics, double offset) {
    final pulled = _dismissing;
    if (pulled != null && offset < 0) {
      final back = math.max(offset, -pulled.offset.value);
      pulled.dragBy(back);
      return back;
    }
    final past = offset > 0
        ? math.max(0.0, offset - (metrics.pixels - metrics.minScrollExtent))
        : math.min(0.0, offset + (metrics.maxScrollExtent - metrics.pixels));
    if (past == 0) return 0;
    final zoom = widget.zoom;
    if (zoom != null && zoom.isZoomed) {
      zoom.panBy(Offset(0, past * zoom.scale));
      return past;
    }
    // The scrollbar's thumb drags through here too, and never closes.
    if (past < 0 || !_isPullAllowed || _drag == null) return 0;
    final dismiss = _dismissing ??= _grabDismiss();
    if (dismiss == null) return 0;
    dismiss.dragBy(past);
    return past;
  }

  MediaViewerDismissState? _grabDismiss() {
    final dismiss = context.findAncestorStateOfType<MediaViewerDismissState>();
    return dismiss != null && dismiss.grab() ? dismiss : null;
  }

  /// A mouse drag on the text selects it, so it closes nothing.
  void _onTextDown(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse) widget.zoom?.isSelecting = true;
  }

  /// Runs below the list, whose own scroll would else take a wheel that zooms
  /// or pages.
  void _onSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    context.findAncestorStateOfType<MediaViewerZoomState>()?.claimWheel(event);
  }
}

/// How far a drag may differ from the pan before the rest goes to the pager.
const double _panTolerance = 1e-3;

/// One block's own selection, listed in [built] while the block is mounted.
class _SelectableBlock extends StatefulWidget {
  const new({required this.index, required this.built, required this.child});

  final int index;
  final Map<int, SelectionContainerDelegate> built;
  final Widget child;

  @override
  State<_SelectableBlock> createState() => _SelectableBlockState();
}

class _SelectableBlockState extends State<_SelectableBlock> {
  final _delegate = StaticSelectionContainerDelegate();

  @override
  void initState() {
    super.initState();
    widget.built[widget.index] = _delegate;
  }

  @override
  void dispose() {
    widget.built.remove(widget.index);
    _delegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SelectionContainer(delegate: _delegate, child: widget.child);
}

/// Gives a copy the text [_read] joins, since a selection over many texts else
/// runs them together with no line end.
class _JoinedSelection extends StaticSelectionContainerDelegate {
  new(this._read);

  final ValueGetter<String?> _read;

  /// Whether nothing may select or move an edge.
  bool isHeld = false;

  @override
  SelectionResult dispatchSelectionEvent(SelectionEvent event) =>
      isHeld && event is! ClearSelectionEvent
      ? SelectionResult.none
      : super.dispatchSelectionEvent(event);

  @override
  SelectedContent? getSelectedContent() {
    final text = _read();
    return text == null ? null : SelectedContent(plainText: text);
  }
}

/// Clamps at both ends, and gives [takeDrag] each drag before the scroll.
class _HandOffPhysics extends ClampingScrollPhysics {
  const new(this.takeDrag, {super.parent});

  final double Function(ScrollMetrics metrics, double offset) takeDrag;

  @override
  _HandOffPhysics applyTo(ScrollPhysics? ancestor) =>
      _HandOffPhysics(takeDrag, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      super.applyPhysicsToUserOffset(
        position,
        offset - takeDrag(position, offset),
      );
}
