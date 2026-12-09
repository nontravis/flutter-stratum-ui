import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/sample_load.dart';
import 'package:stratum_ui_widgetbook/display/video.stories.dart';
import 'package:stratum_ui_widgetbook/display/video_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = StratumVideoComponent;
final _catalog = [_page];

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The blurred picture drawn from the ThumbHash.
Finder get _preview => find.byWidgetPredicate(
  (widget) => widget is Image && widget.image is ThumbHashImage,
);

/// The poster itself: a [RawImage] that is not the ThumbHash preview.
Finder get _picture => find.byElementPredicate((element) {
  if (element.widget is! RawImage) return false;
  var isPreview = false;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    isPreview = widget is Image && widget.image is ThumbHashImage;
    return !isPreview;
  });
  return !isPreview;
});

void main() {
  // A poster that never finishes stays pending in the cache, and every later
  // story would wait for it.
  tearDown(() {
    sampleLoads.reset();
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  test('the Video page sits in the Display section', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Playground has a knob for the params the page wires', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'semanticLabel',
        'poster',
        'thumbHash',
        'ratio',
        'portrait',
        'showIcon',
        'label',
        'kindLabel',
        'loadingLook',
        'removeLabel',
        'child',
        'loading',
        'themeMode',
        'customStyle',
        'metrics',
        'spinnerMetrics',
        'load',
        'removable',
      ],
    );
  });

  testWidgets('the Playground passes its metrics and spinnerMetrics knobs to '
      'the video', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'metrics': 'Large icon', 'spinnerMetrics': 'Small spinner'},
      catalog: _catalog,
    );

    final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
    expect(
      video.metrics,
      StratumMediaMetrics.of(WidgetSize.medium)
          .copyWith(iconSize: 48, gap: 12, closeInset: 16),
    );
    expect(
      video.spinnerMetrics,
      StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(side: 24, stroke: 2),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the removable and remove label knobs add the close button of '
      'the Playground', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'removable': 'true', 'removeLabel': 'Sample name'},
      catalog: _catalog,
    );

    final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
    expect(video.onRemove, isNotNull);
    expect(video.removeLabel, 'Remove cover');
    expect(find.byType(StratumIconButton), findsOneWidget);
    await tester.tap(find.byType(StratumIconButton));
    await tester.pump();
    expect(find.text('onRemove called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the load knob offers instant, slow, never, and fails', () {
    final knob = _story(StoryNames.playground).args.safeList
        .singleWhere((arg) => arg.name == 'load');

    expect(
      [for (final load in (knob as EnumArg<SampleLoad>).values) load.name],
      ['instant', 'slow', 'never', 'fails'],
    );
  });

  testWidgets('an instant poster shows no loading look, whatever the hash '
      'and look knobs say', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'thumbHash': 'Sample hash', 'loadingLook': 'skeleton'},
      catalog: _catalog,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(_picture, findsOneWidget);
    expect(find.byType(SkeletonShape), findsNothing);
    expect(_preview, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a slow poster shows the hash preview, then the poster after '
      '3 s', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'load': 'slow', 'thumbHash': 'Sample hash'},
      catalog: _catalog,
    );

    expect(_preview, findsOneWidget);
    expect(_picture, findsNothing);

    // The wait passes in fake time; the asset then loads through real I/O.
    await tester.pump(SampleLoad.slowDelay);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_picture, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a slow poster keeps its 3 s wait when the box resizes '
      'mid-wait', (tester) async {
    final start = tester.binding.clock.now();
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'load': 'slow', 'thumbHash': 'Sample hash'},
      catalog: _catalog,
    );
    Future<void> pumpUntil(Duration since) =>
        tester.pump(start.add(since).difference(tester.binding.clock.now()));

    await pumpUntil(const Duration(milliseconds: 2500));
    WidgetbookState.of(tester.element(find.byType(StratumVideo)))
        .updateQueryField(
          groupName: 'ratio',
          fieldName: 'value',
          fieldValue: 'r16x9',
        );
    await tester.pump();
    expect(
      tester.widget<StratumVideo>(find.byType(StratumVideo)).ratio,
      StratumMediaRatio.r16x9,
    );
    expect(_picture, findsNothing);

    // The first load began within the 2 s the story takes to settle, so its
    // wait ends by 5 s; a restart at 2.5 s would end it at 5.5 s.
    await pumpUntil(const Duration(milliseconds: 5250));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_picture, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a poster that never finishes shows the spinner without a '
      'hash, the hash preview with one, and the skeleton in its look', (
    tester,
  ) async {
    Future<void> open(Map<String, String> knobs) async {
      await openStory<StratumVideo>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {'load': 'never', ...knobs},
        catalog: _catalog,
      );
      await tester.pump(const Duration(seconds: 5));
    }

    await open({});
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(_preview, findsNothing);
    await tester.pumpWidget(const SizedBox());

    await open({'thumbHash': 'Sample hash'});
    expect(_preview, findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await open({'thumbHash': 'Sample hash', 'loadingLook': 'skeleton'});
    expect(find.byType(SkeletonShape), findsOneWidget);
    expect(_picture, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a poster that fails shows the failed look', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'load': 'fails'},
      catalog: _catalog,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Video unavailable'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the loading look, hash, and loading knobs reach the box of the '
      'Playground', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {
        'poster': 'None',
        'thumbHash': 'Sample hash',
        'loadingLook': 'skeleton',
        'loading': 'true',
      },
      catalog: _catalog,
    );

    final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
    expect(video.thumbHash, isNotEmpty);
    expect(video.loadingLook, StratumMediaLoadingLook.skeleton);
    expect(video.loading, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the poster knob offers three sample pictures, None, then Broken', () {
    final knob = _story(StoryNames.playground).args.safeList
        .singleWhere((arg) => arg.name == 'poster');

    expect(
      [
        for (final preset in (knob as PresetArg<ImageProvider>).values)
          preset.name,
      ],
      ['Checkerboard', 'Sunset', 'Ocean', 'None', 'Broken'],
    );
  });

  testWidgets('each sample picture of the poster knob reaches the box of the '
      'Playground', (tester) async {
    final paths = <String>{};
    for (final name in ['Checkerboard', 'Sunset', 'Ocean']) {
      await openStory<StratumVideo>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {'poster': name},
        catalog: _catalog,
      );
      final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
      paths.add((video.poster! as AssetImage).assetName);
      await tester.pumpWidget(const SizedBox());
    }
    expect(paths, hasLength(3));
  });

  testWidgets('the label and show icon knobs reach the box of the '
      'Playground', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'poster': 'None', 'label': 'Sample label', 'showIcon': 'false'},
      catalog: _catalog,
    );

    final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
    expect(video.label, 'Add a cover');
    expect(video.showIcon, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Broken poster shows the label knob on the box of the '
      'Playground', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'poster': 'Broken', 'label': 'Sample label'},
      catalog: _catalog,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Add a cover'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the kind label and child knobs reach the box of the '
      'Playground', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'kindLabel': 'Sample kind', 'child': 'Stub player'},
      catalog: _catalog,
    );

    final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
    expect(video.kindLabel, 'Clip');
    expect(video.child, isA<StubPlayer>());
    expect(find.byType(StratumIconButton), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground opens on the square ratio of the component', (
    tester,
  ) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
    expect(video.ratio, StratumMediaRatio.square);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the ratio knob sets the box of the Playground', (tester) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'ratio': 'r4x3'},
      catalog: _catalog,
    );

    final video = tester.widget<StratumVideo>(find.byType(StratumVideo));
    expect(video.ratio, StratumMediaRatio.r4x3);
    final size = tester.getSize(find.byType(StratumVideo));
    expect(size.width / size.height, closeTo(4 / 3, 0.02));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every ratio, landscape and portrait', (
    tester,
  ) async {
    await openStory<StratumVideo>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final videos = tester.widgetList<StratumVideo>(find.byType(StratumVideo));
    expect(
      {for (final video in videos) (video.ratio, video.portrait)},
      {
        for (final ratio in StratumMediaRatio.values)
          for (final portrait in [false, true]) (ratio, portrait),
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the clip', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumVideo>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Example scenario draws a clip in its card', (tester) async {
    for (final scenario in _story(StoryNames.example).scenarios) {
      await openScenario<StratumVideo>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
