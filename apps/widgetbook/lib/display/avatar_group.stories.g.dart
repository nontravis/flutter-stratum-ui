// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'avatar_group.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumAvatarGroup, StoryArgs<StratumAvatarGroup>>;
typedef _Scenario = StratumAvatarGroupScenario;
typedef _Defaults = StratumAvatarGroupDefaults;
typedef _Story = StratumAvatarGroupStory;
typedef _Args = AvatarGroupKnobsArgs;
final StratumAvatarGroupComponent =
    Component<StratumAvatarGroup, StoryArgs<StratumAvatarGroup>>(
      name: componentMeta.name ?? 'StratumAvatarGroup',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows people who share one item, such as assignees, as an overlapping row
of circle avatars with a button counting the rest.

The row shows the first [members] that fit its parent's width in one run,
at most [maxAvatars] of them when it is set; the overflow button counts
every member it hides, in the same frame the members change. With
[maxAvatars] unset the row fills its parent's width, so a parent of
unbounded width fails a debug assertion and, in a release build, lays the
row out the width of five members and the overflow button: fewer show
when the window holds fewer, and six when there are exactly six, since six
take that same width. Each avatar and the button sit in a ring of the
theme's page background color, and each later one paints over the one
before.

A [customHeight] sets the row's height: the inner parts keep the largest
step that fits it, and the avatars and the overflow button take what
their rings leave. A [customWidth] sets the box the row cuts its members
to.

## Use when

- Two or more people share a task, document, or meeting
- Showing who is active in a shared file or workspace

## Don't use when

- Only one person is shown; use [StratumCircleAvatar] instead
- The viewer must scan each person by name or rank

## Accessibility

- The group reads as one node named by [label], else "{n} people"
- Each shown avatar reads its member's name, as a circle avatar does
- The overflow button reads [overflowLabel], else "Show {n} more people"
- Where a member's own tap area would fall under 24 px, as at extra tiny,
  tiny, and small, a group [onPressed] makes the whole row one button
  named by the group's name
- A disabled group dims each avatar and the overflow button once,
  takes no press and no focus, and reads each avatar as disabled''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumAvatarGroupScenario =
    Scenario<StratumAvatarGroup, AvatarGroupKnobsArgs>;
typedef StratumAvatarGroupDefaults =
    Defaults<StratumAvatarGroup, AvatarGroupKnobsArgs>;

class StratumAvatarGroupStory
    extends Story<StratumAvatarGroup, AvatarGroupKnobsArgs> {
  StratumAvatarGroupStory({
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

class AvatarGroupKnobsArgs extends StoryArgs<StratumAvatarGroup> {
  AvatarGroupKnobsArgs({
    required Arg<RequiredPreset<List<StratumAvatarGroupMember>>> members,
    required Arg<Preset<int>> total,
    required Arg<Preset<int>> maxAvatars,
    Arg<bool>? showOverflow,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> overflowLabel,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    required Arg<Preset<StratumAvatarGroupStyle>> customStyle,
    required Arg<Preset<StratumAvatarGroupMetrics>> metrics,
    Arg<bool>? pressable,
  }) : this.membersArg = $initArg('members', members, null)!,
       this.totalArg = $initArg('total', total, null)!,
       this.maxAvatarsArg = $initArg('maxAvatars', maxAvatars, null)!,
       this.showOverflowArg = $initArg(
         'showOverflow',
         showOverflow,
         BoolArg(true),
       )!,
       this.labelArg = $initArg('label', label, null)!,
       this.overflowLabelArg = $initArg('overflowLabel', overflowLabel, null)!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(false))!;

  AvatarGroupKnobsArgs.fixed({
    required RequiredPreset<List<StratumAvatarGroupMember>> members,
    required Preset<int> total,
    required Preset<int> maxAvatars,
    bool showOverflow = true,
    required Preset<String> label,
    required Preset<String> overflowLabel,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    required Preset<StratumAvatarGroupStyle> customStyle,
    required Preset<StratumAvatarGroupMetrics> metrics,
    bool pressable = false,
  }) : this.membersArg = $initArg('members', Arg.fixed(members), null)!,
       this.totalArg = $initArg('total', Arg.fixed(total), null)!,
       this.maxAvatarsArg = $initArg(
         'maxAvatars',
         Arg.fixed(maxAvatars),
         null,
       )!,
       this.showOverflowArg = $initArg(
         'showOverflow',
         Arg.fixed(showOverflow),
         null,
       )!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.overflowLabelArg = $initArg(
         'overflowLabel',
         Arg.fixed(overflowLabel),
         null,
       )!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!;

  final Arg<RequiredPreset<List<StratumAvatarGroupMember>>> membersArg;

  final Arg<Preset<int>> totalArg;

  final Arg<Preset<int>> maxAvatarsArg;

  final Arg<bool> showOverflowArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> overflowLabelArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<StratumAvatarGroupStyle>> customStyleArg;

  final Arg<Preset<StratumAvatarGroupMetrics>> metricsArg;

  final Arg<bool> pressableArg;

  RequiredPreset<List<StratumAvatarGroupMember>> get members =>
      membersArg.value;

  Preset<int> get total => totalArg.value;

  Preset<int> get maxAvatars => maxAvatarsArg.value;

  bool get showOverflow => showOverflowArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get overflowLabel => overflowLabelArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  Preset<StratumAvatarGroupStyle> get customStyle => customStyleArg.value;

  Preset<StratumAvatarGroupMetrics> get metrics => metricsArg.value;

  bool get pressable => pressableArg.value;

  @override
  List<Arg?> get list => [
    membersArg,
    totalArg,
    maxAvatarsArg,
    showOverflowArg,
    labelArg,
    overflowLabelArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    customStyleArg,
    metricsArg,
    pressableArg,
  ];
}
