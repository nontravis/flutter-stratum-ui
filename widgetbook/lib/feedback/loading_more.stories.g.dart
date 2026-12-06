// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'loading_more.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumLoadingMore, StoryArgs<StratumLoadingMore>>;
typedef _Scenario = StratumLoadingMoreScenario;
typedef _Defaults = StratumLoadingMoreDefaults;
typedef _Story = StratumLoadingMoreStory;
typedef _Args = LoadingMoreKnobsArgs;
final StratumLoadingMoreComponent =
    Component<StratumLoadingMore, StoryArgs<StratumLoadingMore>>(
      name: componentMeta.name ?? 'StratumLoadingMore',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows that the next items of a list or feed are loading, in one row at
the list's end.

Also called: Load More Indicator, List Footer Loader.

Draws one row as wide as its parent, a spinner side plus twice the
theme's `space.sm` tall, with an indeterminate [StratumSpinner] centered
in it. The Figma sizes small, medium, and large (`small` by default; a
smaller size takes small, a larger one large) draw a 16, 24, or 40 px
spinner from the [StratumSpinnerMetrics] side, in a 40, 48, or 64 px row
under the default theme; [spinnerMetrics] replaces the spinner's lengths,
and the row grows to hold its side. Starts no fetch and takes no callback
or scroll listener: the app decides when to show the row and when to
fetch. Adds no semantics node of its own; the spinner reads as a loading
spinner with the [label] or else the built-in loading more label and
announces once each time the row mounts; a lazy list that unmounts the row
off screen and builds it again announces again. A [customWidth] sets the
row's width, the spinner staying centered in it; a parent that gives the
row a tight width, such as a list, overrides it, so wrap the row in an
`Align` there. A [customHeight] sets the row's minimum height; the spinner
keeps the side of the largest row step that fits it. The row never draws
narrower or shorter than its spinner plus its padding.

## Use when

- A list or feed fetches its next page after a scroll or a load-more tap,
  while loaded items stay visible

## Don't use when

- A page or a single spot loads from scratch, or a user action must lock
  the whole screen; use [StratumSpinner] or the planned FullLoadingModal
  instead
- Users move through the list page by page; use the planned
  SimplePagination instead
- The load reports a percent; use the progress bar instead

## Accessibility

- Announces the [label] or else the built-in loading more label once
  through the spinner; announce the number of new items from the app when
  they arrive
- Honors reduced motion by stopping the spinner's arc on a still frame''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumLoadingMoreScenario =
    Scenario<StratumLoadingMore, LoadingMoreKnobsArgs>;
typedef StratumLoadingMoreDefaults =
    Defaults<StratumLoadingMore, LoadingMoreKnobsArgs>;

class StratumLoadingMoreStory
    extends Story<StratumLoadingMore, LoadingMoreKnobsArgs> {
  StratumLoadingMoreStory({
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

class LoadingMoreKnobsArgs extends StoryArgs<StratumLoadingMore> {
  LoadingMoreKnobsArgs({
    Arg<bool>? colored,
    Arg<String?>? label,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
  }) : this.coloredArg = $initArg('colored', colored, BoolArg(false))!,
       this.labelArg = $initArg('label', label, NullableStringArg(null))!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         spinnerMetrics,
         null,
       )!;

  LoadingMoreKnobsArgs.fixed({
    bool colored = false,
    String? label = null,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    ThemeMode? themeMode = null,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
  }) : this.coloredArg = $initArg('colored', Arg.fixed(colored), null)!,
       this.labelArg = $initArg(
         'label',
         label == null ? null : Arg.fixed(label),
         null,
       ),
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
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         Arg.fixed(spinnerMetrics),
         null,
       )!;

  final Arg<bool> coloredArg;

  final Arg<String?>? labelArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  bool get colored => coloredArg.value;

  String? get label => labelArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  @override
  List<Arg?> get list => [
    coloredArg,
    labelArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    themeModeArg,
    spinnerMetricsArg,
  ];
}
