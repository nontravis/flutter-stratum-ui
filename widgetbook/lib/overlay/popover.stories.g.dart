// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'popover.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumPopover, StoryArgs<StratumPopover>>;
typedef _Scenario = StratumPopoverScenario;
typedef _Defaults = StratumPopoverDefaults;
typedef _Story = StratumPopoverStory;
typedef _Args = PopoverKnobsArgs;
final StratumPopoverComponent =
    Component<StratumPopover, StoryArgs<StratumPopover>>(
      name: componentMeta.name ?? 'StratumPopover',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws the content of a popover: an optional image, a title, a description,
a link, a slot of the caller's own, and up to three buttons, on a
[StratumBasePopover].

Also called: Panel, Flyout. The popover only draws; it places and opens
nothing. A button closes the container popover it sits in, then runs its
callback, unless its `...ClosesPopover` flag is false, and does no more on
its own. Its width is the Figma width, or
[customWidth] when set. The compact [type] draws the [content] slot alone
and ignores every other part. A [tailSide] draws the pointing tail on that
side; a container passes the side and offset its overlay reports.

## Use when

- A control opens details or a quick task, such as a short form or a few
  options, and the user then returns to the page

## Don't use when

- The content is a hint that closes on its own; use a tooltip instead
- The task is long, scrolls, or must block the page; use a modal instead

## Content

- Write [title] in a short phrase of five words or fewer, in sentence case,
  and [description] in one to three sentences
- Give it one primary button, and add a secondary one only for a real
  alternative
- A null or empty [title], [description], [primaryLabel], [secondaryLabel],
  or [tertiaryLabel] draws nothing for that part

## Accessibility

- Each button reads as a button named by its label, and [link] reads as
  the link its caller builds; all take a Tab stop in reading order
- Inside a container the title names the popover's region, so the title
  text itself is not read a second time
- The popover adds no tap target of its own
- Wraps its text and grows with it at a larger text scale
- Moves and resizes nothing itself, so reduced motion changes nothing
- The light description reads under 4.5:1, which is the Figma look''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumPopoverScenario = Scenario<StratumPopover, PopoverKnobsArgs>;
typedef StratumPopoverDefaults = Defaults<StratumPopover, PopoverKnobsArgs>;

class StratumPopoverStory extends Story<StratumPopover, PopoverKnobsArgs> {
  StratumPopoverStory({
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

class PopoverKnobsArgs extends StoryArgs<StratumPopover> {
  PopoverKnobsArgs({
    required Arg<Preset<String>> title,
    required Arg<Preset<String>> description,
    required Arg<Preset<StratumImage>> image,
    required Arg<Preset<Widget>> link,
    Arg<SlotPreset>? content,
    required Arg<Preset<String>> primaryLabel,
    required Arg<Preset<String>> secondaryLabel,
    required Arg<Preset<String>> tertiaryLabel,
    Arg<bool>? primaryClosesPopover,
    Arg<bool>? secondaryClosesPopover,
    Arg<bool>? tertiaryClosesPopover,
    Arg<StratumOverlaySide?>? tailSide,
    Arg<double>? tailOffset,
    Arg<StratumPopoverType>? type,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
  }) : this.titleArg = $initArg('title', title, null)!,
       this.descriptionArg = $initArg('description', description, null)!,
       this.imageArg = $initArg('image', image, null)!,
       this.linkArg = $initArg('link', link, null)!,
       this.contentArg = $initArg(
         'content',
         content,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.primaryLabelArg = $initArg('primaryLabel', primaryLabel, null)!,
       this.secondaryLabelArg = $initArg(
         'secondaryLabel',
         secondaryLabel,
         null,
       )!,
       this.tertiaryLabelArg = $initArg('tertiaryLabel', tertiaryLabel, null)!,
       this.primaryClosesPopoverArg = $initArg(
         'primaryClosesPopover',
         primaryClosesPopover,
         BoolArg(true),
       )!,
       this.secondaryClosesPopoverArg = $initArg(
         'secondaryClosesPopover',
         secondaryClosesPopover,
         BoolArg(true),
       )!,
       this.tertiaryClosesPopoverArg = $initArg(
         'tertiaryClosesPopover',
         tertiaryClosesPopover,
         BoolArg(true),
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
       this.typeArg = $initArg(
         'type',
         type,
         EnumArg<StratumPopoverType>(
           StratumPopoverType.full,
           values: StratumPopoverType.values,
         ),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  PopoverKnobsArgs.fixed({
    required Preset<String> title,
    required Preset<String> description,
    required Preset<StratumImage> image,
    required Preset<Widget> link,
    SlotPreset content = SlotPreset.none,
    required Preset<String> primaryLabel,
    required Preset<String> secondaryLabel,
    required Preset<String> tertiaryLabel,
    bool primaryClosesPopover = true,
    bool secondaryClosesPopover = true,
    bool tertiaryClosesPopover = true,
    StratumOverlaySide? tailSide = null,
    double tailOffset = 0.5,
    StratumPopoverType type = StratumPopoverType.full,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.imageArg = $initArg('image', Arg.fixed(image), null)!,
       this.linkArg = $initArg('link', Arg.fixed(link), null)!,
       this.contentArg = $initArg('content', Arg.fixed(content), null)!,
       this.primaryLabelArg = $initArg(
         'primaryLabel',
         Arg.fixed(primaryLabel),
         null,
       )!,
       this.secondaryLabelArg = $initArg(
         'secondaryLabel',
         Arg.fixed(secondaryLabel),
         null,
       )!,
       this.tertiaryLabelArg = $initArg(
         'tertiaryLabel',
         Arg.fixed(tertiaryLabel),
         null,
       )!,
       this.primaryClosesPopoverArg = $initArg(
         'primaryClosesPopover',
         Arg.fixed(primaryClosesPopover),
         null,
       )!,
       this.secondaryClosesPopoverArg = $initArg(
         'secondaryClosesPopover',
         Arg.fixed(secondaryClosesPopover),
         null,
       )!,
       this.tertiaryClosesPopoverArg = $initArg(
         'tertiaryClosesPopover',
         Arg.fixed(tertiaryClosesPopover),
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
       this.typeArg = $initArg('type', Arg.fixed(type), null)!,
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

  final Arg<Preset<StratumImage>> imageArg;

  final Arg<Preset<Widget>> linkArg;

  final Arg<SlotPreset> contentArg;

  final Arg<Preset<String>> primaryLabelArg;

  final Arg<Preset<String>> secondaryLabelArg;

  final Arg<Preset<String>> tertiaryLabelArg;

  final Arg<bool> primaryClosesPopoverArg;

  final Arg<bool> secondaryClosesPopoverArg;

  final Arg<bool> tertiaryClosesPopoverArg;

  final Arg<StratumOverlaySide?>? tailSideArg;

  final Arg<double> tailOffsetArg;

  final Arg<StratumPopoverType> typeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<ThemeMode?>? themeModeArg;

  Preset<String> get title => titleArg.value;

  Preset<String> get description => descriptionArg.value;

  Preset<StratumImage> get image => imageArg.value;

  Preset<Widget> get link => linkArg.value;

  SlotPreset get content => contentArg.value;

  Preset<String> get primaryLabel => primaryLabelArg.value;

  Preset<String> get secondaryLabel => secondaryLabelArg.value;

  Preset<String> get tertiaryLabel => tertiaryLabelArg.value;

  bool get primaryClosesPopover => primaryClosesPopoverArg.value;

  bool get secondaryClosesPopover => secondaryClosesPopoverArg.value;

  bool get tertiaryClosesPopover => tertiaryClosesPopoverArg.value;

  StratumOverlaySide? get tailSide => tailSideArg?.value;

  double get tailOffset => tailOffsetArg.value;

  StratumPopoverType get type => typeArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    imageArg,
    linkArg,
    contentArg,
    primaryLabelArg,
    secondaryLabelArg,
    tertiaryLabelArg,
    primaryClosesPopoverArg,
    secondaryClosesPopoverArg,
    tertiaryClosesPopoverArg,
    tailSideArg,
    tailOffsetArg,
    typeArg,
    customWidthArg,
    themeModeArg,
  ];
}
