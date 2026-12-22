import 'dart:async' show unawaited;
import 'dart:convert' show Utf8Decoder, utf8;
import 'dart:math' as math;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/gestures.dart'
    show
        DragStartBehavior,
        GestureBinding,
        PointerDeviceKind,
        PointerScrollEvent,
        PointerSignalEvent,
        VelocityTracker;
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most bytes of a text file the text page lays out.
const int kMediaViewerTextMaxBytes = 512 * 1024;

/// The bytes validated at a time, so no string of the whole file is built.
const int _checkChunkBytes = 64 * 1024;

/// The text a text page shows: a file's whole text, or its start.
class MediaViewerTextContent {
  const new({required this.text, required this.isCut});

  final String text;

  /// Whether the file is over [kMediaViewerTextMaxBytes], so [text] is only
  /// its start.
  final bool isCut;

  /// The content of [bytes]; null when they are not valid UTF-8 anywhere.
  ///
  /// A file over the cap is cut back to the last whole character.
  static MediaViewerTextContent? read(Uint8List bytes) {
    final isCut = bytes.length > kMediaViewerTextMaxBytes;
    var end = bytes.length;
    try {
      if (isCut) {
        _check(bytes);
        end = kMediaViewerTextMaxBytes;
        // A continuation byte at the cut belongs to a character past it.
        while (end > 0 && bytes[end] & 0xC0 == 0x80) {
          end--;
        }
      }
      return MediaViewerTextContent(
        text: utf8.decode(Uint8List.sublistView(bytes, 0, end)),
        isCut: isCut,
      );
    } on FormatException {
      return null;
    }
  }

  /// Throws a [FormatException] when [bytes] are not valid UTF-8.
  static void _check(Uint8List bytes) {
    final sink = const Utf8Decoder().startChunkedConversion(_DiscardSink());
    for (var start = 0; start < bytes.length; start += _checkChunkBytes) {
      final end = math.min(start + _checkChunkBytes, bytes.length);
      sink.addSlice(bytes, start, end, false);
    }
    sink.close();
  }
}

class _DiscardSink implements Sink<String> {
  @override
  void add(String data) {}

  @override
  void close() {}
}

/// A text file as plain, selectable text that scrolls, on the dark theme's
/// ground.
///
/// A vertical drag scrolls first. What the scroll cannot use pans a zoomed
/// page, and at 1× a downward drag that started at the top pulls the viewer's
/// [MediaViewerDismiss].
class MediaViewerTextPage extends StatefulWidget {
  const new({
    super.key,
    required this.content,
    required this.scroll,
    required this.tooLongLabel,
    this.zoom,
    this.handOff,
    this.onTap,
  });

  final MediaViewerTextContent content;

  /// Scrolls the text; the zoom around the page reads it for keys and wheel.
  final ScrollController scroll;

  /// The line after a text cut short.
  final String tooLongLabel;

  /// The zoom around the page; null on a page that is not in view.
  final MediaViewerZoomController? zoom;

  /// The pager a sideways drag on the text goes to.
  final MediaViewerHandOff? handOff;

  /// Runs on a tap on the text, which the selection would else keep.
  final VoidCallback? onTap;

  @override
  State<MediaViewerTextPage> createState() => _MediaViewerTextPageState();
}

class _MediaViewerTextPageState extends State<MediaViewerTextPage> {
  /// Holds a selection's focus without adding a Tab stop to the viewer.
  final _selectionFocus = FocusNode(skipTraversal: true);

  final _selection = GlobalKey<SelectionAreaState>();
  final _pointers = <int>{};

  /// The pager a sideways drag moves now, else null.
  MediaViewerHandOff? _pager;
  VelocityTracker? _finger;

  /// Whether the drag started at the top, so it may pull the viewer away.
  bool _isPullAllowed = false;

  MediaViewerDismissState? _dismissing;

  @override
  void dispose() {
    _dismissing?.cancel();
    _releasePager(0);
    widget.zoom?.isSelecting = false;
    _selectionFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    final content = widget.content;
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: theme.color.background.defaults.normal,
      ),
      child: Listener(
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerEnd,
        onPointerCancel: _onPointerEnd,
        child: ListViewLayout.builder(
          controller: widget.scroll,
          // A short text takes the drag too, so only a downward one closes.
          physics: _HandOffPhysics(
            _takeDrag,
            parent: const AlwaysScrollableScrollPhysics(),
          ),
          // The viewer's arrow keys scroll it, so it adds no Tab stop.
          focusable: false,
          itemCount: 1,
          itemBuilder: (context, _) => _body(context, theme, content),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    StratumTheme theme,
    MediaViewerTextContent content,
  ) {
    final style = StratumTextStyle.body.s14.darkTheme;
    // The wheel with Ctrl or Cmd zooms; taking it here, below the list, keeps
    // the list from scrolling on it.
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerSignal: _onSignal,
      child: Padding(
        // The vertical room lets both ends scroll clear of the chrome.
        padding: EdgeInsets.symmetric(
          horizontal: theme.space.lg,
          vertical: theme.space.xl6,
        ),
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: theme.space.lg,
          children: [
            Semantics(
              container: true,
              child: Listener(
                onPointerDown: _onTextDown,
                onPointerUp: (_) => widget.zoom?.isSelecting = false,
                onPointerCancel: (_) => widget.zoom?.isSelecting = false,
                child: SelectionArea(
                  key: _selection,
                  focusNode: _selectionFocus,
                  child: _textGestures(
                    // The text takes the selection style's cursor.
                    DefaultSelectionStyle.merge(
                      mouseCursor: SystemMouseCursors.text,
                      child: Text(
                        content.text,
                        style: style.colorPrimary.build(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (content.isCut)
              Semantics(
                container: true,
                child: Text(
                  widget.tooLongLabel,
                  textAlign: TextAlign.center,
                  style: style.colorSecondary.build(context),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    if (_pointers.length == 1) {
      _finger = VelocityTracker.withKind(event.kind)
        ..addPosition(event.timeStamp, event.position);
      final scroll = widget.scroll;
      _isPullAllowed =
          scroll.hasClients &&
          scroll.position.pixels <= scroll.position.minScrollExtent;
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
      return;
    }
    dismiss?.release(_finger?.getVelocity().pixelsPerSecond.dy ?? 0);
  }

  /// Moves a zoomed page sideways, and past its bound the pager, as a drag
  /// on a picture does.
  void _onSideways(DragUpdateDetails details) {
    final zoom = widget.zoom;
    final pager = _pager ??= widget.handOff;
    if (pager == null) return;
    if (zoom == null) {
      pager.drag(details.delta.dx);
      return;
    }
    var dx = details.delta.dx * zoom.scale;
    if (pager.isDisplaced) dx = pager.drag(dx);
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
    if (past < 0 || !_isPullAllowed) return 0;
    final dismiss = _dismissing ??= _grabDismiss();
    if (dismiss == null) return 0;
    dismiss.dragBy(past);
    return past;
  }

  MediaViewerDismissState? _grabDismiss() {
    final dismiss = context.findAncestorStateOfType<MediaViewerDismissState>();
    return dismiss != null && dismiss.grab() ? dismiss : null;
  }

  /// Sits inside the selection, whose recognizers would else take the tap
  /// that toggles the chrome and the sideways drag that pages.
  Widget _textGestures(Widget text) => GestureDetector(
    excludeFromSemantics: true,
    onTap: () {
      _selection.currentState?.selectableRegion.clearSelection();
      widget.onTap?.call();
    },
    child: GestureDetector(
      excludeFromSemantics: true,
      // A mouse drag selects, so only a finger or a pen pages.
      supportedDevices: const {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      },
      dragStartBehavior: DragStartBehavior.down,
      onHorizontalDragUpdate: _onSideways,
      onHorizontalDragEnd: (details) => _releasePager(
        details.velocity.pixelsPerSecond.dx * (widget.zoom?.scale ?? 1),
      ),
      onHorizontalDragCancel: () => _releasePager(0),
      child: text,
    ),
  );

  /// A mouse drag on the text selects it, so it closes nothing.
  void _onTextDown(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse) widget.zoom?.isSelecting = true;
  }

  void _onSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final keyboard = HardwareKeyboard.instance;
    if (!keyboard.isControlPressed && !keyboard.isMetaPressed) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {});
  }
}

/// How far a drag may differ from the pan before the rest goes to the pager.
const double _panTolerance = 1e-3;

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
