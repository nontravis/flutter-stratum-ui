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

Outside the route `showMediaViewer` opens, it is part of the page around
it: it names no route and leaves Tab, the wheel, and a vertical drag to
that page.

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
    required Arg<Preset<List<MediaViewerPreviewer>>> previewers,
    required Arg<Preset<MediaPlaybackFactory>> playbackFactory,
    Arg<bool>? startFirstClip,
    required Arg<Preset<MediaPlayerLabels>> playerLabels,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> zoomInLabel,
    required Arg<Preset<String>> zoomOutLabel,
    required Arg<Preset<String>> nextLabel,
    required Arg<Preset<String>> previousLabel,
    required Arg<Preset<String>> moreLabel,
    required Arg<Preset<String>> videoBadgeLabel,
    required Arg<Preset<String Function(int, int, MediaViewerItem)>>
    positionLabelBuilder,
    required Arg<Preset<String>> savedLabel,
    required Arg<Preset<String>> copiedLabel,
    required Arg<Preset<String>> noAppLabel,
    required Arg<Preset<String Function(String)>> actionFailedLabelBuilder,
    required Arg<Preset<String Function(String)>> actionUnsupportedLabelBuilder,
    required Arg<Preset<String>> emptyFileLabel,
    required Arg<Preset<String>> tooLongLabel,
    required Arg<Preset<String>> cannotPreviewLabel,
    required Arg<Preset<String>> openWithLabel,
    required Arg<Preset<String>> retryLabel,
    required Arg<Preset<String>> fileFailedLabel,
    required Arg<Preset<String>> loadFailedLabel,
    required Arg<Preset<String Function(int, int)>> pdfPageLabelBuilder,
  }) : this.itemsArg = $initArg('items', items, null)!,
       this.initialIndexArg = $initArg(
         'initialIndex',
         initialIndex,
         IntArg(0),
       )!,
       this.actionsArg = $initArg('actions', actions, null)!,
       this.previewersArg = $initArg('previewers', previewers, null)!,
       this.playbackFactoryArg = $initArg(
         'playbackFactory',
         playbackFactory,
         null,
       )!,
       this.startFirstClipArg = $initArg(
         'startFirstClip',
         startFirstClip,
         BoolArg(false),
       )!,
       this.playerLabelsArg = $initArg('playerLabels', playerLabels, null)!,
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
       )!,
       this.savedLabelArg = $initArg('savedLabel', savedLabel, null)!,
       this.copiedLabelArg = $initArg('copiedLabel', copiedLabel, null)!,
       this.noAppLabelArg = $initArg('noAppLabel', noAppLabel, null)!,
       this.actionFailedLabelBuilderArg = $initArg(
         'actionFailedLabelBuilder',
         actionFailedLabelBuilder,
         null,
       )!,
       this.actionUnsupportedLabelBuilderArg = $initArg(
         'actionUnsupportedLabelBuilder',
         actionUnsupportedLabelBuilder,
         null,
       )!,
       this.emptyFileLabelArg = $initArg(
         'emptyFileLabel',
         emptyFileLabel,
         null,
       )!,
       this.tooLongLabelArg = $initArg('tooLongLabel', tooLongLabel, null)!,
       this.cannotPreviewLabelArg = $initArg(
         'cannotPreviewLabel',
         cannotPreviewLabel,
         null,
       )!,
       this.openWithLabelArg = $initArg('openWithLabel', openWithLabel, null)!,
       this.retryLabelArg = $initArg('retryLabel', retryLabel, null)!,
       this.fileFailedLabelArg = $initArg(
         'fileFailedLabel',
         fileFailedLabel,
         null,
       )!,
       this.loadFailedLabelArg = $initArg(
         'loadFailedLabel',
         loadFailedLabel,
         null,
       )!,
       this.pdfPageLabelBuilderArg = $initArg(
         'pdfPageLabelBuilder',
         pdfPageLabelBuilder,
         null,
       )!;

  MediaViewerKnobsArgs.fixed({
    required RequiredPreset<List<MediaSample>> items,
    int initialIndex = 0,
    required Preset<List<MediaViewerAction>> actions,
    required Preset<List<MediaViewerPreviewer>> previewers,
    required Preset<MediaPlaybackFactory> playbackFactory,
    bool startFirstClip = false,
    required Preset<MediaPlayerLabels> playerLabels,
    required Preset<String> semanticLabel,
    required Preset<String> zoomInLabel,
    required Preset<String> zoomOutLabel,
    required Preset<String> nextLabel,
    required Preset<String> previousLabel,
    required Preset<String> moreLabel,
    required Preset<String> videoBadgeLabel,
    required Preset<String Function(int, int, MediaViewerItem)>
    positionLabelBuilder,
    required Preset<String> savedLabel,
    required Preset<String> copiedLabel,
    required Preset<String> noAppLabel,
    required Preset<String Function(String)> actionFailedLabelBuilder,
    required Preset<String Function(String)> actionUnsupportedLabelBuilder,
    required Preset<String> emptyFileLabel,
    required Preset<String> tooLongLabel,
    required Preset<String> cannotPreviewLabel,
    required Preset<String> openWithLabel,
    required Preset<String> retryLabel,
    required Preset<String> fileFailedLabel,
    required Preset<String> loadFailedLabel,
    required Preset<String Function(int, int)> pdfPageLabelBuilder,
  }) : this.itemsArg = $initArg('items', Arg.fixed(items), null)!,
       this.initialIndexArg = $initArg(
         'initialIndex',
         Arg.fixed(initialIndex),
         null,
       )!,
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
       this.previewersArg = $initArg(
         'previewers',
         Arg.fixed(previewers),
         null,
       )!,
       this.playbackFactoryArg = $initArg(
         'playbackFactory',
         Arg.fixed(playbackFactory),
         null,
       )!,
       this.startFirstClipArg = $initArg(
         'startFirstClip',
         Arg.fixed(startFirstClip),
         null,
       )!,
       this.playerLabelsArg = $initArg(
         'playerLabels',
         Arg.fixed(playerLabels),
         null,
       )!,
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
       )!,
       this.savedLabelArg = $initArg(
         'savedLabel',
         Arg.fixed(savedLabel),
         null,
       )!,
       this.copiedLabelArg = $initArg(
         'copiedLabel',
         Arg.fixed(copiedLabel),
         null,
       )!,
       this.noAppLabelArg = $initArg(
         'noAppLabel',
         Arg.fixed(noAppLabel),
         null,
       )!,
       this.actionFailedLabelBuilderArg = $initArg(
         'actionFailedLabelBuilder',
         Arg.fixed(actionFailedLabelBuilder),
         null,
       )!,
       this.actionUnsupportedLabelBuilderArg = $initArg(
         'actionUnsupportedLabelBuilder',
         Arg.fixed(actionUnsupportedLabelBuilder),
         null,
       )!,
       this.emptyFileLabelArg = $initArg(
         'emptyFileLabel',
         Arg.fixed(emptyFileLabel),
         null,
       )!,
       this.tooLongLabelArg = $initArg(
         'tooLongLabel',
         Arg.fixed(tooLongLabel),
         null,
       )!,
       this.cannotPreviewLabelArg = $initArg(
         'cannotPreviewLabel',
         Arg.fixed(cannotPreviewLabel),
         null,
       )!,
       this.openWithLabelArg = $initArg(
         'openWithLabel',
         Arg.fixed(openWithLabel),
         null,
       )!,
       this.retryLabelArg = $initArg(
         'retryLabel',
         Arg.fixed(retryLabel),
         null,
       )!,
       this.fileFailedLabelArg = $initArg(
         'fileFailedLabel',
         Arg.fixed(fileFailedLabel),
         null,
       )!,
       this.loadFailedLabelArg = $initArg(
         'loadFailedLabel',
         Arg.fixed(loadFailedLabel),
         null,
       )!,
       this.pdfPageLabelBuilderArg = $initArg(
         'pdfPageLabelBuilder',
         Arg.fixed(pdfPageLabelBuilder),
         null,
       )!;

  final Arg<RequiredPreset<List<MediaSample>>> itemsArg;

  final Arg<int> initialIndexArg;

  final Arg<Preset<List<MediaViewerAction>>> actionsArg;

  final Arg<Preset<List<MediaViewerPreviewer>>> previewersArg;

  final Arg<Preset<MediaPlaybackFactory>> playbackFactoryArg;

  final Arg<bool> startFirstClipArg;

  final Arg<Preset<MediaPlayerLabels>> playerLabelsArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> zoomInLabelArg;

  final Arg<Preset<String>> zoomOutLabelArg;

  final Arg<Preset<String>> nextLabelArg;

  final Arg<Preset<String>> previousLabelArg;

  final Arg<Preset<String>> moreLabelArg;

  final Arg<Preset<String>> videoBadgeLabelArg;

  final Arg<Preset<String Function(int, int, MediaViewerItem)>>
  positionLabelBuilderArg;

  final Arg<Preset<String>> savedLabelArg;

  final Arg<Preset<String>> copiedLabelArg;

  final Arg<Preset<String>> noAppLabelArg;

  final Arg<Preset<String Function(String)>> actionFailedLabelBuilderArg;

  final Arg<Preset<String Function(String)>> actionUnsupportedLabelBuilderArg;

  final Arg<Preset<String>> emptyFileLabelArg;

  final Arg<Preset<String>> tooLongLabelArg;

  final Arg<Preset<String>> cannotPreviewLabelArg;

  final Arg<Preset<String>> openWithLabelArg;

  final Arg<Preset<String>> retryLabelArg;

  final Arg<Preset<String>> fileFailedLabelArg;

  final Arg<Preset<String>> loadFailedLabelArg;

  final Arg<Preset<String Function(int, int)>> pdfPageLabelBuilderArg;

  RequiredPreset<List<MediaSample>> get items => itemsArg.value;

  int get initialIndex => initialIndexArg.value;

  Preset<List<MediaViewerAction>> get actions => actionsArg.value;

  Preset<List<MediaViewerPreviewer>> get previewers => previewersArg.value;

  Preset<MediaPlaybackFactory> get playbackFactory => playbackFactoryArg.value;

  bool get startFirstClip => startFirstClipArg.value;

  Preset<MediaPlayerLabels> get playerLabels => playerLabelsArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get zoomInLabel => zoomInLabelArg.value;

  Preset<String> get zoomOutLabel => zoomOutLabelArg.value;

  Preset<String> get nextLabel => nextLabelArg.value;

  Preset<String> get previousLabel => previousLabelArg.value;

  Preset<String> get moreLabel => moreLabelArg.value;

  Preset<String> get videoBadgeLabel => videoBadgeLabelArg.value;

  Preset<String Function(int, int, MediaViewerItem)> get positionLabelBuilder =>
      positionLabelBuilderArg.value;

  Preset<String> get savedLabel => savedLabelArg.value;

  Preset<String> get copiedLabel => copiedLabelArg.value;

  Preset<String> get noAppLabel => noAppLabelArg.value;

  Preset<String Function(String)> get actionFailedLabelBuilder =>
      actionFailedLabelBuilderArg.value;

  Preset<String Function(String)> get actionUnsupportedLabelBuilder =>
      actionUnsupportedLabelBuilderArg.value;

  Preset<String> get emptyFileLabel => emptyFileLabelArg.value;

  Preset<String> get tooLongLabel => tooLongLabelArg.value;

  Preset<String> get cannotPreviewLabel => cannotPreviewLabelArg.value;

  Preset<String> get openWithLabel => openWithLabelArg.value;

  Preset<String> get retryLabel => retryLabelArg.value;

  Preset<String> get fileFailedLabel => fileFailedLabelArg.value;

  Preset<String> get loadFailedLabel => loadFailedLabelArg.value;

  Preset<String Function(int, int)> get pdfPageLabelBuilder =>
      pdfPageLabelBuilderArg.value;

  @override
  List<Arg?> get list => [
    itemsArg,
    initialIndexArg,
    actionsArg,
    previewersArg,
    playbackFactoryArg,
    startFirstClipArg,
    playerLabelsArg,
    semanticLabelArg,
    zoomInLabelArg,
    zoomOutLabelArg,
    nextLabelArg,
    previousLabelArg,
    moreLabelArg,
    videoBadgeLabelArg,
    positionLabelBuilderArg,
    savedLabelArg,
    copiedLabelArg,
    noAppLabelArg,
    actionFailedLabelBuilderArg,
    actionUnsupportedLabelBuilderArg,
    emptyFileLabelArg,
    tooLongLabelArg,
    cannotPreviewLabelArg,
    openWithLabelArg,
    retryLabelArg,
    fileFailedLabelArg,
    loadFailedLabelArg,
    pdfPageLabelBuilderArg,
  ];
}
