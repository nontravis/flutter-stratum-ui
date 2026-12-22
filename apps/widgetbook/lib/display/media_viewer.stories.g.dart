// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'media_viewer.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<MediaViewer, StoryArgs<MediaViewer>>;
typedef _Scenario = MediaViewerScenario;
typedef _Defaults = MediaViewerDefaults;
typedef _Story = MediaViewerStory;
typedef _Args = MediaViewerKnobsArgs;
final MediaViewerComponent = Component<MediaViewer, StoryArgs<MediaViewer>>(
  name: componentMeta.name ?? 'MediaViewer',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''The viewer's full-screen stage: a black ground, the item in view, and the
controls inside the notch and system-bar insets.

Reads every dark-theme token from [ThemeMode.dark], whatever the app's
mode. Out of range, [initialIndex] falls to the nearest valid index.''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef MediaViewerScenario = Scenario<MediaViewer, MediaViewerKnobsArgs>;
typedef MediaViewerDefaults = Defaults<MediaViewer, MediaViewerKnobsArgs>;

class MediaViewerStory extends Story<MediaViewer, MediaViewerKnobsArgs> {
  MediaViewerStory({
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

class MediaViewerKnobsArgs extends StoryArgs<MediaViewer> {
  MediaViewerKnobsArgs({
    required Arg<RequiredPreset<List<MediaSample>>> items,
    Arg<int>? initialIndex,
    required Arg<Preset<List<MediaViewerAction>>> actions,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> zoomInLabel,
    required Arg<Preset<String>> zoomOutLabel,
    required Arg<Preset<String>> nextLabel,
    required Arg<Preset<String>> previousLabel,
    required Arg<Preset<String>> moreLabel,
    required Arg<Preset<String>> videoBadgeLabel,
    required Arg<Preset<String Function(int, int, MediaViewerItem)>>
    positionLabelBuilder,
  }) : this.itemsArg = $initArg('items', items, null)!,
       this.initialIndexArg = $initArg(
         'initialIndex',
         initialIndex,
         IntArg(0),
       )!,
       this.actionsArg = $initArg('actions', actions, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.zoomInLabelArg = $initArg('zoomInLabel', zoomInLabel, null)!,
       this.zoomOutLabelArg = $initArg('zoomOutLabel', zoomOutLabel, null)!,
       this.nextLabelArg = $initArg('nextLabel', nextLabel, null)!,
       this.previousLabelArg = $initArg('previousLabel', previousLabel, null)!,
       this.moreLabelArg = $initArg('moreLabel', moreLabel, null)!,
       this.videoBadgeLabelArg = $initArg(
         'videoBadgeLabel',
         videoBadgeLabel,
         null,
       )!,
       this.positionLabelBuilderArg = $initArg(
         'positionLabelBuilder',
         positionLabelBuilder,
         null,
       )!;

  MediaViewerKnobsArgs.fixed({
    required RequiredPreset<List<MediaSample>> items,
    int initialIndex = 0,
    required Preset<List<MediaViewerAction>> actions,
    required Preset<String> semanticLabel,
    required Preset<String> zoomInLabel,
    required Preset<String> zoomOutLabel,
    required Preset<String> nextLabel,
    required Preset<String> previousLabel,
    required Preset<String> moreLabel,
    required Preset<String> videoBadgeLabel,
    required Preset<String Function(int, int, MediaViewerItem)>
    positionLabelBuilder,
  }) : this.itemsArg = $initArg('items', Arg.fixed(items), null)!,
       this.initialIndexArg = $initArg(
         'initialIndex',
         Arg.fixed(initialIndex),
         null,
       )!,
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.zoomInLabelArg = $initArg(
         'zoomInLabel',
         Arg.fixed(zoomInLabel),
         null,
       )!,
       this.zoomOutLabelArg = $initArg(
         'zoomOutLabel',
         Arg.fixed(zoomOutLabel),
         null,
       )!,
       this.nextLabelArg = $initArg('nextLabel', Arg.fixed(nextLabel), null)!,
       this.previousLabelArg = $initArg(
         'previousLabel',
         Arg.fixed(previousLabel),
         null,
       )!,
       this.moreLabelArg = $initArg('moreLabel', Arg.fixed(moreLabel), null)!,
       this.videoBadgeLabelArg = $initArg(
         'videoBadgeLabel',
         Arg.fixed(videoBadgeLabel),
         null,
       )!,
       this.positionLabelBuilderArg = $initArg(
         'positionLabelBuilder',
         Arg.fixed(positionLabelBuilder),
         null,
       )!;

  final Arg<RequiredPreset<List<MediaSample>>> itemsArg;

  final Arg<int> initialIndexArg;

  final Arg<Preset<List<MediaViewerAction>>> actionsArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> zoomInLabelArg;

  final Arg<Preset<String>> zoomOutLabelArg;

  final Arg<Preset<String>> nextLabelArg;

  final Arg<Preset<String>> previousLabelArg;

  final Arg<Preset<String>> moreLabelArg;

  final Arg<Preset<String>> videoBadgeLabelArg;

  final Arg<Preset<String Function(int, int, MediaViewerItem)>>
  positionLabelBuilderArg;

  RequiredPreset<List<MediaSample>> get items => itemsArg.value;

  int get initialIndex => initialIndexArg.value;

  Preset<List<MediaViewerAction>> get actions => actionsArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get zoomInLabel => zoomInLabelArg.value;

  Preset<String> get zoomOutLabel => zoomOutLabelArg.value;

  Preset<String> get nextLabel => nextLabelArg.value;

  Preset<String> get previousLabel => previousLabelArg.value;

  Preset<String> get moreLabel => moreLabelArg.value;

  Preset<String> get videoBadgeLabel => videoBadgeLabelArg.value;

  Preset<String Function(int, int, MediaViewerItem)> get positionLabelBuilder =>
      positionLabelBuilderArg.value;

  @override
  List<Arg?> get list => [
    itemsArg,
    initialIndexArg,
    actionsArg,
    semanticLabelArg,
    zoomInLabelArg,
    zoomOutLabelArg,
    nextLabelArg,
    previousLabelArg,
    moreLabelArg,
    videoBadgeLabelArg,
    positionLabelBuilderArg,
  ];
}
