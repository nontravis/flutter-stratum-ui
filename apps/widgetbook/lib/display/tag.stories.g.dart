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

- Reads the [label] in full; the [lead] is decorative and hidden from the
  screen reader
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
    required Arg<Preset<StratumIconContent>> lead,
    Arg<StratumIconStyle>? leadStyle,
    Arg<int?>? maxLines,
    required Arg<Preset<String>> removeLabel,
    Arg<StratumTagVariant>? variant,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    required Arg<Preset<StratumChipStyle>> customStyle,
    required Arg<Preset<StratumTagMetrics>> metrics,
    required Arg<Preset<StratumBadgeCloseButtonMetrics>> closeButtonMetrics,
    Arg<bool>? removable,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.leadArg = $initArg('lead', lead, null)!,
       this.leadStyleArg = $initArg(
         'leadStyle',
         leadStyle,
         EnumArg<StratumIconStyle>(
           StratumIconStyle.ghost,
           values: StratumIconStyle.values,
         ),
       )!,
       this.maxLinesArg = $initArg('maxLines', maxLines, NullableIntArg(null))!,
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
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
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.closeButtonMetricsArg = $initArg(
         'closeButtonMetrics',
         closeButtonMetrics,
         null,
       )!,
       this.removableArg = $initArg('removable', removable, BoolArg(false))!;

  TagKnobsArgs.fixed({
    required RequiredPreset<String> label,
    required Preset<StratumIconContent> lead,
    StratumIconStyle leadStyle = StratumIconStyle.ghost,
    int? maxLines = null,
    required Preset<String> removeLabel,
    StratumTagVariant variant = StratumTagVariant.shaded,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    required Preset<StratumChipStyle> customStyle,
    required Preset<StratumTagMetrics> metrics,
    required Preset<StratumBadgeCloseButtonMetrics> closeButtonMetrics,
    bool removable = false,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.leadArg = $initArg('lead', Arg.fixed(lead), null)!,
       this.leadStyleArg = $initArg('leadStyle', Arg.fixed(leadStyle), null)!,
       this.maxLinesArg = $initArg(
         'maxLines',
         maxLines == null ? null : Arg.fixed(maxLines),
         null,
       ),
       this.removeLabelArg = $initArg(
         'removeLabel',
         Arg.fixed(removeLabel),
         null,
       )!,
       this.variantArg = $initArg('variant', Arg.fixed(variant), null)!,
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
       this.closeButtonMetricsArg = $initArg(
         'closeButtonMetrics',
         Arg.fixed(closeButtonMetrics),
         null,
       )!,
       this.removableArg = $initArg('removable', Arg.fixed(removable), null)!;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<Preset<StratumIconContent>> leadArg;

  final Arg<StratumIconStyle> leadStyleArg;

  final Arg<int?>? maxLinesArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<StratumTagVariant> variantArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<StratumChipStyle>> customStyleArg;

  final Arg<Preset<StratumTagMetrics>> metricsArg;

  final Arg<Preset<StratumBadgeCloseButtonMetrics>> closeButtonMetricsArg;

  final Arg<bool> removableArg;

  RequiredPreset<String> get label => labelArg.value;

  Preset<StratumIconContent> get lead => leadArg.value;

  StratumIconStyle get leadStyle => leadStyleArg.value;

  int? get maxLines => maxLinesArg?.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  StratumTagVariant get variant => variantArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  Preset<StratumChipStyle> get customStyle => customStyleArg.value;

  Preset<StratumTagMetrics> get metrics => metricsArg.value;

  Preset<StratumBadgeCloseButtonMetrics> get closeButtonMetrics =>
      closeButtonMetricsArg.value;

  bool get removable => removableArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    leadArg,
    leadStyleArg,
    maxLinesArg,
    removeLabelArg,
    variantArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    customStyleArg,
    metricsArg,
    closeButtonMetricsArg,
    removableArg,
  ];
}
