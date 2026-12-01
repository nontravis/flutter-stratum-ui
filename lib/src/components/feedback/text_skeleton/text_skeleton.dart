import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton_lines.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// Holds the place of one or more lines of text, such as a headline or a
/// paragraph, while the real copy loads.
///
/// Also called: Shimmer, Content Loader.
///
/// Draws a bar as tall as [fontSize] at the text scale, inside a row of the
/// theme's `text-skeleton.row-height` for that size at the same scale, so the
/// layout does not jump when the copy arrives. The bar is [length] of the
/// width, on the [align] side, which mirrors in right-to-left text. With
/// [lines] above one, every line but the last is full and the last takes
/// [length]; `random` picks each line's step from [seed], the same on every
/// platform. The parent must bound its width; a `Row` child needs an
/// `Expanded`. Runs one shimmer for all its lines on the theme's loading
/// colors when no skeleton mode surrounds it, holds the base color while
/// `context.reducesMotion` is true, and stays out of the semantics tree.
///
/// ## Use when
///
/// - Lines of text arrive after a request and their rough number and length
///   are known
/// - Several shapes show together; wrap them in one [StratumSkeleton], which
///   paints them on one shimmer, where each bare shape runs its own
///
/// ## Don't use when
///
/// - The loading content is a picture or a rectangular block; use
///   [StratumSquareSkeleton] instead
/// - The loading content is round, such as a profile photo; use
///   [StratumOvalSkeleton] instead
/// - A whole list of rows is loading; use [StratumListSkeleton] instead
///
/// ## Accessibility
///
/// - Hides the bar from screen readers; mark the region busy from the
///   skeleton mode or from the app
/// - Honors reduced motion by showing the shape without the shimmer
class StratumTextSkeleton extends StratumStatelessWidget {
  const new({
    super.key,
    super.themeMode,
    this.fontSize = FontSize.s10,
    this.length = StratumTextSkeletonLength.oneFifth,
    this.align = StratumTextSkeletonAlign.start,
    this.lines = 1,
    this.seed = 0,
  }) : assert(lines >= 1, 'lines must be at least 1');

  /// The size of the text the bar stands for; the bar is this tall, scaled
  /// by the text scale.
  final FontSize fontSize;

  /// How much of the width the bar takes.
  final StratumTextSkeletonLength length;

  /// Which side of the row the bar sits on.
  final StratumTextSkeletonAlign align;

  /// How many lines of text the skeleton stands for, at least 1.
  final int lines;

  /// Picks the steps of `random`; the same seed draws the same widths.
  final int seed;

  /// False: the shape is decoration and adds no node to the semantics tree.
  @override
  bool get contributesSemantics => false;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final bar = MediaQuery.textScalerOf(context).scale(fontSize.value);
    final row =
        theme.component.textSkeleton.rowHeight(fontSize) *
        (bar / fontSize.value);
    final rows = [
      for (final step in textSkeletonLineLengths(
        lines: lines,
        length: length,
        seed: seed,
      ))
        ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsetsDirectional.symmetric(
              vertical: math.max(0.0, row - bar) / 2,
            ),
          ),
          child: Align(
            alignment: align.alignment,
            heightFactor: 1,
            child: FractionallySizedBox(
              widthFactor: step.share,
              child: SkeletonShape(
                radius: theme.radius.xs,
                height: bar,
                themeMode: themeMode,
              ),
            ),
          ),
        ),
    ];
    return SkeletonZone(
      themeMode: themeMode,
      child: ColumnLayout(mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}
