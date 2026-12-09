/// @docImport 'package:flutter_stratum_ui/src/components/control/rating/emoji_rating.dart';
library;

import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_row.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_symbol_painter.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a score as a row of five stars, hearts, or dots with its number
/// beside them, and collects a score from a tap, a horizontal drag, or a key
/// when it has an [onChanged].
///
/// Also called: Star Rating, Review Score.
///
/// Fills the first [score] of five symbols in the look Figma draws for its
/// [style], and shows [label], the exact value such as "4.1", in number text
/// after them. The row hugs its content, and each symbol is a box of the
/// [size] step or of [customSize]: square for a star and a heart, three
/// quarters as wide as it is high for a dot. Every change of a symbol's fill
/// or stroke crossfades over the theme's fast motion, except while a drag moves
/// the fill, and jumps when motion is reduced.
/// With no [onChanged] the row only shows: it has no hover or press look,
/// takes no tap, and holds no Tab stop. With one, and symbol boxes 24 px or
/// more high, it collects as one slider: a tap on a symbol, an arrow key, or a
/// screen reader's increase or decrease calls [onChanged] with the new score,
/// 1 to 5, Space selects nothing, and selecting the selected symbol again
/// changes nothing. A horizontal drag across the symbols fills up to the one
/// under the pointer, 1 before the first and 5 past the last, and calls
/// [onChanged] once on lift; a cancelled drag restores the score. Only the
/// symbol under the pointer shows the hovered or pressed look.
///
/// ## Use when
///
/// - Showing a calculated score, such as a product's review average, with its
///   number
/// - Collecting a score from 1 to 5, such as in a review form
///
/// ## Don't use when
///
/// - Collecting a feeling in a survey; use [StratumEmojiRating] instead
/// - Collecting a score at the small size: its boxes are under 24 px high, so
///   they are display only
///
/// ## Accessibility
///
/// - Reads one node for the whole row while it only shows, "Rated [label] out
///   of 5", or the score in place of [label] when it is null, in English or
///   Thai; [semanticLabel] replaces the phrase, and no symbol reads alone
/// - Reads one slider named by [semanticLabel] while it collects, with the
///   value "1 star" to "5 stars", "1 heart" to "5 hearts", or "1 of 5" to
///   "5 of 5", in English or Thai, or from [itemLabels]; the value is empty at
///   score 0, and the increase and decrease actions raise and lower the score
///   by one
/// - Holds one Tab stop for the row; Right and Up raise the score by one, and
///   Left and Down lower it, from 1 to 5 with no wrap; Left and Right swap
///   under right-to-left text; Space selects nothing
/// - Shows the focus border on the selected symbol's box, else the first, after
///   a key, never after a pointer press
/// - Asserts in a debug build when [score] is outside 0 to 5, when [onChanged]
///   meets a symbol box under 24 px high, and when it collects with no
///   [semanticLabel]; a release build clamps the score and shows the row only
///   where the box is under 24 px high
/// - Takes a tap or a horizontal drag across the five symbol boxes, never the
///   number, so the iOS and Android tap-target sizes are a declared exception
///   for these symbols
/// - Shows the number beside the symbols, so the score never rests on the
///   fill color alone
/// - Keeps the symbol size at any text scale; only the label grows
/// - Draws the arrow cursor, never the hand, while it only shows
///
/// A [score] of 0, the default, draws five unselected symbols, and a null
/// [label], or an empty one, draws no number. A [customSize] sets the height of
/// each symbol's box, and the gap and number text follow the largest step whose
/// side fits that height, for a dot as for a star. [metrics] replaces the
/// lengths of the step for this row, and [customStyle] its colors; a
/// [customSize] still sets the height.
///
/// The symbols never shrink, so the row needs the width of five symbols (at
/// the large size, 200 px for a star or heart and 150 px for a dot) and
/// overflows in a narrower host; only the number wraps.
class StratumRating extends StratumStatelessWidget {
  const new({
    super.key,
    this.score = 0,
    this.label,
    this.semanticLabel,
    this.itemLabels,
    this.style = StratumRatingStyle.star,
    super.size,
    this.customSize,
    super.disabled,
    super.themeMode,
    this.onChanged,
    this.customStyle,
    this.metrics,
  }) : assert(
         itemLabels == null || itemLabels.length == 5,
         'StratumRating.itemLabels must hold one name for each of the 5 '
         'symbols.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// How many of the five symbols fill, from 0 to 5; a debug build asserts
  /// outside that range, and a release build clamps it.
  final int score;

  /// The text shown after the symbols, such as "4.1"; null or empty draws no
  /// number.
  final String? label;

  /// What a screen reader reads for the row: in place of the built-in phrase
  /// while it only shows, where an empty one counts as unset, and as the name
  /// of the slider while it collects, where it must be set and not empty.
  final String? semanticLabel;

  /// One name for each of the five symbols, in order, for a screen reader to
  /// read while the row collects, the one for the score as the slider's value;
  /// null takes the built-in names.
  final List<String>? itemLabels;

  /// The symbol drawn five times.
  final StratumRatingStyle style;

  /// The height in logical px of each symbol's box; null draws the step of
  /// [size]. A star and a heart are as wide as high, and a dot is three
  /// quarters as wide.
  final double? customSize;

  /// Called with the position, 1 to 5, of the symbol the user picks, never
  /// the one already selected; null leaves the row a display.
  final ValueChanged<int>? onChanged;

  /// This row's own colors, over the theme's; each null field keeps the
  /// themed color.
  final StratumRatingCustomStyle? customStyle;

  /// The lengths this row draws in place of its step's, except the box height
  /// when [customSize] is set; null draws the step.
  final StratumRatingMetrics? metrics;

  @override
  Widget build(BuildContext context) {
    final fit = resolveBoxSize(
      context,
      boxOf: StratumRatingMetrics.sideOf,
      steps: StratumRatingMetrics.steps,
      square: true,
    );
    final side =
        fit.height ?? metrics?.side ?? StratumRatingMetrics.sideOf(fit.step);
    final lengths = (metrics ?? StratumRatingMetrics.resolve(fit.step, side))
        .copyWith(side: side);
    final box = lengths.boxOf(style);
    assertRatingSideCollects(
      owner: 'StratumRating',
      hasOnChanged: onChanged != null,
      box: box,
    );
    assertRatingScoreInRange(owner: 'StratumRating', score: score);
    final shown = clampRatingScore(score);
    final collects = ratingCollects(hasOnChanged: onChanged != null, box: box);
    assertRatingGroupNamed(
      owner: 'StratumRating',
      collects: collects,
      semanticLabel: semanticLabel,
    );
    final theme = resolveTheme(context);
    final colors = theme.color;
    final custom = customStyle;
    final text = label;
    final number = text == null || text.isEmpty ? null : text;
    final selectedFill =
        custom?.selectedFill ??
        switch (style) {
          StratumRatingStyle.star => colors.misc.ratingStar,
          StratumRatingStyle.heart => colors.icon.color.negative,
          StratumRatingStyle.dot => colors.icon.color.brand,
        };
    final motion = context.reducesMotion
        ? AnimationStyle.noAnimation
        : theme.animation.fast;
    Widget symbolBuilder(
      int index,
      bool selected,
      InteractionState state,
      bool dragging,
    ) {
      final base = selected
          ? selectedFill
          : custom?.unselectedFill ?? colors.background.control.progress;
      return _RatingSymbol(
        style: style,
        metrics: lengths,
        fill: _overlaid(colors, base, state),
        stroke: selected
            ? custom?.selectedStroke ?? colors.border.control.solid
            : custom?.unselectedStroke ?? colors.border.control.shaded,
        duration: dragging ? Duration.zero : durationOf(motion),
        curve: curveOf(motion),
      );
    }

    final trailing = number == null
        ? null
        : Text(number, style: _labelStyle(context, lengths));
    final onPicked = onChanged;
    if (collects && onPicked != null) {
      return RatingSlider(
        score: shown,
        symbolSize: box,
        symbolGap: lengths.symbolGap,
        labelGap: lengths.labelGap,
        trailing: trailing,
        semanticLabel: semanticLabel ?? '',
        itemName: _itemName(context),
        symbolBuilder: symbolBuilder,
        onChanged: onPicked,
      );
    }
    final row = RatingRow(
      score: shown,
      symbolSize: box,
      symbolGap: lengths.symbolGap,
      labelGap: lengths.labelGap,
      collects: false,
      symbolBuilder: symbolBuilder,
      trailing: trailing,
    );
    final named = semanticLabel;
    final spoken = named != null && named.isNotEmpty
        ? named
        : builtInLabelsOf(context).ratingShownLabel(number ?? '$shown');
    return MergeSemantics(
      child: Semantics(
        label: spoken,
        enabled: disabled ? false : null,
        excludeSemantics: true,
        child: row,
      ),
    );
  }

  /// A row that only shows reports its disabled state on its own phrase node,
  /// so the base adds no second node; a collecting row keeps the base's.
  @override
  bool get contributesSemantics => onChanged != null;

  /// The names of the five symbols: [itemLabels] when set, else the built-in
  /// name of [style] for the position, in the language of [context].
  String Function(int index) _itemName(BuildContext context) {
    final labels = builtInLabelsOf(context);
    return (index) =>
        ratingItemLabel(itemLabels, index) ??
        switch (style) {
          StratumRatingStyle.star => labels.ratingStarLabel(index + 1),
          StratumRatingStyle.heart => labels.ratingHeartLabel(index + 1),
          StratumRatingStyle.dot => labels.ratingDotLabel(index + 1),
        };
  }

  /// [base] under the press or hover overlay of [state], as the theme
  /// resolves it; the press look wins over the hover look.
  static Color _overlaid(
    StratumColorTokens colors,
    Color base,
    InteractionState state,
  ) {
    if (state.pressed) {
      return Color.alphaBlend(colors.state.pressStrong, base);
    }
    if (state.hovered) {
      return Color.alphaBlend(colors.state.hoverStrong, base);
    }
    return base;
  }

  /// The number text of the step in the primary text color, as the Figma
  /// label draws it, or in the custom label color.
  TextStyle _labelStyle(BuildContext context, StratumRatingMetrics lengths) {
    final style = lengths.labelStyle.colorPrimary;
    final mode = themeMode;
    final built = (mode == null ? style : style.themeMode(mode)).build(context);
    final color = customStyle?.labelColor;
    return color == null ? built : built.copyWith(color: color);
  }
}

/// One symbol, painted in [fill] and [stroke], that crossfades to a new fill
/// or stroke over [duration] on [curve].
class _RatingSymbol extends ImplicitlyAnimatedWidget {
  const new({
    required this.style,
    required this.metrics,
    required this.fill,
    required this.stroke,
    required super.duration,
    required super.curve,
  });

  final StratumRatingStyle style;
  final StratumRatingMetrics metrics;
  final Color fill;
  final Color stroke;

  @override
  ImplicitlyAnimatedWidgetState<_RatingSymbol> createState() =>
      _RatingSymbolState();
}

class _RatingSymbolState extends AnimatedWidgetBaseState<_RatingSymbol> {
  PremultipliedColorTween? _fill;
  PremultipliedColorTween? _stroke;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _fill = visitor(
      _fill,
      widget.fill,
      (value) => PremultipliedColorTween(begin: value as Color),
    ) as PremultipliedColorTween?;
    _stroke = visitor(
      _stroke,
      widget.stroke,
      (value) => PremultipliedColorTween(begin: value as Color),
    ) as PremultipliedColorTween?;
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: widget.metrics.boxOf(widget.style),
    painter: RatingSymbolPainter(
      style: widget.style,
      metrics: widget.metrics,
      fill: _fill!.evaluate(animation)!,
      stroke: _stroke!.evaluate(animation)!,
    ),
  );
}
