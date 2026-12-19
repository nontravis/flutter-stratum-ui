import 'dart:ui' as ui;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        RenderBox,
        RenderClipRRect,
        RenderImage,
        RenderObjectWithChildMixin;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The picture the viewer flies between the opener's widget and its page.
///
/// It morphs from the opener's look, its rect, crop, and corner radius, to the
/// viewer's contained picture with square corners, on a straight line between
/// them whatever rect tween the host's hero controller gives the flight box.
class MediaViewerFlight extends StatefulWidget {
  const new({
    super.key,
    required this.progress,
    required this.path,
    required this.overlay,
    required this.picture,
    this.image,
  });

  /// How far the flight has come: 0 at the opener, 1 at the viewer.
  final Animation<double> progress;

  /// Where the clip and the picture sit at each point of [progress].
  final MediaViewerFlightPath path;

  /// The box of the overlay the flight draws in, whose space [path] uses.
  final RenderBox overlay;

  /// The viewer's decoded picture, which this flight owns and releases; null
  /// flies [picture].
  final ui.Image? image;

  /// The viewer's picture widget, flown when [image] is null, as before the
  /// picture has loaded.
  final Widget picture;

  /// Flies the viewer's picture between the two heroes; fits
  /// [Hero.flightShuttleBuilder].
  static Widget shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final isOpening = direction == HeroFlightDirection.push;
    final viewerContext = isOpening ? toHeroContext : fromHeroContext;
    final openerContext = isOpening ? fromHeroContext : toHeroContext;
    final overlay =
        Overlay.of(flightContext).context.findRenderObject()! as RenderBox;
    final viewer = viewerContext.findRenderObject()! as RenderBox;
    final opener = openerContext.findRenderObject()! as RenderBox;
    // Both heroes still hold their children here: the flight's overlay entry
    // builds before the heroes swap theirs for placeholders.
    final drawn = fillingImageIn(viewer, viewer.size)?.image;
    return MediaViewerFlight(
      progress: animation,
      overlay: overlay,
      path: _pathOf(opener, viewer, overlay, drawn),
      image: drawn?.clone(),
      // Laid out once at the viewer's size and scaled, so it decodes once
      // rather than at each size it passes.
      picture: FittedBox(
        child: SizedBox.fromSize(
          size: viewer.size,
          child: (viewerContext.widget as Hero).child,
        ),
      ),
    );
  }

  @override
  State<MediaViewerFlight> createState() => _MediaViewerFlightState();

  static MediaViewerFlightPath _pathOf(
    RenderBox opener,
    RenderBox viewer,
    RenderBox overlay,
    ui.Image? drawn,
  ) {
    final openerImage = fillingImageIn(opener, opener.size);
    final openerDecode = openerImage?.image;
    return MediaViewerFlightPath.between(
      opener: _rectIn(opener, overlay),
      // A RenderImage with no fit paints scaleDown; no image at all reads as
      // a thumbnail's usual cover crop.
      openerFit: openerImage == null
          ? BoxFit.cover
          : openerImage.fit ?? BoxFit.scaleDown,
      openerAlignment:
          openerImage?.alignment.resolve(openerImage.textDirection) ??
          Alignment.center,
      openerPictureSize: openerDecode == null
          ? null
          : Size(
                  openerDecode.width.toDouble(),
                  openerDecode.height.toDouble(),
                ) /
                openerImage!.scale,
      openerCorners: _cornersOf(opener),
      viewer: _rectIn(viewer, overlay),
      pictureSize: drawn == null
          ? null
          : Size(drawn.width.toDouble(), drawn.height.toDouble()),
    );
  }
}

/// The clip and picture rects of a flight, in the overlay's space.
@immutable
class MediaViewerFlightPath {
  const new({
    required this.openerClip,
    required this.openerPicture,
    required this.openerCorners,
    required this.viewerPicture,
  });

  /// Places the picture in [opener] by its fit and in [viewer] contained;
  /// with no [pictureSize] the picture fills each rect.
  ///
  /// - [openerPictureSize]: the opener's own image in logical px; null sizes
  ///   it by [pictureSize].
  factory between({
    required Rect opener,
    required BoxFit openerFit,
    required Alignment openerAlignment,
    required BorderRadius openerCorners,
    required Rect viewer,
    required Size? pictureSize,
    Size? openerPictureSize,
  }) {
    if (pictureSize == null) {
      return MediaViewerFlightPath(
        openerClip: opener,
        openerPicture: opener,
        openerCorners: openerCorners,
        viewerPicture: viewer,
      );
    }
    return MediaViewerFlightPath(
      openerClip: opener,
      openerPicture: _place(
        openerPictureSize ?? pictureSize,
        opener,
        openerFit,
        openerAlignment,
      ),
      openerCorners: openerCorners,
      viewerPicture: _place(
        pictureSize,
        viewer,
        BoxFit.contain,
        Alignment.center,
      ),
    );
  }

  /// The opener's visible rect, which clips the picture at the start.
  final Rect openerClip;

  /// The whole picture's rect as the opener draws it, crop included.
  final Rect openerPicture;

  /// The opener's corner radius.
  final BorderRadius openerCorners;

  /// The viewer's contained picture, which is also its clip at the end.
  final Rect viewerPicture;

  /// The clip at [progress].
  Rect clipAt(double progress) =>
      Rect.lerp(openerClip, viewerPicture, progress)!;

  /// The whole picture at [progress].
  Rect pictureAt(double progress) =>
      Rect.lerp(openerPicture, viewerPicture, progress)!;

  /// The clip's corner radius at [progress], square at the viewer.
  BorderRadius cornersAt(double progress) =>
      BorderRadius.lerp(openerCorners, BorderRadius.zero, progress)!;

  /// The whole picture of [size] drawn in [box] by [fit], the part a crop
  /// hides included; an empty box or picture places it as the box.
  static Rect _place(Size size, Rect box, BoxFit fit, Alignment alignment) {
    if (box.isEmpty || size.isEmpty) return box;
    final fitted = applyBoxFit(fit, size, box.size);
    final scale = fitted.destination.width / fitted.source.width;
    return alignment.inscribe(size * scale, box);
  }
}

class _MediaViewerFlightState extends State<MediaViewerFlight> {
  late Widget _picture = _pictureOf(widget);

  @override
  void didUpdateWidget(MediaViewerFlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A diverted flight builds a new shuttle on this state.
    if (oldWidget.image != widget.image) oldWidget.image?.dispose();
    _picture = _pictureOf(widget);
  }

  @override
  void dispose() {
    widget.image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.progress,
    builder: (_, picture) {
      final progress = widget.progress.value;
      final clip = widget.path.clipAt(progress);
      final shown = widget.path.pictureAt(progress);
      return _FlightPlacement(
        rect: clip,
        overlay: widget.overlay,
        child: ClipRRect(
          borderRadius: widget.path.cornersAt(progress),
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: shown.width,
            maxWidth: shown.width,
            minHeight: shown.height,
            maxHeight: shown.height,
            child: Transform.translate(
              offset: shown.topLeft - clip.topLeft,
              child: picture,
            ),
          ),
        ),
      );
    },
    child: _picture,
  );

  Widget _pictureOf(MediaViewerFlight flight) => switch (flight.image) {
    final image? => RawImage(
      image: image,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
    ),
    null => flight.picture,
  };
}

/// Draws [child] at [rect] in [overlay]'s space, wherever the hero
/// controller's tween lays this box out.
class _FlightPlacement extends SingleChildRenderObjectWidget {
  const new({required this.rect, required this.overlay, super.child});

  final Rect rect;
  final RenderBox overlay;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFlightPlacement(rect, overlay);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFlightPlacement renderObject,
  ) {
    renderObject
      ..rect = rect
      ..overlay = overlay;
  }
}

class _RenderFlightPlacement extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  new(this._rect, this.overlay);

  Rect _rect;
  RenderBox overlay;

  set rect(Rect value) {
    if (value == _rect) return;
    _rect = value;
    markNeedsLayout();
  }

  /// From this box's place to [_rect]'s, read once layout has placed it.
  Offset get _shift =>
      _rect.topLeft -
      MatrixUtils.transformPoint(getTransformTo(overlay), Offset.zero);

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    child?.layout(BoxConstraints.tight(_rect.size));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset + _shift);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final shift = _shift;
    transform.translateByDouble(shift.dx, shift.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;
}

/// The last-painted image under [root] laid out at [size], so a preview
/// stacked under the picture, or a smaller image inside the widget, loses.
RenderImage? fillingImageIn(RenderObject root, Size size) {
  RenderImage? found;
  void visit(RenderObject node) {
    if (node is RenderImage &&
        node.image != null &&
        node.hasSize &&
        node.size == size) {
      found = node;
    }
    node.visitChildren(visit);
  }

  visit(root);
  return found;
}

/// The corners of the outermost rounded clip that covers [box], else square.
BorderRadius _cornersOf(RenderBox box) {
  RenderClipRRect? clip;
  void visit(RenderObject node) {
    if (clip != null) return;
    if (node is RenderClipRRect && node.hasSize && node.size == box.size) {
      clip = node;
      return;
    }
    node.visitChildren(visit);
  }

  visit(box);
  final found = clip;
  if (found == null) return BorderRadius.zero;
  final shape = found.clipper?.getClip(found.size);
  if (shape == null) return found.borderRadius.resolve(found.textDirection);
  return BorderRadius.only(
    topLeft: shape.tlRadius,
    topRight: shape.trRadius,
    bottomLeft: shape.blRadius,
    bottomRight: shape.brRadius,
  );
}

Rect _rectIn(RenderBox box, RenderBox ancestor) => MatrixUtils.transformRect(
  box.getTransformTo(ancestor),
  Offset.zero & box.size,
);
