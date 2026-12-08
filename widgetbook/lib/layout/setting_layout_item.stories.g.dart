// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'setting_layout_item.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<SettingLayoutItem, StoryArgs<SettingLayoutItem>>;
typedef _Scenario = SettingLayoutItemScenario;
typedef _Defaults = SettingLayoutItemDefaults;
typedef _Story = SettingLayoutItemStory;
typedef _Args = SettingLayoutItemKnobsArgs;
final SettingLayoutItemComponent =
    Component<SettingLayoutItem, StoryArgs<SettingLayoutItem>>(
      name: componentMeta.name ?? 'SettingLayoutItem',
      path: componentMeta.path ?? 'layout',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A settings row: a [title] with an optional [description] under it, and a
[body] slot for the one control it labels, on a row with side margins and
a bottom divider.

[layout] places the control against the label. The default
[SettingLayoutItemLayout.responsive] puts it beside the label while the
row's own width, not the window's, leaves room for both, and under the
label when it does not; the move happens in one frame. An unbounded width
takes the stacked arrangement.

The control stands at most 400 px wide unless [fillsWidth] is true, and
always fills the row under [SettingLayoutItemLayout.vertical]. The title
wraps at large text sizes and never ends in an ellipsis.

A screen reader reads the row as one node: the title, the control's role
and value, then the [description]. With [isRequired] a brand asterisk
follows the title and the node's label adds [requiredLabel], else the
built-in required label.

The description's default color measures under 4.5:1 in some themes; set
`customStyle.description` with a stronger color where that ratio is
needed.

[customStyle] merges over the theme look, so every field it sets wins.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef SettingLayoutItemScenario =
    Scenario<SettingLayoutItem, SettingLayoutItemKnobsArgs>;
typedef SettingLayoutItemDefaults =
    Defaults<SettingLayoutItem, SettingLayoutItemKnobsArgs>;

class SettingLayoutItemStory
    extends Story<SettingLayoutItem, SettingLayoutItemKnobsArgs> {
  SettingLayoutItemStory({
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

class SettingLayoutItemKnobsArgs extends StoryArgs<SettingLayoutItem> {
  SettingLayoutItemKnobsArgs({
    required Arg<RequiredPreset<String>> title,
    required Arg<Preset<String>> description,
    Arg<SlotPreset>? body,
    Arg<SettingLayoutItemLayout>? layout,
    Arg<bool>? fillsWidth,
    Arg<bool>? isRequired,
    required Arg<Preset<String>> requiredLabel,
    required Arg<Preset<SettingLayoutItemStyle>> customStyle,
  }) : this.titleArg = $initArg('title', title, null)!,
       this.descriptionArg = $initArg('description', description, null)!,
       this.bodyArg = $initArg(
         'body',
         body,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.layoutArg = $initArg(
         'layout',
         layout,
         EnumArg<SettingLayoutItemLayout>(
           SettingLayoutItemLayout.responsive,
           values: SettingLayoutItemLayout.values,
         ),
       )!,
       this.fillsWidthArg = $initArg('fillsWidth', fillsWidth, BoolArg(false))!,
       this.isRequiredArg = $initArg('isRequired', isRequired, BoolArg(false))!,
       this.requiredLabelArg = $initArg('requiredLabel', requiredLabel, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  SettingLayoutItemKnobsArgs.fixed({
    required RequiredPreset<String> title,
    required Preset<String> description,
    SlotPreset body = SlotPreset.slot,
    SettingLayoutItemLayout layout = SettingLayoutItemLayout.responsive,
    bool fillsWidth = false,
    bool isRequired = false,
    required Preset<String> requiredLabel,
    required Preset<SettingLayoutItemStyle> customStyle,
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.bodyArg = $initArg('body', Arg.fixed(body), null)!,
       this.layoutArg = $initArg('layout', Arg.fixed(layout), null)!,
       this.fillsWidthArg = $initArg(
         'fillsWidth',
         Arg.fixed(fillsWidth),
         null,
       )!,
       this.isRequiredArg = $initArg(
         'isRequired',
         Arg.fixed(isRequired),
         null,
       )!,
       this.requiredLabelArg = $initArg(
         'requiredLabel',
         Arg.fixed(requiredLabel),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> titleArg;

  final Arg<Preset<String>> descriptionArg;

  final Arg<SlotPreset> bodyArg;

  final Arg<SettingLayoutItemLayout> layoutArg;

  final Arg<bool> fillsWidthArg;

  final Arg<bool> isRequiredArg;

  final Arg<Preset<String>> requiredLabelArg;

  final Arg<Preset<SettingLayoutItemStyle>> customStyleArg;

  RequiredPreset<String> get title => titleArg.value;

  Preset<String> get description => descriptionArg.value;

  SlotPreset get body => bodyArg.value;

  SettingLayoutItemLayout get layout => layoutArg.value;

  bool get fillsWidth => fillsWidthArg.value;

  bool get isRequired => isRequiredArg.value;

  Preset<String> get requiredLabel => requiredLabelArg.value;

  Preset<SettingLayoutItemStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    bodyArg,
    layoutArg,
    fillsWidthArg,
    isRequiredArg,
    requiredLabelArg,
    customStyleArg,
  ];
}
