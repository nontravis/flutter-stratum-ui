import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';

/// A [DecoratedBox] that paints its decoration with the radius the
/// [BentRadius] above it resolves this frame.
///
/// Hit tests keep the decoration's own radius. A [StyleDecoration] or a
/// [BoxDecoration] bends; any other decoration keeps its own shape.
class BentDecoratedBox extends DecoratedBox {
  const new({
    super.key,
    required super.decoration,
    super.position,
    super.child,
  });

  @override
  RenderDecoratedBox createRenderObject(BuildContext context) =>
      _RenderBentDecoratedBox(
        decoration: decoration,
        position: position,
        configuration: createLocalImageConfiguration(context),
      );
}

/// A [ClipRRect] that clips to the radius the [BentRadius] above it
/// resolves this frame, while hit tests keep the own radius.
class BentClipRRect extends ClipRRect {
  const new({super.key, super.borderRadius, super.clipBehavior, super.child});

  @override
  RenderClipRRect createRenderObject(BuildContext context) =>
      _RenderBentClipRRect(
        borderRadius: borderRadius,
        clipBehavior: clipBehavior,
        textDirection: Directionality.maybeOf(context),
      );
}

class _RenderBentDecoratedBox extends RenderDecoratedBox {
  new({required super.decoration, super.position, super.configuration});

  /// The decoration with the last bent radius, and its painter.
  BorderRadius? _bentRadius;
  Decoration? _bent;
  BoxPainter? _bentPainter;

  @override
  set decoration(Decoration value) {
    if (value != decoration) _dropBent();
    super.decoration = value;
  }

  @override
  void detach() {
    _dropBent();
    super.detach();
  }

  @override
  void dispose() {
    _dropBent();
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final bent = _bentDecoration();
    if (bent == null) {
      super.paint(context, offset);
      return;
    }
    final painter = _bentPainter ??= bent.createBoxPainter(markNeedsPaint);
    final filled = configuration.copyWith(size: size);
    if (position == DecorationPosition.background) {
      painter.paint(context.canvas, offset, filled);
      if (bent.isComplex) context.setIsComplexHint();
    }
    final child = this.child;
    if (child != null) context.paintChild(child, offset);
    if (position == DecorationPosition.foreground) {
      painter.paint(context.canvas, offset, filled);
      if (bent.isComplex) context.setIsComplexHint();
    }
  }

  /// The decoration with the bent radius; null when no corner bends or the
  /// decoration paints nothing, such as an idle press overlay.
  Decoration? _bentDecoration() {
    if (_paintsNothing(decoration)) return null;
    final proxy = BentRadius.of(this);
    if (proxy == null) return null;
    final own =
        _radiusOf(decoration)?.resolve(configuration.textDirection) ??
        BorderRadius.zero;
    final bent = proxy.resolve(own);
    if (bent == own) return null;
    if (bent == _bentRadius) return _bent;
    _dropBent();
    _bentRadius = bent;
    return _bent = _withRadius(decoration, bent, hasOwnRadius: own != .zero);
  }

  void _dropBent() {
    _bentPainter?.dispose();
    _bentPainter = null;
    _bent = null;
    _bentRadius = null;
  }

  static bool _paintsNothing(Decoration decoration) => switch (decoration) {
    BoxDecoration(
      color: null,
      gradient: null,
      image: null,
      border: null,
      boxShadow: null,
    ) =>
      true,
    _ => false,
  };

  static BorderRadiusGeometry? _radiusOf(Decoration decoration) =>
      switch (decoration) {
        StyleDecoration(:final borderRadius) => borderRadius,
        BoxDecoration(:final borderRadius) => borderRadius,
        _ => null,
      };

  /// [decoration] with [radius]; null when it cannot take one: a border
  /// of mixed colors takes a radius only when it already has one.
  static Decoration? _withRadius(
    Decoration decoration,
    BorderRadius radius, {
    required bool hasOwnRadius,
  }) => switch (decoration) {
    StyleDecoration() => StyleDecoration(
      color: decoration.color,
      gradient: decoration.gradient,
      image: decoration.image,
      borderRadius: radius,
      dropShadow: decoration.dropShadow,
      innerShadow: decoration.innerShadow,
    ),
    BoxDecoration(:final border)
        when hasOwnRadius || border == null || border.isUniform =>
      decoration.copyWith(borderRadius: radius),
    _ => null,
  };
}

class _RenderBentClipRRect extends RenderClipRRect {
  new({super.borderRadius, super.clipBehavior, super.textDirection});

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    final proxy = BentRadius.of(this);
    if (child == null || proxy == null) {
      super.paint(context, offset);
      return;
    }
    final own = borderRadius.resolve(textDirection);
    final bent = proxy.resolve(own);
    if (bent == own) {
      super.paint(context, offset);
      return;
    }
    final bounds = Offset.zero & size;
    final oldLayer = layer;
    layer = context.pushClipRRect(
      needsCompositing,
      offset,
      bounds,
      bent.toRRect(bounds),
      (context, offset) => context.paintChild(child, offset),
      clipBehavior: clipBehavior,
      oldLayer: oldLayer is ClipRRectLayer ? oldLayer : null,
    );
  }
}
