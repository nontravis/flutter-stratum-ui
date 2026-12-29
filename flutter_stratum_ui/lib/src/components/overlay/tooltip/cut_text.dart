import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/exclude_selection.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/overflow_tooltip.dart';

/// The text with [kept] characters left; the whole text at the most.
@internal
typedef CutSpanBuilder = TextSpan Function(int kept);

/// The most characters, up to [most], whose span fits [maxWidth]; 0 when none
/// does.
@internal
int fitCut({
  required int most,
  required CutSpanBuilder spanOf,
  required double maxWidth,
  required TextScaler scaler,
  required TextDirection direction,
}) {
  final painter = TextPainter(
    textDirection: direction,
    textScaler: scaler,
    maxLines: 1,
  );
  bool fits(int kept) {
    painter
      ..text = spanOf(kept)
      ..layout();
    return painter.width <= maxWidth;
  }

  try {
    // Asked first: a text one character short can be wider, by its ellipsis.
    if (most == 0 || fits(most)) return most;
    var low = 0;
    var high = most - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (fits(middle)) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  } finally {
    painter.dispose();
  }
}

/// Shows on one line the longest cut of [text] that fits.
///
/// The screen reader reads the whole [text]; a cut one shows it in a tooltip
/// on a pointer rest, a long press, and the keyboard focus of the control
/// above it.
@internal
class CutText extends StatelessWidget {
  const new({
    super.key,
    required this.text,
    required this.most,
    required this.spanOf,
    this.tooltipText,
    this.isAlwaysCut = false,
    this.isSelectableWhole = true,
    this.isSelectableWhenCut = true,
    this.textDirection,
    this.semanticsLabel,
    this.notice,
    this.style,
  });

  /// The whole text.
  final String text;

  /// How the tooltip draws the whole [text]; null draws it as it is.
  final String? tooltipText;

  /// The most characters [spanOf] can keep.
  final int most;

  /// Builds the text to draw from the count of characters it keeps.
  final CutSpanBuilder spanOf;

  /// Whether the span at [most] already leaves some of [text] out.
  final bool isAlwaysCut;

  /// Whether a text shown whole, on its line or in the tooltip, joins the text
  /// selection around it.
  final bool isSelectableWhole;

  /// Whether a cut text joins the text selection around it.
  final bool isSelectableWhenCut;

  /// The text style over the inherited one.
  final TextStyle? style;

  /// The reading direction, in the tooltip as well; null takes the one around.
  final TextDirection? textDirection;

  /// What the screen reader reads; null reads the whole [text].
  final String? semanticsLabel;

  /// What the tooltip shows for a while in place of [text]; null shows [text].
  final OverflowNotice? notice;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = textDirection ?? Directionality.of(context);
    final base = DefaultTextStyle.of(context).style.merge(style);
    // Measures at the weight `Text` paints, so a cut text fits bold.
    final inherited = MediaQuery.boldTextOf(context)
        ? base.merge(const TextStyle(fontWeight: FontWeight.bold))
        : base;
    return _IntrinsicSafeBox(
      most: most,
      spanOf: spanOf,
      style: inherited,
      scaler: scaler,
      direction: direction,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final kept = fitCut(
            most: most,
            spanOf: _styled(spanOf, inherited),
            maxWidth: constraints.maxWidth,
            scaler: scaler,
            direction: direction,
          );
          final isCut = isAlwaysCut || kept < most;
          final isSelectable = isCut ? isSelectableWhenCut : isSelectableWhole;
          return OverflowTooltip(
            text: tooltipText ?? text,
            isCut: isCut,
            textDirection: textDirection,
            isSelectable: isSelectableWhole,
            notice: notice,
            child: ExcludeSelection(
              excluding: !isSelectable,
              // WORKAROUND: a text that changes in the frame it joins a
              // selection leaves SelectionArea with an index past its last
              // text, which throws; remove when Flutter allows it.
              child: KeyedSubtree(
                key: ValueKey(isSelectable),
                child: _buildText(spanOf(kept), isCut: isCut),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildText(TextSpan span, {required bool isCut}) {
    final label = semanticsLabel ?? (isCut ? text : null);
    final hasChildren = span.children?.isNotEmpty ?? false;
    final isOnePlainRun = !hasChildren && span.style == null;
    if (isOnePlainRun) {
      return Text(
        span.text ?? '',
        style: style,
        textDirection: textDirection,
        maxLines: 1,
        softWrap: false,
        semanticsLabel: label,
      );
    }
    return Text.rich(
      span,
      style: style,
      textDirection: textDirection,
      maxLines: 1,
      softWrap: false,
      semanticsLabel: label,
    );
  }
}

/// [spanOf] under [style], as `Text` nests a span under its own style.
CutSpanBuilder _styled(CutSpanBuilder spanOf, TextStyle style) =>
    (kept) => TextSpan(style: style, children: [spanOf(kept)]);

/// Answers every intrinsic and dry layout query from the measured text, since
/// the [LayoutBuilder] inside cannot: the narrowest width is 0, the widest is
/// the whole text's, and the height is that of the cut the width keeps.
class _IntrinsicSafeBox extends SingleChildRenderObjectWidget {
  const new({
    required this.most,
    required this.spanOf,
    required this.style,
    required this.scaler,
    required this.direction,
    super.child,
  });

  final int most;
  final CutSpanBuilder spanOf;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderIntrinsicSafeBox(most, spanOf, style, scaler, direction);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIntrinsicSafeBox renderObject,
  ) => renderObject
    ..most = most
    ..spanOf = spanOf
    ..style = style
    ..scaler = scaler
    ..direction = direction;
}

class _RenderIntrinsicSafeBox extends RenderProxyBox {
  new(this._most, this._spanOf, this._style, this._scaler, this._direction);

  int _most;
  CutSpanBuilder _spanOf;
  TextStyle _style;
  TextScaler _scaler;
  TextDirection _direction;

  set most(int value) {
    if (value == _most) return;
    _most = value;
    markNeedsLayout();
  }

  set spanOf(CutSpanBuilder value) {
    if (value == _spanOf) return;
    _spanOf = value;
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

  T _measure<T>(int kept, T Function(TextPainter painter) read) {
    final painter = TextPainter(
      text: _styled(_spanOf, _style)(kept),
      textDirection: _direction,
      textScaler: _scaler,
      maxLines: 1,
    )..layout();
    final result = read(painter);
    painter.dispose();
    return result;
  }

  Size _sizeOf(int kept) => _measure(kept, (painter) => painter.size);

  int _keptIn(BoxConstraints constraints) => fitCut(
    most: _most,
    spanOf: _styled(_spanOf, _style),
    maxWidth: constraints.maxWidth,
    scaler: _scaler,
    direction: _direction,
  );

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _sizeOf(_most).width;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _sizeOf(_keptIn(BoxConstraints(maxWidth: width))).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _measure(
    _keptIn(constraints),
    (painter) => painter.computeDistanceToActualBaseline(baseline),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_sizeOf(_keptIn(constraints)));
}
