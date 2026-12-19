import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/overflow_tooltip.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The mark that stands for the characters cut from the middle of a name.
const String _ellipsis = '…';

/// Shortens [name] in the middle until it fits [maxWidth] on one line.
///
/// Keeps the extension, read from the last dot after the first character, and
/// splits the rest of the room between the start of the name and the
/// characters just before the extension. Returns [name] unchanged when it
/// already fits, and the ellipsis with the extension alone when even that is
/// wider than [maxWidth].
String middleEllipsize(
  String name,
  double maxWidth,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) {
  final painter = TextPainter(
    textDirection: direction,
    textScaler: scaler,
    maxLines: 1,
  );
  bool fits(String text) {
    painter
      ..text = TextSpan(text: text, style: style)
      ..layout();
    return painter.width <= maxWidth;
  }

  try {
    if (fits(name)) return name;
    final lastDot = name.lastIndexOf('.');
    final extension = lastDot > 0 ? name.substring(lastDot) : '';
    final stem = (lastDot > 0 ? name.substring(0, lastDot) : name).characters;
    String shorten(int kept) {
      final head = (kept + 1) ~/ 2;
      final tail = kept ~/ 2;
      return '${stem.take(head)}$_ellipsis${stem.takeLast(tail)}$extension';
    }

    var low = 0;
    var high = stem.length - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (fits(shorten(middle))) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return shorten(low);
  } finally {
    painter.dispose();
  }
}

/// Shows [name] on one line, shortened in the middle when the space is too
/// narrow, with the extension kept.
///
/// The screen reader reads the whole [name]; a shortened name shows in full in
/// a tooltip on a pointer rest, a long press, and the keyboard focus of the
/// control above it.
class MiddleEllipsisText extends StatelessWidget {
  const new(this.name, {super.key, this.style});

  /// The text to show, such as a file name.
  final String name;

  /// The text style over the inherited one.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final base = DefaultTextStyle.of(context).style.merge(style);
    // Measures at the weight `Text` paints, so a shortened name fits bold.
    final inherited = MediaQuery.boldTextOf(context)
        ? base.merge(const TextStyle(fontWeight: FontWeight.bold))
        : base;
    return _IntrinsicSafeBox(
      name: name,
      style: inherited,
      scaler: scaler,
      direction: direction,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shown = middleEllipsize(
            name,
            constraints.maxWidth,
            inherited,
            scaler,
            direction,
          );
          return OverflowTooltip(
            text: name,
            isCut: shown != name,
            child: Text(
              shown,
              style: style,
              maxLines: 1,
              softWrap: false,
              semanticsLabel: shown == name ? null : name,
            ),
          );
        },
      ),
    );
  }
}

/// Answers every intrinsic and dry layout query from the measured text, since
/// the [LayoutBuilder] inside cannot: the narrowest width is 0, the widest is
/// the whole name's, and the height is one line.
class _IntrinsicSafeBox extends SingleChildRenderObjectWidget {
  const new({
    required this.name,
    required this.style,
    required this.scaler,
    required this.direction,
    super.child,
  });

  final String name;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderIntrinsicSafeBox(name, style, scaler, direction);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIntrinsicSafeBox renderObject,
  ) => renderObject
    ..name = name
    ..style = style
    ..scaler = scaler
    ..direction = direction;
}

class _RenderIntrinsicSafeBox extends RenderProxyBox {
  new(this._name, this._style, this._scaler, this._direction);

  String _name;
  TextStyle _style;
  TextScaler _scaler;
  TextDirection _direction;

  set name(String value) {
    if (value == _name) return;
    _name = value;
    markNeedsLayout();
  }

  set style(TextStyle value) {
    if (value == _style) return;
    _style = value;
    markNeedsLayout();
  }

  set scaler(TextScaler value) {
    if (value == _scaler) return;
    _scaler = value;
    markNeedsLayout();
  }

  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  Size _sizeOf(String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _style),
      textDirection: _direction,
      textScaler: _scaler,
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _sizeOf(_name).width;

  @override
  double computeMinIntrinsicHeight(double width) => _sizeOf(_name).height;

  @override
  double computeMaxIntrinsicHeight(double width) => _sizeOf(_name).height;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final shown = middleEllipsize(
      _name,
      constraints.maxWidth,
      _style,
      _scaler,
      _direction,
    );
    return constraints.constrain(_sizeOf(shown));
  }
}
