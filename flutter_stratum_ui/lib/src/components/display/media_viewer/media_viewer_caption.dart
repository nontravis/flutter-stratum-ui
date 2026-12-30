import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/rendering.dart' show RenderProxyBox, ShaderMaskLayer;
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_box.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The caption's height limit, where a third of the viewer is not less.
const _maxHeight = 200.0;

/// The length of the fade over the caption's end, above any bottom inset.
const _fadeLength = 32.0;

/// The current item's caption at the viewer's bottom.
///
/// Grows with the text scale and scrolls once taller than 200 px or a third of
/// the viewer's height, through [bottomInset] to the edge of the screen. Its
/// bottom fades to clear while text is hidden below. The text is capped at the
/// theme's reading width and centered, and stays left-aligned.
class MediaViewerCaption extends StatelessWidget {
  const new({super.key, required this.text, this.bottomInset = 0});

  /// The caption's text.
  final String text;

  /// The safe area below a caption that nothing follows, which it keeps clear
  /// of at rest.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final gap = theme.space.md;
    final style = StratumTextStyle.body.s14.darkTheme.colorPrimary.build(
      context,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight:
            math.min(_maxHeight, MediaQuery.sizeOf(context).height / 3) +
            bottomInset,
      ),
      child: MediaViewerScrollBox(
        child: _HiddenEndFade(
          length: _fadeLength + bottomInset,
          child: Padding(
            padding: EdgeInsets.all(gap) + EdgeInsets.only(bottom: bottomInset),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: theme.layouts.maxWidthRead,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(text, style: style),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades [child] to clear toward the bottom of the scroll view around it, over
/// [length] or what is still hidden below, whichever is less.
class _HiddenEndFade extends SingleChildRenderObjectWidget {
  const new({required this.length, required super.child});

  final double length;

  @override
  _RenderHiddenEndFade createRenderObject(BuildContext context) =>
      _RenderHiddenEndFade(Scrollable.of(context).position, length);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHiddenEndFade renderObject,
  ) => renderObject
    ..position = Scrollable.of(context).position
    ..length = length;
}

class _RenderHiddenEndFade extends RenderProxyBox {
  new(this._position, this._length);

  ScrollPosition _position;
  set position(ScrollPosition value) {
    if (identical(value, _position)) return;
    _position = value;
    markNeedsPaint();
  }

  double _length;
  set length(double value) {
    if (value == _length) return;
    _length = value;
    markNeedsPaint();
  }

  // The list clips by layer only for a child that says it may push one.
  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final fade = math.min(_length, _position.extentAfter);
    if (fade <= 0) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    // The scroll view's bottom edge, in this box's coordinates.
    final end = _position.pixels + _position.viewportDimension;
    final mask = (layer as ShaderMaskLayer? ?? ShaderMaskLayer())
      ..shader = ui.Gradient.linear(
        Offset(0, end - fade),
        Offset(0, end),
        const [Colors.black, Colors.transparent],
      )
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    context.pushLayer(mask, super.paint, offset);
    layer = mask;
  }
}
