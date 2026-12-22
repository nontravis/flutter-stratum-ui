// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'breadcrumb.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumBreadcrumb, StoryArgs<StratumBreadcrumb>>;
typedef _Scenario = StratumBreadcrumbScenario;
typedef _Defaults = StratumBreadcrumbDefaults;
typedef _Story = StratumBreadcrumbStory;
typedef _Args = BreadcrumbKnobsArgs;
final StratumBreadcrumbComponent =
    Component<StratumBreadcrumb, StoryArgs<StratumBreadcrumb>>(
      name: componentMeta.name ?? 'StratumBreadcrumb',
      path: componentMeta.path ?? 'navigation',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows the path from a root page to the current one, one section per
level.

Also called: Trail. The parent draws every section from [items]; the last
one is the current page, or, with [endsAtParent], a link like the rest.

A [customWidth] sets the width of the breadcrumb in px, where it fills the
width its parent gives. A [customHeight] sets the height of each section
link in px; its text,
icon, padding, and gap take the largest size step that fits it. [metrics]
replaces the lengths of the step for this breadcrumb, below a custom height.

In a parent narrower than the row, the middle labels shrink first, each to
at least an ellipsis, then the first and last labels shrink to a minimum;
past that the row scrolls sideways, so every section stays reachable.

## Use when

- Showing where a page sits in a deep hierarchy

## Don't use when

- The levels are steps of a task; use a stepper instead

## Accessibility

- Reads as a navigation region named [semanticsLabel], else the built-in
  breadcrumb label
- Reads each earlier section with an `onPressed` as a link by its full
  label, and one without as plain text with no hover, press, or focus
- Reads the last section as plain text that ends with [currentPageLabel],
  else the built-in current page marker
- With [endsAtParent], reads the last section as a link too, with no marker''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBreadcrumbScenario =
    Scenario<StratumBreadcrumb, BreadcrumbKnobsArgs>;
typedef StratumBreadcrumbDefaults =
    Defaults<StratumBreadcrumb, BreadcrumbKnobsArgs>;

class StratumBreadcrumbStory
    extends Story<StratumBreadcrumb, BreadcrumbKnobsArgs> {
  StratumBreadcrumbStory({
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

class BreadcrumbKnobsArgs extends StoryArgs<StratumBreadcrumb> {
  BreadcrumbKnobsArgs({
    required Arg<RequiredPreset<List<StratumBreadcrumbItem>>> items,
    required Arg<RequiredPreset<StratumBreadcrumbSeparator>> separator,
    Arg<String?>? semanticsLabel,
    Arg<String?>? currentPageLabel,
    Arg<bool>? endsAtParent,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<StratumBreadcrumbMetrics>> metrics,
    Arg<bool>? showLabel,
    Arg<bool>? showIcon,
    Arg<bool>? showDisabled,
  }) : this.itemsArg = $initArg('items', items, null)!,
       this.separatorArg = $initArg('separator', separator, null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         NullableStringArg(null),
       )!,
       this.currentPageLabelArg = $initArg(
         'currentPageLabel',
         currentPageLabel,
         NullableStringArg(null),
       )!,
       this.endsAtParentArg = $initArg(
         'endsAtParent',
         endsAtParent,
         BoolArg(false),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.showLabelArg = $initArg('showLabel', showLabel, BoolArg(true))!,
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(false))!,
       this.showDisabledArg = $initArg(
         'showDisabled',
         showDisabled,
         BoolArg(false),
       )!;

  BreadcrumbKnobsArgs.fixed({
    required RequiredPreset<List<StratumBreadcrumbItem>> items,
    required RequiredPreset<StratumBreadcrumbSeparator> separator,
    String? semanticsLabel = null,
    String? currentPageLabel = null,
    bool endsAtParent = false,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    required Preset<StratumBreadcrumbMetrics> metrics,
    bool showLabel = true,
    bool showIcon = false,
    bool showDisabled = false,
  }) : this.itemsArg = $initArg('items', Arg.fixed(items), null)!,
       this.separatorArg = $initArg('separator', Arg.fixed(separator), null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel == null ? null : Arg.fixed(semanticsLabel),
         null,
       ),
       this.currentPageLabelArg = $initArg(
         'currentPageLabel',
         currentPageLabel == null ? null : Arg.fixed(currentPageLabel),
         null,
       ),
       this.endsAtParentArg = $initArg(
         'endsAtParent',
         Arg.fixed(endsAtParent),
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.showLabelArg = $initArg('showLabel', Arg.fixed(showLabel), null)!,
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.showDisabledArg = $initArg(
         'showDisabled',
         Arg.fixed(showDisabled),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumBreadcrumbItem>>> itemsArg;

  final Arg<RequiredPreset<StratumBreadcrumbSeparator>> separatorArg;

  final Arg<String?>? semanticsLabelArg;

  final Arg<String?>? currentPageLabelArg;

  final Arg<bool> endsAtParentArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<StratumBreadcrumbMetrics>> metricsArg;

  final Arg<bool> showLabelArg;

  final Arg<bool> showIconArg;

  final Arg<bool> showDisabledArg;

  RequiredPreset<List<StratumBreadcrumbItem>> get items => itemsArg.value;

  RequiredPreset<StratumBreadcrumbSeparator> get separator =>
      separatorArg.value;

  String? get semanticsLabel => semanticsLabelArg?.value;

  String? get currentPageLabel => currentPageLabelArg?.value;

  bool get endsAtParent => endsAtParentArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<StratumBreadcrumbMetrics> get metrics => metricsArg.value;

  bool get showLabel => showLabelArg.value;

  bool get showIcon => showIconArg.value;

  bool get showDisabled => showDisabledArg.value;

  @override
  List<Arg?> get list => [
    itemsArg,
    separatorArg,
    semanticsLabelArg,
    currentPageLabelArg,
    endsAtParentArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    metricsArg,
    showLabelArg,
    showIconArg,
    showDisabledArg,
  ];
}
