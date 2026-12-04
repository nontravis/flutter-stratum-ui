// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'badge.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumBadge, StoryArgs<StratumBadge>>;
typedef _Scenario = StratumBadgeScenario;
typedef _Defaults = StratumBadgeDefaults;
typedef _Story = StratumBadgeStory;
typedef _Args = BadgeKnobsArgs;
final StratumBadgeComponent = Component<StratumBadge, StoryArgs<StratumBadge>>(
  name: componentMeta.name ?? 'StratumBadge',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Labels a record's status or category, such as "In review" or "Archived",
in a compact lozenge.

Also called: Lozenge. Not a value the user picked and not an action.

Hugs its content at the theme's default size. [variant] picks one of the
four Figma looks, and [badgeColor] the hue, black, or white. A [label] that
does not fit ends in an ellipsis on one line at the unscaled text size and
wraps onto more lines once the platform enlarges text; a [maxLines] limit
and its ellipsis hold at every text scale.
With [onRemove] the badge shows a close button, its one Tab stop, and the
app removes the item.

A filled badge whose `primary-on-color` text has a contrast under 4.5:1
against its fill draws the theme's text shadow under the label, the icon,
and the close glyph. That is a look, not a pass: on most hues, the filled
text and icon fall under 4.5:1, as do the gray label of the outline,
subtle, and ghost looks and the close glyph at its resting and pressed
opacity. Set [customStyle]'s `labelColor` to a color that passes, and its
`iconColor` to one that passes at the close glyph's resting opacity.

## Use when

- Labeling the status of a record in a card, list item, or table row
- Marking a category or taxonomy beside content

## Don't use when

- The value is a number; use the counter instead
- The label is a value the user picked or typed, such as a multi-select
  choice; use the tag instead

## Accessibility

- Reads the [label] in full; the [icon] is decorative and hidden from the
  screen reader
- The close button reads "Remove {label}", or [removeLabel] when set;
  activating it announces "Removed {label}" and then calls [onRemove]
- The label carries the meaning, never the color alone; keep one color per
  meaning across the product''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumBadgeScenario = Scenario<StratumBadge, BadgeKnobsArgs>;
typedef StratumBadgeDefaults = Defaults<StratumBadge, BadgeKnobsArgs>;

class StratumBadgeStory extends Story<StratumBadge, BadgeKnobsArgs> {
  StratumBadgeStory({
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

class BadgeKnobsArgs extends StoryArgs<StratumBadge> {
  BadgeKnobsArgs({
    required Arg<RequiredPreset<String>> label,
    Arg<StratumBadgeVariant>? variant,
    Arg<StratumBadgeColor>? color,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<bool>? disabled,
    Arg<SlotPreset>? icon,
    Arg<int?>? maxLines,
    required Arg<Preset<void Function()>> onRemove,
    required Arg<Preset<String>> removeLabel,
    required Arg<Preset<StratumBadgeMetrics>> metrics,
    required Arg<Preset<StratumBadgeCloseButtonMetrics>> closeButtonMetrics,
    required Arg<Preset<StratumChipStyle>> customStyle,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.variantArg = $initArg(
         'variant',
         variant,
         EnumArg<StratumBadgeVariant>(
           StratumBadgeVariant.filled,
           values: StratumBadgeVariant.values,
         ),
       )!,
       this.colorArg = $initArg(
         'color',
         color,
         EnumArg<StratumBadgeColor>(
           StratumBadgeColor.brand,
           values: StratumBadgeColor.values,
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

  BadgeKnobsArgs.fixed({
    required RequiredPreset<String> label,
    StratumBadgeVariant variant = StratumBadgeVariant.filled,
    StratumBadgeColor color = StratumBadgeColor.brand,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    bool disabled = false,
    SlotPreset icon = SlotPreset.none,
    int? maxLines = null,
    required Preset<void Function()> onRemove,
    required Preset<String> removeLabel,
    required Preset<StratumBadgeMetrics> metrics,
    required Preset<StratumBadgeCloseButtonMetrics> closeButtonMetrics,
    required Preset<StratumChipStyle> customStyle,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.variantArg = $initArg('variant', Arg.fixed(variant), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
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

  final Arg<StratumBadgeVariant> variantArg;

  final Arg<StratumBadgeColor> colorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<bool> disabledArg;

  final Arg<SlotPreset> iconArg;

  final Arg<int?>? maxLinesArg;

  final Arg<Preset<void Function()>> onRemoveArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<Preset<StratumBadgeMetrics>> metricsArg;

  final Arg<Preset<StratumBadgeCloseButtonMetrics>> closeButtonMetricsArg;

  final Arg<Preset<StratumChipStyle>> customStyleArg;

  RequiredPreset<String> get label => labelArg.value;

  StratumBadgeVariant get variant => variantArg.value;

  StratumBadgeColor get color => colorArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  bool get disabled => disabledArg.value;

  SlotPreset get icon => iconArg.value;

  int? get maxLines => maxLinesArg?.value;

  Preset<void Function()> get onRemove => onRemoveArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  Preset<StratumBadgeMetrics> get metrics => metricsArg.value;

  Preset<StratumBadgeCloseButtonMetrics> get closeButtonMetrics =>
      closeButtonMetricsArg.value;

  Preset<StratumChipStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    variantArg,
    colorArg,
    sizeArg,
    customHeightArg,
    customWidthArg,
    disabledArg,
    iconArg,
    maxLinesArg,
    onRemoveArg,
    removeLabelArg,
    metricsArg,
    closeButtonMetricsArg,
    customStyleArg,
  ];
}
