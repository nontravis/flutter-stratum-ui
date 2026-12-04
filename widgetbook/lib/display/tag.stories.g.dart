// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'tag.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTag, StoryArgs<StratumTag>>;
typedef _Scenario = StratumTagScenario;
typedef _Defaults = StratumTagDefaults;
typedef _Story = StratumTagStory;
typedef _Args = TagKnobsArgs;
final StratumTagComponent = Component<StratumTag, StoryArgs<StratumTag>>(
  name: componentMeta.name ?? 'StratumTag',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment:
      r'''Shows one value the user picked, often a person, ready to be removed.

Also called: Chip, Token. Sits inside a multi-select field or a filter
bar.

Hugs its content at the theme's default size. [variant] picks one of the
three Figma looks. A [label] that does not fit ends in an ellipsis on one
line at the unscaled text size and wraps onto more lines once the platform
enlarges text; a [maxLines] limit and its ellipsis hold at every text
scale. With [onRemove] the tag shows a close button, its one Tab stop, and
the app removes the item. The close glyph rests at 0.6 opacity, under the
3:1 contrast of a non-text mark; set [customStyle]'s `iconColor` to a
color that passes at that resting opacity.

## Use when

- Showing people or items selected in a multi-select field
- Representing an applied filter the user can remove

## Don't use when

- The label is a status or category on a record; use the badge instead
- The label is a number; use the counter instead

## Accessibility

- Reads the [label] in full; the [icon] and the [avatar] are decorative and
  hidden from the screen reader
- The close button reads "Remove {label}", or [removeLabel] when set;
  activating it announces "Removed {label}" and then calls [onRemove]
- Moving focus on after a removal is the app's or the field's job''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumTagScenario = Scenario<StratumTag, TagKnobsArgs>;
typedef StratumTagDefaults = Defaults<StratumTag, TagKnobsArgs>;

class StratumTagStory extends Story<StratumTag, TagKnobsArgs> {
  StratumTagStory({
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

class TagKnobsArgs extends StoryArgs<StratumTag> {
  TagKnobsArgs({
    required Arg<RequiredPreset<String>> label,
    Arg<StratumTagVariant>? variant,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<bool>? disabled,
    Arg<SlotPreset>? icon,
    Arg<SlotPreset>? avatar,
    Arg<int?>? maxLines,
    required Arg<Preset<void Function()>> onRemove,
    required Arg<Preset<String>> removeLabel,
    required Arg<Preset<StratumTagMetrics>> metrics,
    required Arg<Preset<StratumBadgeCloseButtonMetrics>> closeButtonMetrics,
    required Arg<Preset<StratumChipStyle>> customStyle,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.variantArg = $initArg(
         'variant',
         variant,
         EnumArg<StratumTagVariant>(
           StratumTagVariant.shaded,
           values: StratumTagVariant.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.avatarArg = $initArg(
         'avatar',
         avatar,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.maxLinesArg = $initArg('maxLines', maxLines, NullableIntArg(null))!,
       this.onRemoveArg = $initArg('onRemove', onRemove, null)!,
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.closeButtonMetricsArg = $initArg(
         'closeButtonMetrics',
         closeButtonMetrics,
         null,
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  TagKnobsArgs.fixed({
    required RequiredPreset<String> label,
    StratumTagVariant variant = StratumTagVariant.shaded,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    bool disabled = false,
    SlotPreset icon = SlotPreset.none,
    SlotPreset avatar = SlotPreset.none,
    int? maxLines = null,
    required Preset<void Function()> onRemove,
    required Preset<String> removeLabel,
    required Preset<StratumTagMetrics> metrics,
    required Preset<StratumBadgeCloseButtonMetrics> closeButtonMetrics,
    required Preset<StratumChipStyle> customStyle,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.variantArg = $initArg('variant', Arg.fixed(variant), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.avatarArg = $initArg('avatar', Arg.fixed(avatar), null)!,
       this.maxLinesArg = $initArg(
         'maxLines',
         maxLines == null ? null : Arg.fixed(maxLines),
         null,
       ),
       this.onRemoveArg = $initArg('onRemove', Arg.fixed(onRemove), null)!,
       this.removeLabelArg = $initArg(
         'removeLabel',
         Arg.fixed(removeLabel),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.closeButtonMetricsArg = $initArg(
         'closeButtonMetrics',
         Arg.fixed(closeButtonMetrics),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<StratumTagVariant> variantArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<bool> disabledArg;

  final Arg<SlotPreset> iconArg;

  final Arg<SlotPreset> avatarArg;

  final Arg<int?>? maxLinesArg;

  final Arg<Preset<void Function()>> onRemoveArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<Preset<StratumTagMetrics>> metricsArg;

  final Arg<Preset<StratumBadgeCloseButtonMetrics>> closeButtonMetricsArg;

  final Arg<Preset<StratumChipStyle>> customStyleArg;

  RequiredPreset<String> get label => labelArg.value;

  StratumTagVariant get variant => variantArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  bool get disabled => disabledArg.value;

  SlotPreset get icon => iconArg.value;

  SlotPreset get avatar => avatarArg.value;

  int? get maxLines => maxLinesArg?.value;

  Preset<void Function()> get onRemove => onRemoveArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  Preset<StratumTagMetrics> get metrics => metricsArg.value;

  Preset<StratumBadgeCloseButtonMetrics> get closeButtonMetrics =>
      closeButtonMetricsArg.value;

  Preset<StratumChipStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    variantArg,
    sizeArg,
    customHeightArg,
    customWidthArg,
    disabledArg,
    iconArg,
    avatarArg,
    maxLinesArg,
    onRemoveArg,
    removeLabelArg,
    metricsArg,
    closeButtonMetricsArg,
    customStyleArg,
  ];
}
