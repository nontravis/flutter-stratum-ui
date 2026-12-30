/// What the media players share to measure their text and to answer a parent
/// that asks for their size, which a `LayoutBuilder` can not.
library;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// The height of a player at a width, from its measured parts. Equal values
/// draw the same heights.
///
/// Internal: no barrel exports this file.
@internal
abstract interface class MediaHeights {
  double heightFor(double width);
}

/// The size a `Text` of [text] in [style] draws under [context]'s text
/// settings, wrapped at [maxWidth] or on one line.
@internal
Size measureMediaText(
  BuildContext context,
  String text,
  TextStyle style, {
  double maxWidth = double.infinity,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style
          .merge(style)
          .copyWith(
            fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
          ),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
    maxLines: maxWidth.isFinite ? null : 1,
  )..layout(maxWidth: maxWidth < 0 ? 0 : maxWidth);
  final size = painter.size;
  painter.dispose();
  return size;
}

/// The height of [parts] wrapped in [width], [gap] apart both ways.
@internal
double mediaWrappedHeight(double width, double gap, List<Size> parts) {
  var height = 0.0;
  var lineWidth = 0.0;
  var lineHeight = 0.0;
  for (final part in parts) {
    if (lineWidth > 0 && lineWidth + gap + part.width > width) {
      height += lineHeight + gap;
      lineWidth = 0;
      lineHeight = 0;
    }
    lineWidth += (lineWidth > 0 ? gap : 0) + part.width;
    if (part.height > lineHeight) lineHeight = part.height;
  }
  return height + lineHeight;
}

/// Gives a parent that asks for an intrinsic width the player's drawn width.
/// With [heights] it also answers for the height and the dry size, which a
/// `LayoutBuilder` below it can not, and lays its child out at that size.
@internal
class MediaSizedForParent extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.width,
    this.heights,
    required super.child,
  });

  final double width;

  /// The measured parts; null where the child answers for itself.
  final MediaHeights? heights;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizedForParent(width, heights);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSizedForParent).update(width, heights);
}

class _RenderSizedForParent extends RenderProxyBox {
  new(this._width, this._heights);

  double _width;
  MediaHeights? _heights;

  void update(double width, MediaHeights? heights) {
    if (width == _width && heights == _heights) return;
    _width = width;
    _heights = heights;
    markNeedsLayout();
  }

  /// With measured heights this box takes its size from them alone, which
  /// makes the child a relayout boundary: what changes inside it lays out
  /// nothing around the player.
  @override
  void performLayout() {
    final heights = _heights;
    final child = this.child;
    if (heights == null || child == null) return super.performLayout();
    size = computeDryLayout(constraints);
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : _width;
    final isTooShort =
        size.height < heights.heightFor(width) - precisionErrorTolerance;
    // Content on its way to another size spills, where a box held at the
    // measured height would overflow; a parent too short for the player does
    // overflow, so that the app hears of it.
    child.layout(
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: size.height,
        maxHeight: isTooShort ? size.height : double.infinity,
      ),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => _width;

  @override
  double computeMaxIntrinsicWidth(double height) => _width;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heights?.heightFor(width.isFinite ? width : _width) ??
      super.computeMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heights == null
      ? super.computeMaxIntrinsicHeight(width)
      : computeMinIntrinsicHeight(width);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) =>
      _heights == null ? super.computeDryBaseline(constraints, baseline) : null;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final heights = _heights;
    if (heights == null) return super.computeDryLayout(constraints);
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : _width;
    return constraints.constrain(Size(width, heights.heightFor(width)));
  }
}

/// [child] at [width] when one is set; else at the width its parent bounds,
/// and at [drawn] under a parent that bounds none.
@internal
class MediaPlayerWidth extends StatelessWidget {
  const new({
    super.key,
    required this.width,
    required this.drawn,
    required this.child,
  });

  final double? width;
  final double drawn;
  final Widget child;

  @override
  Widget build(BuildContext context) => width != null
      ? SizedBox(width: width, child: child)
      : LimitedBox(
          maxWidth: drawn,
          child: SizedBox(width: double.infinity, child: child),
        );
}
