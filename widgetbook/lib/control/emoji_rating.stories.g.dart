// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'emoji_rating.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumEmojiRating, StoryArgs<StratumEmojiRating>>;
typedef _Scenario = StratumEmojiRatingScenario;
typedef _Defaults = StratumEmojiRatingDefaults;
typedef _Story = StratumEmojiRatingStory;
typedef _Args = EmojiRatingKnobsArgs;
final StratumEmojiRatingComponent =
    Component<StratumEmojiRating, StoryArgs<StratumEmojiRating>>(
      name: componentMeta.name ?? 'StratumEmojiRating',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a feeling as a row of five faces, from angry to grinning, with one
picked, and collects a feeling from a tap or a key when it has an
[onChanged].

Also called: Emoji Rating, Feedback Faces.

Marks the face at [score], 1 to 5, as picked in the look Figma draws, and
no face at 0. The row hugs its content, and each face is a square of the
[size] step or of [customSize], with the gap Figma draws between faces.
Every change of a face's colors crossfades over the theme's fast motion,
and jumps when motion is reduced. With no [onChanged] the row only shows:
it has no hover or press look, takes no tap, and holds no Tab stop. With
one, and faces of 24 px or more, it collects: a tap, Space, or an arrow key
picks a face and calls [onChanged] with its position, 1 to 5, and picking
the picked face again changes nothing. Only the face under the pointer
shows the hovered or pressed look.

## Use when

- Asking how an experience felt at the end of a flow, such as after a
  purchase, a support chat, or onboarding
- Showing the feeling a user picked earlier

## Don't use when

- Showing a calculated score such as "4.1 out of 5"; use [StratumRating]
  instead
- Collecting a feeling at the small size: its 16 px faces are display only
- Adding a number beside the faces; the faces carry the meaning

## Accessibility

- Reads one node for the whole row while it only shows: the name of the
  picked face, "Not rated" at score 0, in English or Thai; [semanticLabel]
  replaces it, [itemLabels] replaces the face name, and no face reads alone
- Reads a radio group named by [semanticLabel] while it collects, with five
  radios named "Very dissatisfied", "Dissatisfied", "Neutral", "Satisfied",
  and "Very satisfied", in English or Thai, or by [itemLabels]; the picked
  face reads as checked, and none does at score 0
- Enters on the picked face, else the first, with one Tab stop; the Left and
  Right arrows follow the screen, also under right-to-left text, move to the
  next face, and pick it, wrapping at the ends; Space picks the focused
  face; Home and End only move focus
- Shows the focus ring after a key, never after a pointer press
- Asserts in a debug build when [score] is outside 0 to 5, when [onChanged]
  meets a face side under 24 px, and when it collects with no
  [semanticLabel]; a release build clamps the score and shows the row only
  where the side is under 24 px
- Keeps each tap box the drawn face, so the iOS and Android tap-target sizes
  are a declared exception for these faces, and the gap between faces takes
  no tap
- Tells the faces apart by shape, so the pick never rests on the fill color
  alone
- Keeps the face size at any text scale
- Draws the arrow cursor, never the hand, while it only shows

A [score] of 0, the default, marks no face. A [customSize] sets the side of
each face, and the face scales with it. [metrics] replaces the lengths of
the step for this row, the gap between faces included, and [customStyle]
replaces its colors; a [customSize] still sets the side.

The faces never shrink, so the row needs the width of five faces and four
gaps, 232 px at the large size, and overflows in a narrower host.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumEmojiRatingScenario =
    Scenario<StratumEmojiRating, EmojiRatingKnobsArgs>;
typedef StratumEmojiRatingDefaults =
    Defaults<StratumEmojiRating, EmojiRatingKnobsArgs>;

class StratumEmojiRatingStory
    extends Story<StratumEmojiRating, EmojiRatingKnobsArgs> {
  StratumEmojiRatingStory({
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

class EmojiRatingKnobsArgs extends StoryArgs<StratumEmojiRating> {
  EmojiRatingKnobsArgs({
    Arg<int>? score,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<List<String>>> itemLabels,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumEmojiRatingCustomStyle>> customStyle,
    required Arg<Preset<StratumRatingMetrics>> metrics,
    Arg<bool>? selectable,
  }) : this.scoreArg = $initArg('score', score, IntArg(4))!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.itemLabelsArg = $initArg('itemLabels', itemLabels, null)!,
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

  EmojiRatingKnobsArgs.fixed({
    int score = 4,
    required Preset<String> semanticLabel,
    required Preset<List<String>> itemLabels,
    WidgetSize? size = null,
    required Preset<double> customSize,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumEmojiRatingCustomStyle> customStyle,
    required Preset<StratumRatingMetrics> metrics,
    bool selectable = false,
  }) : this.scoreArg = $initArg('score', Arg.fixed(score), null)!,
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

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<List<String>>> itemLabelsArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumEmojiRatingCustomStyle>> customStyleArg;

  final Arg<Preset<StratumRatingMetrics>> metricsArg;

  final Arg<bool> selectableArg;

  int get score => scoreArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<List<String>> get itemLabels => itemLabelsArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumEmojiRatingCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumRatingMetrics> get metrics => metricsArg.value;

  bool get selectable => selectableArg.value;

  @override
  List<Arg?> get list => [
    scoreArg,
    semanticLabelArg,
    itemLabelsArg,
    sizeArg,
    customSizeArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    selectableArg,
  ];
}
