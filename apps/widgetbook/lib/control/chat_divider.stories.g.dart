// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chat_divider.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumChatDivider, StoryArgs<StratumChatDivider>>;
typedef _Scenario = StratumChatDividerScenario;
typedef _Defaults = StratumChatDividerDefaults;
typedef _Story = StratumChatDividerStory;
typedef _Args = ChatDividerKnobsArgs;
final StratumChatDividerComponent =
    Component<StratumChatDivider, StoryArgs<StratumChatDivider>>(
      name: componentMeta.name ?? 'StratumChatDivider',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Marks where a day starts in a chat thread: a short label in a badge, with
a thin line on each side.

Also called: Day separator, Date divider.

Words the [day] itself, the same way in every chat: "Today" when [day] is
on the same calendar day as [now], "Yesterday" for the day before, and
otherwise a short date with the month name, in English or Thai by the
locale. Both days read in local time. A [label] replaces that word.

The row fills the width its parent gives and is 40 px tall at the normal
text size; a long label wraps in the badge as the text grows.

## Use when

- Messages in a thread group by day and the reader needs to see where each
  group starts

## Don't use when

- Separating sections outside a chat thread; use the horizontal divider
  instead

## Accessibility

- The label is one node in reading order, so a screen reader announces
  where the day changes; the side lines add no node
- The label carries the meaning, never the lines''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChatDividerScenario =
    Scenario<StratumChatDivider, ChatDividerKnobsArgs>;
typedef StratumChatDividerDefaults =
    Defaults<StratumChatDivider, ChatDividerKnobsArgs>;

class StratumChatDividerStory
    extends Story<StratumChatDivider, ChatDividerKnobsArgs> {
  StratumChatDividerStory({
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

class ChatDividerKnobsArgs extends StoryArgs<StratumChatDivider> {
  ChatDividerKnobsArgs({
    required Arg<RequiredPreset<DateTime>> day,
    required Arg<Preset<DateTime>> now,
    Arg<bool>? showDivider,
    Arg<String?>? label,
    required Arg<Preset<StratumChatDividerCustomStyle>> customStyle,
  }) : this.dayArg = $initArg('day', day, null)!,
       this.nowArg = $initArg('now', now, null)!,
       this.showDividerArg = $initArg(
         'showDivider',
         showDivider,
         BoolArg(true),
       )!,
       this.labelArg = $initArg('label', label, NullableStringArg(null))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ChatDividerKnobsArgs.fixed({
    required RequiredPreset<DateTime> day,
    required Preset<DateTime> now,
    bool showDivider = true,
    String? label = null,
    required Preset<StratumChatDividerCustomStyle> customStyle,
  }) : this.dayArg = $initArg('day', Arg.fixed(day), null)!,
       this.nowArg = $initArg('now', Arg.fixed(now), null)!,
       this.showDividerArg = $initArg(
         'showDivider',
         Arg.fixed(showDivider),
         null,
       )!,
       this.labelArg = $initArg(
         'label',
         label == null ? null : Arg.fixed(label),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<DateTime>> dayArg;

  final Arg<Preset<DateTime>> nowArg;

  final Arg<bool> showDividerArg;

  final Arg<String?>? labelArg;

  final Arg<Preset<StratumChatDividerCustomStyle>> customStyleArg;

  RequiredPreset<DateTime> get day => dayArg.value;

  Preset<DateTime> get now => nowArg.value;

  bool get showDivider => showDividerArg.value;

  String? get label => labelArg?.value;

  Preset<StratumChatDividerCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    dayArg,
    nowArg,
    showDividerArg,
    labelArg,
    customStyleArg,
  ];
}
