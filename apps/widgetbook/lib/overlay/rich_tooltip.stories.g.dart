// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'rich_tooltip.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumRichTooltip, StoryArgs<StratumRichTooltip>>;
typedef _Scenario = StratumRichTooltipScenario;
typedef _Defaults = StratumRichTooltipDefaults;
typedef _Story = StratumRichTooltipStory;
typedef _Args = RichTooltipKnobsArgs;
final StratumRichTooltipComponent =
    Component<StratumRichTooltip, StoryArgs<StratumRichTooltip>>(
      name: componentMeta.name ?? 'StratumRichTooltip',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws the richer hint bubble: a title, a short body, and an optional media
preview, shortcut, and up to two actions, with a pointing tail.

Also called: Rich Hint, Feature Callout. The bubble only draws; it places,
opens, and closes nothing. Its width is the Figma width, or [customWidth]
when set, the tail not counted: a start or end tail sits outside it. Taller
than its parent allows, it keeps that height and scrolls its content.

## Use when

- A feature needs a sentence of context and a call to action

## Don't use when

- One short phrase is enough; use a simple tooltip instead
- The user works in the panel; use a popover instead

## Content

- Write [title] in one short phrase under about 50 characters, in sentence
  case, and [description] in one or two plain sentences
- Give each action a verb label, and at most two actions
- A null or empty [title], [description], [primaryActionLabel], or
  [secondaryActionLabel] draws nothing for that part
- The caps of [shortcut] show while the hint visibility shows hints

## Accessibility

- With no action and no preview that opens, the bubble stays hidden from
  the screen reader: its text names or describes the trigger, which carries
  the label
- With an action or a preview that opens, the bubble reads as a region
  named by [title], or by the label of the trigger holding it when it has
  none; each action reads as a button named by its label and takes a Tab
  stop in reading order; the bubble adds no tap target of its own; a tap on
  the bubble or the shortcut caps runs nothing
- A scrolling bubble with no control takes no Tab stop for its scroll box
- Wraps its text and grows with it at a larger text scale
- Moves and resizes nothing itself, so reduced motion changes nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRichTooltipScenario =
    Scenario<StratumRichTooltip, RichTooltipKnobsArgs>;
typedef StratumRichTooltipDefaults =
    Defaults<StratumRichTooltip, RichTooltipKnobsArgs>;

class StratumRichTooltipStory
    extends Story<StratumRichTooltip, RichTooltipKnobsArgs> {
  StratumRichTooltipStory({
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

class RichTooltipKnobsArgs extends StoryArgs<StratumRichTooltip> {
  RichTooltipKnobsArgs({
    required Arg<Preset<String>> title,
    required Arg<Preset<String>> description,
    required Arg<Preset<StratumMediaPreview>> image,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    required Arg<Preset<String>> primaryActionLabel,
    required Arg<Preset<String>> secondaryActionLabel,
    Arg<StratumOverlaySide?>? tailSide,
    Arg<double>? tailOffset,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
  }) : this.titleArg = $initArg('title', title, null)!,
       this.descriptionArg = $initArg('description', description, null)!,
       this.imageArg = $initArg('image', image, null)!,
       this.shortcutArg = $initArg('shortcut', shortcut, null)!,
       this.primaryActionLabelArg = $initArg(
         'primaryActionLabel',
         primaryActionLabel,
         null,
       )!,
       this.secondaryActionLabelArg = $initArg(
         'secondaryActionLabel',
         secondaryActionLabel,
         null,
       )!,
       this.tailSideArg = $initArg(
         'tailSide',
         tailSide,
         NullableEnumArg<StratumOverlaySide>(
           null,
           values: StratumOverlaySide.values,
         ),
       )!,
       this.tailOffsetArg = $initArg('tailOffset', tailOffset, DoubleArg(0.5))!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  RichTooltipKnobsArgs.fixed({
    required Preset<String> title,
    required Preset<String> description,
    required Preset<StratumMediaPreview> image,
    required Preset<StratumKeyboardShortcut> shortcut,
    required Preset<String> primaryActionLabel,
    required Preset<String> secondaryActionLabel,
    StratumOverlaySide? tailSide = null,
    double tailOffset = 0.5,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.imageArg = $initArg('image', Arg.fixed(image), null)!,
       this.shortcutArg = $initArg('shortcut', Arg.fixed(shortcut), null)!,
       this.primaryActionLabelArg = $initArg(
         'primaryActionLabel',
         Arg.fixed(primaryActionLabel),
         null,
       )!,
       this.secondaryActionLabelArg = $initArg(
         'secondaryActionLabel',
         Arg.fixed(secondaryActionLabel),
         null,
       )!,
       this.tailSideArg = $initArg(
         'tailSide',
         tailSide == null ? null : Arg.fixed(tailSide),
         null,
       ),
       this.tailOffsetArg = $initArg(
         'tailOffset',
         Arg.fixed(tailOffset),
         null,
       )!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<Preset<String>> titleArg;

  final Arg<Preset<String>> descriptionArg;

  final Arg<Preset<StratumMediaPreview>> imageArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<Preset<String>> primaryActionLabelArg;

  final Arg<Preset<String>> secondaryActionLabelArg;

  final Arg<StratumOverlaySide?>? tailSideArg;

  final Arg<double> tailOffsetArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<ThemeMode?>? themeModeArg;

  Preset<String> get title => titleArg.value;

  Preset<String> get description => descriptionArg.value;

  Preset<StratumMediaPreview> get image => imageArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  Preset<String> get primaryActionLabel => primaryActionLabelArg.value;

  Preset<String> get secondaryActionLabel => secondaryActionLabelArg.value;

  StratumOverlaySide? get tailSide => tailSideArg?.value;

  double get tailOffset => tailOffsetArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    imageArg,
    shortcutArg,
    primaryActionLabelArg,
    secondaryActionLabelArg,
    tailSideArg,
    tailOffsetArg,
    customWidthArg,
    themeModeArg,
  ];
}
