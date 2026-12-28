import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/card_layout/card_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A card of three stacked slots: an optional [top], an optional [tab], and a
/// required [body], on a surface drawn from theme tokens.
///
/// A null [top] or [tab] draws no row and leaves no gap. Every slot fills the
/// card's width, and the card's height follows its content, so a card sits
/// in a scrolling list with no height bound. Under an unbounded width, such
/// as a horizontal list, the card is as wide as its widest slot and every
/// slot fills that width. The card has no empty mode: show an empty card by
/// passing the empty-state content as [body].
///
/// The card clips to its shape: keep a focusable control inset from the
/// card's edge so its outside focus ring is not cut, and leave 1 px of room
/// in a clipping parent so a round card's outside border shows. A scrolling
/// [body] needs a bounded height: give the card a height in [customStyle] and
/// wrap the scrolling widget in an `Expanded`.
///
/// The card is one semantics container with no label of its own. It takes no
/// focus and no tap, so Tab moves through the controls inside it in the order
/// [top], [tab], [body].
///
/// [style] picks the look; [customStyle] merges over it, so every field it
/// sets wins.
class CardLayout extends StatelessWidget {
  const new({
    super.key,
    this.top,
    this.tab,
    required this.body,
    this.style = CardLayoutStyle.round,
    this.customStyle,
  });

  /// The first slot, usually a title bar; null shows none.
  final Widget? top;

  /// The slot below [top], usually a row of tabs; null shows none.
  final Widget? tab;

  /// The slot below [tab].
  final Widget body;

  /// The card's look.
  final CardLayoutStyle style;

  /// The card box's style, merged over the theme look.
  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final top = this.top;
    final tab = this.tab;
    return Semantics(
      container: true,
      child: ContainerLayout(
        style: _themeStyle(context.theme).merge(customStyle),
        child: _WidthGuard(
          child: ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [?top, ?tab, body],
          ),
        ),
      ),
    );
  }

  /// The theme look of [style].
  WidgetStyle _themeStyle(StratumTheme theme) {
    final isRound = style == CardLayoutStyle.round;
    return WidgetStyle(
      backgroundColor: theme.color.background.defaults.normal,
      border: isRound
          ? Border.all(
              color: theme.color.border.defaults.normal,
              strokeAlign: BorderSide.strokeAlignOutside,
            )
          : null,
      borderRadius: isRound
          ? BorderRadius.circular(theme.radius.cardMedium)
          : null,
      clipBehavior: Clip.antiAlias,
    );
  }
}

/// Passes a bounded width through to [child], and under an unbounded width
/// tightens it to the child's widest intrinsic width, so a stretched slot
/// never receives an infinite width.
class _WidthGuard extends SingleChildRenderObjectWidget {
  const new({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWidthGuard();
}

/// The render object of [_WidthGuard]; its intrinsic sizes are the child's.
class _RenderWidthGuard extends RenderProxyBox {
  BoxConstraints _childConstraints(
    RenderBox child,
    BoxConstraints constraints,
  ) {
    if (constraints.hasBoundedWidth) return constraints;
    return constraints.tighten(
      width: child.getMaxIntrinsicWidth(constraints.maxHeight),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return child.getDryLayout(_childConstraints(child, constraints));
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    return child.getDryBaseline(
      _childConstraints(child, constraints),
      baseline,
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(child, constraints), parentUsesSize: true);
    size = child.size;
  }
}
