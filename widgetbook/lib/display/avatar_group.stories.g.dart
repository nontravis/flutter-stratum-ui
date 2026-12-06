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
unbounded width fails a debug assertion and falls back to five members in
a release build. Each avatar and the button sit in a ring of the
theme's white border color, and each later one paints over the one before.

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
    Arg<WidgetSize?>? size,
    Arg<bool>? showOverflow,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> overflowLabel,
    required Arg<Preset<void Function()>> onPressed,
    Arg<bool>? disabled,
    required Arg<Preset<StratumAvatarGroupMetrics>> metrics,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<StratumAvatarGroupStyle>> customStyle,
  }) : this.membersArg = $initArg('members', members, null)!,
       this.totalArg = $initArg('total', total, null)!,
       this.maxAvatarsArg = $initArg('maxAvatars', maxAvatars, null)!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.showOverflowArg = $initArg(
         'showOverflow',
         showOverflow,
         BoolArg(true),
       )!,
       this.labelArg = $initArg('label', label, null)!,
       this.overflowLabelArg = $initArg('overflowLabel', overflowLabel, null)!,
       this.onPressedArg = $initArg('onPressed', onPressed, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  AvatarGroupKnobsArgs.fixed({
    required RequiredPreset<List<StratumAvatarGroupMember>> members,
    required Preset<int> total,
    required Preset<int> maxAvatars,
    WidgetSize? size = null,
    bool showOverflow = true,
    required Preset<String> label,
    required Preset<String> overflowLabel,
    required Preset<void Function()> onPressed,
    bool disabled = false,
    required Preset<StratumAvatarGroupMetrics> metrics,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    required Preset<StratumAvatarGroupStyle> customStyle,
  }) : this.membersArg = $initArg('members', Arg.fixed(members), null)!,
       this.totalArg = $initArg('total', Arg.fixed(total), null)!,
       this.maxAvatarsArg = $initArg(
         'maxAvatars',
         Arg.fixed(maxAvatars),
         null,
       )!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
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
       this.onPressedArg = $initArg('onPressed', Arg.fixed(onPressed), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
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
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumAvatarGroupMember>>> membersArg;

  final Arg<Preset<int>> totalArg;

  final Arg<Preset<int>> maxAvatarsArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<bool> showOverflowArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> overflowLabelArg;

  final Arg<Preset<void Function()>> onPressedArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<StratumAvatarGroupMetrics>> metricsArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<StratumAvatarGroupStyle>> customStyleArg;

  RequiredPreset<List<StratumAvatarGroupMember>> get members =>
      membersArg.value;

  Preset<int> get total => totalArg.value;

  Preset<int> get maxAvatars => maxAvatarsArg.value;

  WidgetSize? get size => sizeArg?.value;

  bool get showOverflow => showOverflowArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get overflowLabel => overflowLabelArg.value;

  Preset<void Function()> get onPressed => onPressedArg.value;

  bool get disabled => disabledArg.value;

  Preset<StratumAvatarGroupMetrics> get metrics => metricsArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<StratumAvatarGroupStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    membersArg,
    totalArg,
    maxAvatarsArg,
    sizeArg,
    showOverflowArg,
    labelArg,
    overflowLabelArg,
    onPressedArg,
    disabledArg,
    metricsArg,
    customWidthArg,
    customHeightArg,
    customStyleArg,
  ];
}
