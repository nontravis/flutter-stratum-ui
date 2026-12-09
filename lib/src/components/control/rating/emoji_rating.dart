/// @docImport 'package:flutter_stratum_ui/src/components/control/rating/rating.dart';
library;

import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_emoji_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_emotion.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_face_painter.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_row.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a feeling as a row of five faces, from angry to grinning, with one
/// picked, and collects a feeling from a tap or a key when it has an
/// [onChanged].
///
/// Also called: Emoji Rating, Feedback Faces.
///
/// Marks the face at [score], 1 to 5, as picked in the look Figma draws, and
/// no face at 0. The row hugs its content, and each face is a square of the
/// [size] step or of [customSize], with the gap Figma draws between faces.
/// Every change of a face's colors crossfades over the theme's fast motion,
/// and jumps when motion is reduced. With no [onChanged] the row only shows:
/// it has no hover or press look, takes no tap, and holds no Tab stop. With
/// one, and faces of 24 px or more, it collects: a tap, Space, or an arrow key
/// picks a face and calls [onChanged] with its position, 1 to 5, and picking
/// the picked face again changes nothing. Only the face under the pointer
/// shows the hovered or pressed look.
///
/// ## Use when
///
/// - Asking how an experience felt at the end of a flow, such as after a
///   purchase, a support chat, or onboarding
/// - Showing the feeling a user picked earlier
///
/// ## Don't use when
///
/// - Showing a calculated score such as "4.1 out of 5"; use [StratumRating]
///   instead
/// - Collecting a feeling at the small size: its 16 px faces are display only
/// - Adding a number beside the faces; the faces carry the meaning
///
/// ## Accessibility
///
/// - Reads one node for the whole row while it only shows: the name of the
///   picked face, "Not rated" at score 0, in English or Thai; [semanticLabel]
///   replaces it, [itemLabels] replaces the face name, and no face reads alone
/// - Reads a radio group named by [semanticLabel] while it collects, with five
///   radios named "Very dissatisfied", "Dissatisfied", "Neutral", "Satisfied",
///   and "Very satisfied", in English or Thai, or by [itemLabels]; the picked
///   face reads as checked, and none does at score 0
/// - Enters on the picked face, else the first, with one Tab stop; the Left and
///   Right arrows follow the screen, also under right-to-left text, move to the
///   next face, and pick it, wrapping at the ends; Space picks the focused
///   face; Home and End only move focus
/// - Shows the focus ring after a key, never after a pointer press
/// - Asserts in a debug build when [score] is outside 0 to 5, when [onChanged]
///   meets a face side under 24 px, and when it collects with no
///   [semanticLabel]; a release build clamps the score and shows the row only
///   where the side is under 24 px
/// - Keeps each tap box the drawn face, so the iOS and Android tap-target sizes
///   are a declared exception for these faces, and the gap between faces takes
///   no tap
/// - Tells the faces apart by shape, so the pick never rests on the fill color
///   alone
/// - Keeps the face size at any text scale
/// - Draws the arrow cursor, never the hand, while it only shows
///
/// A [score] of 0, the default, marks no face. A [customSize] sets the side of
/// each face, and the face scales with it. [metrics] replaces the lengths of
/// the step for this row, the gap between faces included, and [customStyle]
/// replaces its colors; a [customSize] still sets the side.
///
/// The faces never shrink, so the row needs the width of five faces and four
/// gaps, 232 px at the large size, and overflows in a narrower host.
class StratumEmojiRating extends StratumStatelessWidget {
  const new({
    super.key,
    this.score = 0,
    this.semanticLabel,
    this.itemLabels,
    super.size,
    this.customSize,
    super.disabled,
    super.themeMode,
    this.onChanged,
    this.customStyle,
    this.metrics,
  }) : assert(
         itemLabels == null || itemLabels.length == 5,
         'StratumEmojiRating.itemLabels must hold one name for each of the 5 '
         'faces.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The position of the picked face from angry to grinning, 1 to 5, or 0 for
  /// none; a debug build asserts outside that range, and a release build
  /// clamps it.
  final int score;

  /// What a screen reader reads for the row: in place of the picked feeling
  /// while it only shows, where an empty one counts as unset, and as the name
  /// of the radio group while it collects, where it must be set and not empty.
  final String? semanticLabel;

  /// One name for each of the five faces, from angry to grinning, for a screen
  /// reader to read; null takes the built-in feelings.
  final List<String>? itemLabels;

  /// The side in logical px of each square face; null draws the step of
  /// [size].
  final double? customSize;

  /// Called with the position, 1 to 5, of the face the user picks, never the
  /// one already picked; null leaves the row a display.
  final ValueChanged<int>? onChanged;

  /// This row's own colors, over the theme's; each null field keeps the
  /// themed color.
  final StratumEmojiRatingCustomStyle? customStyle;

  /// The lengths this row draws in place of its step's, the gap between faces
  /// included, except the side when [customSize] is set; null draws the step,
  /// with the gap Figma draws.
  final StratumRatingMetrics? metrics;

  @override
  Widget build(BuildContext context) {
    final fit = resolveBoxSize(
      context,
      boxOf: StratumRatingMetrics.sideOf,
      steps: StratumRatingMetrics.steps,
      square: true,
    );
    final theme = resolveTheme(context);
    final side =
        fit.height ?? metrics?.side ?? StratumRatingMetrics.sideOf(fit.step);
    final lengths =
        (metrics ??
                StratumRatingMetrics.resolve(fit.step, side).copyWith(
                  symbolGap: StratumTheme.of(
                    context,
                    themeMode: themeMode,
                  ).space.xs2,
                ))
            .copyWith(side: side);
    final box = Size.square(lengths.side);
    assertRatingSideCollects(
      owner: 'StratumEmojiRating',
      hasOnChanged: onChanged != null,
      box: box,
    );
    assertRatingScoreInRange(owner: 'StratumEmojiRating', score: score);
    final shown = clampRatingScore(score);
    final collects = ratingCollects(hasOnChanged: onChanged != null, box: box);
    assertRatingGroupNamed(
      owner: 'StratumEmojiRating',
      collects: collects,
      semanticLabel: semanticLabel,
    );
    final colors = theme.color;
    final custom = customStyle;
    final teeth = lengths.hasPageTeeth
        ? colors.background.defaults.normal
        : theme.transparent.white.p100;
    final motion = context.reducesMotion
        ? AnimationStyle.noAnimation
        : theme.animation.fast;
    final itemName = _itemName(context);
    final row = RatingRow(
      score: shown,
      selection: RatingSelection.only,
      symbolSize: Size.square(lengths.side),
      symbolGap: lengths.symbolGap,
      labelGap: lengths.labelGap,
      collects: collects,
      semanticLabel: semanticLabel,
      itemName: collects ? itemName : null,
      onChanged: onChanged,
      symbolBuilder: (index, selected, state, _) {
        final base = selected
            ? custom?.selectedFill ?? colors.misc.ratingEmojiSelected
            : custom?.unselectedFill ?? colors.background.control.progress;
        return _RatingFace(
          emotion: StratumRatingEmotion.values[index],
          metrics: lengths,
          fill: _overlaid(colors, base, state),
          stroke: selected
              ? custom?.selectedStroke ?? colors.border.control.solid
              : custom?.unselectedStroke ?? colors.border.control.shaded,
          parts: selected
              ? custom?.selectedParts ?? colors.misc.ratingEmojiSelectedParts
              : custom?.unselectedParts ?? colors.misc.ratingEmojiParts,
          teeth: teeth,
          duration: durationOf(motion),
          curve: curveOf(motion),
        );
      },
    );
    if (collects) return row;
    final named = semanticLabel;
    final spoken = named != null && named.isNotEmpty
        ? named
        : (shown == 0
              ? builtInLabelsOf(context).ratingNotRatedLabel
              : itemName(shown - 1));
    return MergeSemantics(
      child: Semantics(
        label: spoken,
        enabled: disabled ? false : null,
        excludeSemantics: true,
        child: row,
      ),
    );
  }

  /// A row that only shows reports its disabled state on its own node, so the
  /// base adds no second node; a collecting row keeps the base's.
  @override
  bool get contributesSemantics => onChanged != null;

  /// The names of the five faces: [itemLabels] when set, else the built-in
  /// feeling of the face, in the language of [context].
  String Function(int index) _itemName(BuildContext context) {
    final labels = builtInLabelsOf(context);
    return (index) =>
        ratingItemLabel(itemLabels, index) ??
        switch (StratumRatingEmotion.values[index]) {
          StratumRatingEmotion.angry => labels.ratingFaceAngryLabel,
          StratumRatingEmotion.frowning => labels.ratingFaceFrowningLabel,
          StratumRatingEmotion.neutral => labels.ratingFaceNeutralLabel,
          StratumRatingEmotion.smiling => labels.ratingFaceSmilingLabel,
          StratumRatingEmotion.grinning => labels.ratingFaceGrinningLabel,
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
}

/// One face, painted in the given colors, that crossfades to new colors over
/// [duration] on [curve].
class _RatingFace extends ImplicitlyAnimatedWidget {
  const new({
    required this.emotion,
    required this.metrics,
    required this.fill,
    required this.stroke,
    required this.parts,
    required this.teeth,
    required super.duration,
    required super.curve,
  });

  final StratumRatingEmotion emotion;
  final StratumRatingMetrics metrics;
  final Color fill;
  final Color stroke;
  final Color parts;
  final Color teeth;

  @override
  ImplicitlyAnimatedWidgetState<_RatingFace> createState() =>
      _RatingFaceState();
}

class _RatingFaceState extends AnimatedWidgetBaseState<_RatingFace> {
  PremultipliedColorTween? _fill;
  PremultipliedColorTween? _stroke;
  PremultipliedColorTween? _parts;
  PremultipliedColorTween? _teeth;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _fill = _visit(visitor, _fill, widget.fill);
    _stroke = _visit(visitor, _stroke, widget.stroke);
    _parts = _visit(visitor, _parts, widget.parts);
    _teeth = _visit(visitor, _teeth, widget.teeth);
  }

  PremultipliedColorTween? _visit(
    TweenVisitor<dynamic> visitor,
    PremultipliedColorTween? tween,
    Color target,
  ) => visitor(
    tween,
    target,
    (value) => PremultipliedColorTween(begin: value as Color),
  ) as PremultipliedColorTween?;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(widget.metrics.side),
    painter: RatingFacePainter(
      emotion: widget.emotion,
      metrics: widget.metrics,
      fill: _fill!.evaluate(animation)!,
      stroke: _stroke!.evaluate(animation)!,
      parts: _parts!.evaluate(animation)!,
      teeth: _teeth!.evaluate(animation)!,
    ),
  );
}
