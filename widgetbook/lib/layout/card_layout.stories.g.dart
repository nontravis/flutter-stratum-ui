// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'card_layout.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<CardLayout, StoryArgs<CardLayout>>;
typedef _Scenario = CardLayoutScenario;
typedef _Defaults = CardLayoutDefaults;
typedef _Story = CardLayoutStory;
typedef _Args = CardLayoutKnobsArgs;
final CardLayoutComponent = Component<CardLayout, StoryArgs<CardLayout>>(
  name: componentMeta.name ?? 'CardLayout',
  path: componentMeta.path ?? 'layout',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''A card of three stacked slots: an optional [top], an optional [tab], and a
required [body], on a surface drawn from theme tokens.

A null [top] or [tab] draws no row and leaves no gap. Every slot fills the
card's width, and the card's height follows its content, so a card sits
in a scrolling list with no height bound. Under an unbounded width, such
as a horizontal list, the card is as wide as its widest slot and every
slot fills that width. The card has no empty mode: show an empty card by
passing the empty-state content as [body].

The card clips to its shape: keep a focusable control inset from the
card's edge so its outside focus ring is not cut, and leave 1 px of room
in a clipping parent so a round card's outside border shows. A scrolling
[body] needs a bounded height: give the card a height in [customStyle] and
wrap the scrolling widget in an `Expanded`.

The card is one semantics container with no label of its own. It takes no
focus and no tap, so Tab moves through the controls inside it in the order
[top], [tab], [body].

[type] picks the look; [customStyle] merges over it, so every field it
sets wins.''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $RecipeFormRow..$generatedName = 'RecipeFormRow',
    $RecipeCard..$generatedName = 'RecipeCard',
    $RecipeListItem..$generatedName = 'RecipeListItem',
    $RecipeToolbar..$generatedName = 'RecipeToolbar',
    $RecipePageWithDrawer..$generatedName = 'RecipePageWithDrawer',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef CardLayoutScenario = Scenario<CardLayout, CardLayoutKnobsArgs>;
typedef CardLayoutDefaults = Defaults<CardLayout, CardLayoutKnobsArgs>;

class CardLayoutStory extends Story<CardLayout, CardLayoutKnobsArgs> {
  CardLayoutStory({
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

class CardLayoutKnobsArgs extends StoryArgs<CardLayout> {
  CardLayoutKnobsArgs({
    Arg<SlotPreset>? top,
    Arg<SlotPreset>? tab,
    Arg<SlotPreset>? body,
    Arg<CardLayoutType>? type,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.topArg = $initArg(
         'top',
         top,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.tabArg = $initArg(
         'tab',
         tab,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.bodyArg = $initArg(
         'body',
         body,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.typeArg = $initArg(
         'type',
         type,
         EnumArg<CardLayoutType>(
           CardLayoutType.round,
           values: CardLayoutType.values,
         ),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  CardLayoutKnobsArgs.fixed({
    SlotPreset top = SlotPreset.slot,
    SlotPreset tab = SlotPreset.none,
    SlotPreset body = SlotPreset.slot,
    CardLayoutType type = CardLayoutType.round,
    required Preset<WidgetStyle> customStyle,
  }) : this.topArg = $initArg('top', Arg.fixed(top), null)!,
       this.tabArg = $initArg('tab', Arg.fixed(tab), null)!,
       this.bodyArg = $initArg('body', Arg.fixed(body), null)!,
       this.typeArg = $initArg('type', Arg.fixed(type), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<SlotPreset> topArg;

  final Arg<SlotPreset> tabArg;

  final Arg<SlotPreset> bodyArg;

  final Arg<CardLayoutType> typeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  SlotPreset get top => topArg.value;

  SlotPreset get tab => tabArg.value;

  SlotPreset get body => bodyArg.value;

  CardLayoutType get type => typeArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [topArg, tabArg, bodyArg, typeArg, customStyleArg];
}
