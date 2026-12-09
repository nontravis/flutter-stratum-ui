// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'rating.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumRating, StoryArgs<StratumRating>>;
typedef _Scenario = StratumRatingScenario;
typedef _Defaults = StratumRatingDefaults;
typedef _Story = StratumRatingStory;
typedef _Args = RatingKnobsArgs;
final StratumRatingComponent =
    Component<StratumRating, StoryArgs<StratumRating>>(
      name: componentMeta.name ?? 'StratumRating',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a score as a row of five stars, hearts, or dots with its number
beside them, and collects a score from a tap, a horizontal drag, or a key
when it has an [onChanged].

Also called: Star Rating, Review Score.

Fills the first [score] of five symbols in the look Figma draws for its
[style], and shows [label], the exact value such as "4.1", in number text
after them. The row hugs its content, and each symbol is a box of the
[size] step or of [customSize]: square for a star and a heart, three
quarters as wide as it is high for a dot. Every change of a symbol's fill
or stroke crossfades over the theme's fast motion, except while a drag moves
the fill, and jumps when motion is reduced.
With no [onChanged] the row only shows: it has no hover or press look,
takes no tap, and holds no Tab stop. With one, and symbol boxes 24 px or
more high, it collects as one slider: a tap on a symbol, an arrow key, or a
screen reader's increase or decrease calls [onChanged] with the new score,
1 to 5, Space selects nothing, and selecting the selected symbol again
changes nothing. A horizontal drag across the symbols fills up to the one
under the pointer, 1 before the first and 5 past the last, and calls
[onChanged] once on lift; a cancelled drag restores the score. Only the
symbol under the pointer shows the hovered or pressed look.

## Use when

- Showing a calculated score, such as a product's review average, with its
  number
- Collecting a score from 1 to 5, such as in a review form

## Don't use when

- Collecting a feeling in a survey; use [StratumEmojiRating] instead
- Collecting a score at the small size: its boxes are under 24 px high, so
  they are display only

## Accessibility

- Reads one node for the whole row while it only shows, "Rated [label] out
  of 5", or the score in place of [label] when it is null, in English or
  Thai; [semanticLabel] replaces the phrase, and no symbol reads alone
- Reads one slider named by [semanticLabel] while it collects, with the
  value "1 star" to "5 stars", "1 heart" to "5 hearts", or "1 of 5" to
  "5 of 5", in English or Thai, or from [itemLabels]; the value is empty at
  score 0, and the increase and decrease actions raise and lower the score
  by one
- Holds one Tab stop for the row; Right and Up raise the score by one, and
  Left and Down lower it, from 1 to 5 with no wrap; Left and Right swap
  under right-to-left text; Space selects nothing
- Shows the focus border on the selected symbol's box, else the first, after
  a key, never after a pointer press
- Asserts in a debug build when [score] is outside 0 to 5, when [onChanged]
  meets a symbol box under 24 px high, and when it collects with no
  [semanticLabel]; a release build clamps the score and shows the row only
  where the box is under 24 px high
- Takes a tap or a horizontal drag across the five symbol boxes, never the
  number, so the iOS and Android tap-target sizes are a declared exception
  for these symbols
- Shows the number beside the symbols, so the score never rests on the
  fill color alone
- Keeps the symbol size at any text scale; only the label grows
- Draws the arrow cursor, never the hand, while it only shows

A [score] of 0, the default, draws five unselected symbols, and a null
[label], or an empty one, draws no number. A [customSize] sets the height of
each symbol's box, and the gap and number text follow the largest step whose
side fits that height, for a dot as for a star. [metrics] replaces the
lengths of the step for this row, and [customStyle] its colors; a
[customSize] still sets the height.

The symbols never shrink, so the row needs the width of five symbols (at
the large size, 200 px for a star or heart and 150 px for a dot) and
overflows in a narrower host; only the number wraps.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRatingScenario = Scenario<StratumRating, RatingKnobsArgs>;
typedef StratumRatingDefaults = Defaults<StratumRating, RatingKnobsArgs>;

class StratumRatingStory extends Story<StratumRating, RatingKnobsArgs> {
  StratumRatingStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  });
}

class RatingKnobsArgs extends StoryArgs<StratumRating> {
  RatingKnobsArgs({
    Arg<int>? score,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<List<String>>> itemLabels,
    Arg<StratumRatingStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumRatingCustomStyle>> customStyle,
    required Arg<Preset<StratumRatingMetrics>> metrics,
    Arg<bool>? selectable,
  }) : this.scoreArg = $initArg('score', score, IntArg(4))!,
       this.labelArg = $initArg('label', label, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.itemLabelsArg = $initArg('itemLabels', itemLabels, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumRatingStyle>(
           StratumRatingStyle.star,
           values: StratumRatingStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.selectableArg = $initArg('selectable', selectable, BoolArg(false))!;

  RatingKnobsArgs.fixed({
    int score = 4,
    required Preset<String> label,
    required Preset<String> semanticLabel,
    required Preset<List<String>> itemLabels,
    StratumRatingStyle style = StratumRatingStyle.star,
    WidgetSize? size = null,
    required Preset<double> customSize,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumRatingCustomStyle> customStyle,
    required Preset<StratumRatingMetrics> metrics,
    bool selectable = false,
  }) : this.scoreArg = $initArg('score', Arg.fixed(score), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.itemLabelsArg = $initArg(
         'itemLabels',
         Arg.fixed(itemLabels),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.selectableArg = $initArg(
         'selectable',
         Arg.fixed(selectable),
         null,
       )!;

  final Arg<int> scoreArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<List<String>>> itemLabelsArg;

  final Arg<StratumRatingStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumRatingCustomStyle>> customStyleArg;

  final Arg<Preset<StratumRatingMetrics>> metricsArg;

  final Arg<bool> selectableArg;

  int get score => scoreArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<List<String>> get itemLabels => itemLabelsArg.value;

  StratumRatingStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumRatingCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumRatingMetrics> get metrics => metricsArg.value;

  bool get selectable => selectableArg.value;

  @override
  List<Arg?> get list => [
    scoreArg,
    labelArg,
    semanticLabelArg,
    itemLabelsArg,
    styleArg,
    sizeArg,
    customSizeArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    selectableArg,
  ];
}
