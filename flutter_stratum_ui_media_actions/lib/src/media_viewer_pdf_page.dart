import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_pixels.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_source.dart';

/// The share of all pixels one page may take while its file is in view, and
/// while it waits beside the item in view.
const int _pageShare = 4;
const int _besideShare = 32;

/// A draw smaller than this part of what it asks for waits for free pixels.
const int _leastPart = 4;

/// How long the view rests before the part in view draws sharper.
const Duration _restTime = Duration(milliseconds: 150);

/// How much coarser than the screen a page may be before it draws sharper.
const double _coarseness = 1.1;

/// One PDF page: a white sheet with its page phrase until it has drawn, then
/// its picture, and over it the part in view drawn at the zoom's own detail.
///
/// Every picture holds its pixels in [pixels], so all pages together stay
/// within one budget and a page past it draws coarser.
class MediaViewerPdfPage extends StatefulWidget {
  /// Draws the page at [index] of [document].
  const new({
    super.key,
    required this.document,
    required this.index,
    required this.isInView,
    required this.view,
    required this.label,
    required this.pixels,
    required this.onDrawn,
    required this.onFailed,
  });

  /// The open file.
  final MediaViewerPdfDocument document;

  /// The page's zero-based place.
  final int index;

  /// Whether the file is the item in view.
  final bool isInView;

  /// Notifies while the page moves or zooms on screen.
  final Listenable view;

  /// The phrase that stands in for the picture.
  final String label;

  /// The pixels all pages share.
  final MediaViewerPdfPixels pixels;

  /// Runs each time the whole page has drawn.
  final VoidCallback onDrawn;

  /// Runs when the page does not draw.
  final VoidCallback onFailed;

  @override
  State<MediaViewerPdfPage> createState() => _MediaViewerPdfPageState();
}

class _MediaViewerPdfPageState extends State<MediaViewerPdfPage> {
  final GlobalKey _sheetKey = GlobalKey();

  late final _whole = _Layer(widget.pixels, _redraw);
  late final _sharp = _Layer(widget.pixels, _redraw);
  Timer? _rest;
  Size _sheet = Size.zero;

  @override
  void initState() {
    super.initState();
    widget.view.addListener(_waitForRest);
    widget.pixels.addListener(_onFreed);
  }

  @override
  void didUpdateWidget(MediaViewerPdfPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.view != widget.view) {
      oldWidget.view.removeListener(_waitForRest);
      widget.view.addListener(_waitForRest);
    }
    if (oldWidget.isInView == widget.isInView) return;
    if (widget.isInView) {
      _waitForRest();
    } else {
      _rest?.cancel();
      _sharp.clear();
    }
  }

  @override
  void dispose() {
    _rest?.cancel();
    widget.view.removeListener(_waitForRest);
    widget.pixels.removeListener(_onFreed);
    _whole.clear();
    _sharp.clear();
    super.dispose();
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  /// Runs inside another page's unmount, so the draw waits a microtask.
  void _onFreed() {
    if (_whole.isWaiting) scheduleMicrotask(_drawWhole);
    if (_sharp.isWaiting) scheduleMicrotask(_drawSharp);
  }

  void _waitForRest() {
    _rest?.cancel();
    _rest = Timer(_restTime, _drawSharp);
  }

  void _drawWhole() {
    if (!mounted || !widget.document.isMeasured(widget.index)) return;
    final sheet = _sheet;
    if (sheet.isEmpty) return;
    final share = widget.isInView ? _pageShare : _besideShare;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final area = sheet.width * sheet.height;
    final wanted = math.min(
      (area * ratio * ratio).ceil(),
      widget.pixels.total ~/ share,
    );
    unawaited(
      _whole.draw(
        key: (sheet, wanted),
        wanted: wanted,
        atLeast: wanted ~/ _leastPart,
        start: (granted) {
          final full = _within(sheet, math.sqrt(granted / area), granted);
          return (
            draw: widget.document.draw(
              widget.index,
              full: full,
              part: Offset.zero & full,
            ),
            place: const Rect.fromLTRB(0, 0, 1, 1),
            fullWidth: full.width,
          );
        },
        onFailed: widget.onFailed,
        onDrawn: () {
          _waitForRest();
          widget.onDrawn();
        },
      ),
    );
  }

  /// Draws the part of the page on screen at the screen's own detail, when the
  /// whole page's picture is coarser than that.
  void _drawSharp() {
    if (!mounted) return;
    final box = _sheetKey.currentContext?.findRenderObject();
    final drawn = _whole.shownWidth;
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
    final shown = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    final seen = shown.intersect(Offset.zero & MediaQuery.sizeOf(context));
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final isSharpEnough =
        drawn == null || drawn * _coarseness >= shown.width * ratio;
    if (!widget.isInView || seen.isEmpty || isSharpEnough) {
      if (_sharp.shown != null) _redraw();
      _sharp.clear();
      return;
    }
    final full = _inPixels(shown.size, ratio);
    final inPage = seen.shift(-shown.topLeft);
    final part = Rect.fromLTRB(
      (inPage.left * ratio).floorToDouble(),
      (inPage.top * ratio).floorToDouble(),
      math.min((inPage.right * ratio).ceilToDouble(), full.width),
      math.min((inPage.bottom * ratio).ceilToDouble(), full.height),
    );
    if (part.isEmpty) return;
    final wanted = (part.width * part.height).toInt();
    unawaited(
      _sharp.draw(
        key: (full, part),
        wanted: wanted,
        // Part of the detail is no detail, so it draws in full or not at all.
        atLeast: wanted,
        // The whole page's picture shows under it meanwhile.
        canDropShown: true,
        start: (_) => (
          draw: widget.document.draw(widget.index, full: full, part: part),
          place: Rect.fromLTRB(
            part.left / full.width,
            part.top / full.height,
            part.right / full.width,
            part.bottom / full.height,
          ),
          fullWidth: full.width,
        ),
      ),
    );
  }

  static Size _inPixels(Size size, double scale) => Size(
    math.max(1, (size.width * scale).floorToDouble()),
    math.max(1, (size.height * scale).floorToDouble()),
  );

  /// [size] at [scale], cut to [pixels]: a side is a pixel at least, which on a
  /// page thin as a line would make the picture larger than its area.
  static Size _within(Size size, double scale, int pixels) {
    final Size(:width, :height) = _inPixels(size, scale);
    return width > height
        ? Size(math.min(width, (pixels / height).floorToDouble()), height)
        : Size(width, math.min(height, (pixels / width).floorToDouble()));
  }

  /// The page's own shape inside [box], which is held to a sane shape. A side
  /// is one px at least, so any declared size keeps an area.
  Size _sheetIn(Size box) {
    final ratio = widget.document.aspectRatioOf(widget.index);
    if (!ratio.isFinite || ratio <= 0) return box;
    return ratio > box.aspectRatio
        ? Size(box.width, math.max(1, box.width / ratio))
        : Size(math.max(1, box.height * ratio), box.height);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _sheet = _sheetIn(constraints.biggest);
      scheduleMicrotask(_drawWhole);
      return ColoredBox(
        color: _paper,
        child: Center(
          child: SizedBox.fromSize(
            key: _sheetKey,
            size: _sheet,
            child: _whole.shown == null
                ? _phrase(context)
                : Stack(
                    fit: StackFit.expand,
                    children: [?_picture(_whole), ?_picture(_sharp)],
                  ),
          ),
        ),
      );
    },
  );

  Widget _phrase(BuildContext context) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        widget.label,
        style: StratumTextStyle.body.s14.lightTheme.colorPrimary.build(context),
      ),
    ),
  );

  Widget? _picture(_Layer layer) {
    final shown = layer.shown;
    if (shown == null) return null;
    final place = shown.place;
    return Positioned(
      left: place.left * _sheet.width,
      top: place.top * _sheet.height,
      width: place.width * _sheet.width,
      height: place.height * _sheet.height,
      child: RawImage(
        image: shown.image,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// A PDF page is paper in every theme, as its own colors expect.
const Color _paper = Color(0xFFFFFFFF);

/// What a draw makes: where the picture lies on the page, as parts of its
/// sides, and how wide the whole page is at its detail.
typedef _Start = ({MediaViewerPdfDraw draw, Rect place, double fullWidth});

/// One picture of a page, the one drawn to replace it, and their pixels.
class _Layer {
  new(this._pixels, this._onChanged);

  final MediaViewerPdfPixels _pixels;
  final VoidCallback _onChanged;

  _Shown? shown;
  Object? _key;
  MediaViewerPdfDraw? _running;

  /// Whether the last draw found too few free pixels.
  bool isWaiting = false;

  double? get shownWidth => shown?.fullWidth;

  /// Draws the picture named [key], unless it was the last one asked for. The
  /// picture shown stays until the new one is ready; with [canDropShown] it
  /// goes first when the new one needs its pixels.
  Future<void> draw({
    required Object key,
    required int wanted,
    required int atLeast,
    required _Start Function(int granted) start,
    bool canDropShown = false,
    VoidCallback? onFailed,
    VoidCallback? onDrawn,
  }) async {
    if (key == _key) return;
    final least = math.max(1, atLeast);
    if (canDropShown) _dropShownFor(least);
    final granted = _pixels.take(wanted, atLeast: least);
    isWaiting = granted == null;
    if (granted == null) {
      // The draw it replaces gives its pixels back, which starts this one.
      if (canDropShown) _stop();
      return;
    }
    _stop();
    _key = key;
    final (:draw, :place, :fullWidth) = start(granted);
    _running = draw;
    final image = await draw.image;
    // Another draw took over, or the page left.
    if (!identical(_running, draw)) {
      image?.dispose();
      _pixels.giveBack(granted);
      return;
    }
    _running = null;
    if (image == null) {
      _pixels.giveBack(granted);
      onFailed?.call();
      return;
    }
    final old = shown;
    shown = _Shown(image, place, fullWidth, granted);
    _onChanged();
    _release(old);
    onDrawn?.call();
  }

  /// Drops the picture when [least] pixels are free only without it.
  void _dropShownFor(int least) {
    final old = shown;
    if (old == null || _pixels.free >= least) return;
    if (_pixels.free + old.pixels < least) return;
    shown = null;
    _onChanged();
    _release(old);
  }

  /// Drops the picture and stops the draw.
  void clear() {
    isWaiting = false;
    _stop();
    final old = shown;
    shown = null;
    _release(old);
  }

  void _stop() {
    _key = null;
    _running?.cancel();
    _running = null;
  }

  void _release(_Shown? old) {
    if (old == null) return;
    old.image.dispose();
    _pixels.giveBack(old.pixels);
  }
}

class _Shown {
  const new(this.image, this.place, this.fullWidth, this.pixels);

  final ui.Image image;
  final Rect place;
  final double fullWidth;
  final int pixels;
}
