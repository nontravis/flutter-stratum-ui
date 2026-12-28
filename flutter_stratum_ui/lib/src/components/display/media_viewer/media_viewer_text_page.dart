import 'dart:collection' show SplayTreeMap;
import 'dart:math' as math;
import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/foundation.dart' show ValueListenable, clampDouble;
import 'package:flutter/gestures.dart'
    show
        GestureBinding,
        PointerDeviceKind,
        kDoubleTapSlop,
        kDoubleTapTimeout,
        kPrimaryButton;
import 'package:flutter/rendering.dart'
    show
        ClearSelectionEvent,
        MatrixUtils,
        RenderParagraph,
        SelectedContent,
        SelectionEdgeUpdateEvent,
        SelectionEvent,
        SelectionEventType,
        SelectionResult;
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter_stratum_ui/src/animations/shared_element/slipped_press.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_gestures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart' hide Badge;

/// A piece of a text that lays out alone.
class MediaViewerTextBlock {
  const new(this.text, {this.paragraphDirection});

  /// A piece that ends a line ends in a line feed; one cut inside a long line
  /// does not.
  final String text;

  /// The direction of the paragraph a cut splits; null when the piece reads
  /// by its own first letter.
  final TextDirection? paragraphDirection;
}

/// A text file as plain, selectable text that scrolls, on the dark theme's
/// ground, in a centered column of the theme's reading width, laid out only
/// near the screen.
///
/// One finger scrolls or pages, by the way it first moves, and two fingers
/// always zoom. What the scroll cannot use pans a zoomed page, and at 1× a
/// downward drag that started at the top pulls the viewer's
/// [MediaViewerDismiss]. Each block reads in the direction of its first letter,
/// or of its paragraph's where a cut splits one, else in the app's.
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

  /// The text in pieces that lay out alone.
  final List<MediaViewerTextBlock> blocks;

  /// Scrolls the text; the zoom around the page reads it for keys and wheel.
  final ScrollController scroll;

  /// The room the viewer's chrome takes, which both ends scroll clear of.
  final ValueListenable<EdgeInsets> chrome;

  /// The line after a text cut short; null for a whole text.
  final String? tooLongLabel;

  /// The zoom around the page; null on a page that is not in view.
  final MediaViewerZoomController? zoom;

  /// The viewer's swipe, which a sideways drag on the text goes to.
  final MediaViewerHandOff? handOff;

  /// Runs on a tap on the text, which the selection would else keep.
  final VoidCallback? onTap;

  /// Runs on the second and third click of a row, which select, after
  /// [onTap] ran for the first.
  final VoidCallback? onMultiClick;

  static final _letter = RegExp(r'\p{L}', unicode: true);

  /// The direction of the first letter of [text]; null when it has none.
  static TextDirection? directionOf(String text) {
    final letter = _letter.stringMatch(text);
    if (letter == null) return null;
    return Bidi.startsWithRtl(letter) ? TextDirection.rtl : TextDirection.ltr;
  }

  @override
  State<MediaViewerTextPage> createState() => _MediaViewerTextPageState();
}

class _MediaViewerTextPageState extends State<MediaViewerTextPage>
    with MediaViewerScrollGestures {
  /// Holds a selection's focus without adding a Tab stop to the viewer.
  final _selectionFocus = FocusNode(skipTraversal: true);

  final _selection = GlobalKey<SelectionAreaState>();
  late final _joined = _JoinedSelection(_selectedText);

  /// The selections of the blocks built now, by place.
  final _built = SplayTreeMap<int, SelectionContainerDelegate>();

  /// The last mouse press, and how many came in a row at one spot.
  PointerDownEvent? _click;

  /// How far the last mouse press slipped, on the text or on the button.
  SlippedPress? _press;
  int _clicks = 0;

  /// The pointer that last pressed the button after the text, whose click is
  /// no click on the text.
  int? _buttonPress;

  /// Whether a mouse made the last press, so it selects from the ground too.
  bool _isMousePress = false;

  @override
  ScrollController get scroll => widget.scroll;

  @override
  MediaViewerZoomController? get zoom => widget.zoom;

  @override
  MediaViewerHandOff? get handOff => widget.handOff;

  @override
  ValueListenable<EdgeInsets> get chrome => widget.chrome;

  /// A mouse selects the text instead.
  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };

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
      // The touches sit inside the selection, whose recognizers would else
      // take the tap that toggles the chrome and the sideways drag that pages.
      child: pointers(
        child: Listener(
          onPointerDown: _onPageDown,
          onPointerUp: (_) => widget.zoom?.isSelecting = false,
          onPointerCancel: (_) => widget.zoom?.isSelecting = false,
          // Keeps a click the selection leaves from the page's own tap, since
          // [_endClick] reads every click.
          child: GestureDetector(
            excludeFromSemantics: true,
            supportedDevices: const {PointerDeviceKind.mouse},
            onTap: () {},
            child: SelectionArea(
              key: _selection,
              focusNode: _selectionFocus,
              child: SelectionContainer(
                delegate: _joined,
                child: touches(
                  context,
                  onTap: _onTap,
                  child: _list(context, theme),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, StratumTheme theme) {
    final sides = MediaQuery.viewPaddingOf(context);
    final gap = theme.space.lg;
    final tooLongLabel = widget.tooLongLabel;
    final style = StratumTextStyle.body.s14.darkTheme;
    final last = widget.blocks.length - (tooLongLabel == null ? 1 : 0);
    return blocks(
      itemCount: last + 1,
      itemBuilder: (context, index, room) => Padding(
        padding: EdgeInsets.only(
          left: sides.left + gap,
          right: sides.right + gap,
          top: index == 0 ? room.top + gap : 0,
          bottom: index == last ? math.max(room.bottom, sides.bottom) + gap : 0,
        ),
        child: Center(
          heightFactor: 1,
          child: SizedBox(
            width: theme.layouts.maxWidthRead,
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
            onPointerDown: (event) {
              _buttonPress = event.pointer;
              _press = SlippedPress.of(event);
            },
            onPointerMove: (event) => _press?.moveTo(event.position),
            // Takes a click that slips before the selection does, which would
            // keep it, and gives it back to the button.
            child: GestureDetector(
              excludeFromSemantics: true,
              supportedDevices: const {PointerDeviceKind.mouse},
              onPanStart: (_) => _press?.take(),
              onPanEnd: (_) => _press?.click?.call(),
              child: SelectionContainer.disabled(child: openWith),
            ),
          ),
      ],
    );
  }

  Widget _block(BuildContext context, int index, StratumTextStyle style) {
    final MediaViewerTextBlock(:text, :paragraphDirection) =
        widget.blocks[index];
    return _SelectableBlock(
      index: index,
      built: _built,
      takesGround: () => _isMousePress,
      child: Semantics(
        container: true,
        // The text takes the selection style's cursor.
        child: DefaultSelectionStyle.merge(
          mouseCursor: SystemMouseCursors.text,
          child: Text(
            // The next block starts the next line on its own.
            _endsLine(text) ? text.substring(0, text.length - 1) : text,
            textDirection:
                paragraphDirection ?? MediaViewerTextPage.directionOf(text),
            style: style.colorPrimary.build(context),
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
      final isLineEnd = index < last && _endsLine(widget.blocks[index].text);
      if (isLineEnd) joined.write('\n');
    }
    return joined.toString();
  }

  bool get _hasSelection =>
      _joined.getSelectedContent()?.plainText.isNotEmpty ?? false;

  void _clearSelection() =>
      _selection.currentState?.selectableRegion.clearSelection();

  /// Drops what a long press selected, and keeps that press, which goes on
  /// until its finger lifts, from selecting during the pinch.
  @override
  void onSharedPinch() {
    _clearSelection();
    _joined.isHeld = true;
  }

  void _onTap() {
    _clearSelection();
    widget.onTap?.call();
  }

  @override
  void onOtherPointerDown(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    final isOnButton = event.pointer == _buttonPress;
    if (!isOnButton && !isOnBar(event.position)) _countClick(event);
  }

  @override
  void onPointersGone() => _joined.isHeld = false;

  void _countClick(PointerDownEvent event) {
    final last = _click;
    final isNext =
        last != null &&
        event.timeStamp - last.timeStamp < kDoubleTapTimeout &&
        (event.position - last.position).distance <= kDoubleTapSlop;
    _clicks = isNext ? _clicks + 1 : 1;
    _click = event;
    _press = SlippedPress.of(event);
    GestureBinding.instance.pointerRouter.addRoute(event.pointer, _endClick);
  }

  /// Reads a click as a tap. The selection keeps the mouse, for its double,
  /// triple, and shift click, so no recognizer here may compete for it. The
  /// route runs after every listener, so the viewer has heard the release.
  void _endClick(PointerEvent event) {
    _press?.moveTo(event.position);
    if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
    GestureBinding.instance.pointerRouter.removeRoute(event.pointer, _endClick);
    if (!mounted || event is PointerCancelEvent) return;
    final press = _click;
    final slip = _press;
    if (press == null || press.buttons != kPrimaryButton || slip == null) {
      return;
    }
    // A slip that selected some text is a drag.
    if (!slip.isClick || _hasSelection) return;
    if (_clicks > 1) {
      widget.onMultiClick?.call();
    } else if (!HardwareKeyboard.instance.isShiftPressed) {
      widget.onTap?.call();
    }
  }

  /// A mouse drag on the page selects its text, so it closes nothing.
  void _onPageDown(PointerDownEvent event) {
    _isMousePress = event.kind == PointerDeviceKind.mouse;
    if (_isMousePress) widget.zoom?.isSelecting = true;
  }
}

/// One block's own selection, listed in [built] while the block is mounted.
class _SelectableBlock extends StatefulWidget {
  const new({
    required this.index,
    required this.built,
    required this.takesGround,
    required this.child,
  });

  final int index;
  final Map<int, SelectionContainerDelegate> built;
  final ValueGetter<bool> takesGround;
  final Widget child;

  @override
  State<_SelectableBlock> createState() => _SelectableBlockState();
}

class _SelectableBlockState extends State<_SelectableBlock> {
  late final _delegate = _BlockSelection(
    () => widget.takesGround() ? _paragraph() : null,
  );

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

  /// The laid-out text, which a `Text` in a selection wraps in more boxes.
  RenderParagraph? _paragraph() {
    RenderParagraph? found;
    void visit(RenderObject child) {
      if (child is RenderParagraph) {
        found = child;
      } else {
        child.visitChildren(visit);
      }
    }

    context.visitChildElements((child) => visit(child.renderObject!));
    return found;
  }
}

/// Selects from the nearest line for a point beside the text of
/// [_paragraphBesideGround], where a text alone takes its own start or end.
class _BlockSelection extends StaticSelectionContainerDelegate {
  new(this._paragraphBesideGround);

  /// The block's text; null when only a point on it selects.
  final ValueGetter<RenderParagraph?> _paragraphBesideGround;

  /// How far inside its side a text takes a point as its own, in logical px.
  static const double _inset = 0.5;

  @override
  SelectionResult dispatchSelectionEvent(SelectionEvent event) =>
      super.dispatchSelectionEvent(
        event is SelectionEdgeUpdateEvent ? _onNearestLine(event) : event,
      );

  SelectionEdgeUpdateEvent _onNearestLine(SelectionEdgeUpdateEvent event) {
    final paragraph = _paragraphBesideGround();
    if (paragraph == null) return event;
    final toGlobal = paragraph.getTransformTo(null);
    final toText = Matrix4.tryInvert(toGlobal);
    // A block scrolled away but kept for its selection has no place.
    if (toText == null) return event;
    final lines = _linesOf(paragraph);
    if (lines == null || lines.width <= _inset * 2) return event;
    final point = MatrixUtils.transformPoint(toText, event.globalPosition);
    final beside = MatrixUtils.transformPoint(
      toGlobal,
      Offset(
        clampDouble(point.dx, lines.left + _inset, lines.right - _inset),
        point.dy,
      ),
    );
    return event.type == SelectionEventType.startEdgeUpdate
        ? SelectionEdgeUpdateEvent.forStart(
            globalPosition: beside,
            granularity: event.granularity,
          )
        : SelectionEdgeUpdateEvent.forEnd(
            globalPosition: beside,
            granularity: event.granularity,
          );
  }

  /// The box around the drawn lines, outside which a text takes its own start
  /// or end; null when it draws none.
  static Rect? _linesOf(RenderParagraph paragraph) {
    final length = paragraph.text.toPlainText().length;
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: length),
      boxHeightStyle: BoxHeightStyle.max,
    );
    if (boxes.isEmpty) return null;
    return boxes
        .map((box) => box.toRect())
        .reduce((all, line) => all.expandToInclude(line));
  }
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
