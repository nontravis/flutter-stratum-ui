import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/list_skeleton/list_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/loading_more/loading_more.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/buffering_bar.stories.dart'
    as buffering_stories;
import 'package:stratum_ui_widgetbook/feedback/indeterminate_progress_bar.stories.dart'
    as indeterminate_stories;
import 'package:stratum_ui_widgetbook/feedback/list_skeleton.stories.dart'
    as list_skeleton_stories;
import 'package:stratum_ui_widgetbook/feedback/loading_range_knob.dart';
import 'package:stratum_ui_widgetbook/feedback/oval_skeleton.stories.dart'
    as oval_skeleton_stories;
import 'package:stratum_ui_widgetbook/feedback/spinner.stories.dart'
    as spinner_stories;
import 'package:stratum_ui_widgetbook/feedback/spinner_indeterminate.stories.dart'
    as spinner_indeterminate_stories;
import 'package:stratum_ui_widgetbook/feedback/square_skeleton.stories.dart'
    as square_skeleton_stories;
import 'package:stratum_ui_widgetbook/feedback/text_skeleton.stories.dart'
    as text_skeleton_stories;
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';
import '../support/open_story.dart';
import '../support/sections/feedback_pages.dart';

/// The pages the Loading folder holds.
const _loadingPages = [
  'Spinner indeterminate',
  'Spinner',
  'Progress bar',
  'Indeterminate progress bar',
  'Segmented bar',
  'Buffering bar',
  'Text skeleton',
  'Square skeleton',
  'Oval skeleton',
  'List skeleton',
  'Skeleton',
  'Loading more',
];

Component _page(String name) =>
    feedbackPages.singleWhere((component) => component.name == name);

Arg _knob(String page, String name) =>
    _page(page).stories
        .singleWhere((story) => story.name == StoryNames.playground)
        .args
        .safeList
        .singleWhere((arg) => arg.name == name);

/// Pumps a Variants story, built through [setup], on the default theme.
Future<void> _pumpVariants(
  WidgetTester tester,
  Widget Function(BuildContext context) setup,
) async {
  final set = await loadDefaultThemeSet();
  await tester.pumpWidget(
    StratumThemeApplication(
      themes: set,
      themeMode: ThemeMode.light,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Builder(builder: setup),
        ),
      ),
    ),
  );
}

Widget _spinnerVariants(BuildContext context) => spinner_stories.$Variants
    .setup(context, const SizedBox.shrink(), spinner_stories.$Variants.args);

Widget _spinnerIndeterminateVariants(BuildContext context) =>
    spinner_indeterminate_stories.$Variants.setup(
      context,
      const SizedBox.shrink(),
      spinner_indeterminate_stories.$Variants.args,
    );

const _figmaSizes = [
  WidgetSize.extraTiny,
  WidgetSize.tiny,
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
  WidgetSize.extraHuge,
];

/// The sizes of the spinners [finder] matches, counted per size.
Map<WidgetSize, int> _sizeCounts(WidgetTester tester, Finder finder) => {
  for (final size in _figmaSizes)
    size: tester
        .widgetList<StratumSpinner>(finder)
        .where((spinner) => spinner.size == size)
        .length,
};

/// The Accessibility scenario opener of each Loading page: it opens one
/// scenario and asserts that the page's widget draws inside the scene.
final _accessibilityOpeners =
    <String, Future<void> Function(WidgetTester, Component, String)>{
      'Spinner indeterminate':
          openAccessibilityScenario<StratumSpinnerIndeterminate>,
      'Spinner': openAccessibilityScenario<StratumSpinner>,
      'Progress bar': openAccessibilityScenario<StratumProgressBar>,
      'Indeterminate progress bar':
          openAccessibilityScenario<StratumIndeterminateProgressBar>,
      'Segmented bar': openAccessibilityScenario<StratumSegmentedBar>,
      'Buffering bar': openAccessibilityScenario<StratumBufferingBar>,
      'Text skeleton': openAccessibilityScenario<StratumTextSkeleton>,
      'Square skeleton': openAccessibilityScenario<StratumSquareSkeleton>,
      'Oval skeleton': openAccessibilityScenario<StratumOvalSkeleton>,
      'List skeleton': openAccessibilityScenario<StratumListSkeleton>,
      'Skeleton': openAccessibilityScenario<StratumSkeleton>,
      'Loading more': openAccessibilityScenario<StratumLoadingMore>,
    };

const _barCues = [
  'Error · A warning glyph and the failure message under the bar',
  'Success · A check glyph and the success message under the bar',
];

/// The High contrast label of each state each Loading page passes.
const _stateLabels = {
  'Progress bar': _barCues,
  'Segmented bar': _barCues,
  'Buffering bar': _barCues,
  'Indeterminate progress bar': _barCues,
  'Spinner': [
    'Error · A warning glyph in place of the arc',
    'Success · A check glyph in place of the arc',
  ],
  'Skeleton': ['Loaded · The real text of the card in place of grey blocks'],
};

/// The button label of the Reduced motion trigger of each page that has one.
const _motionTriggers = {
  'Progress bar': 'Change the progress',
  'Segmented bar': 'Complete more stages',
  'Buffering bar': 'Change the buffered amount',
};

void main() {
  for (final MapEntry(key: page, value: open)
      in _accessibilityOpeners.entries) {
    test('the $page Accessibility story holds the nine scenarios', () {
      final story = _page(page).stories
          .singleWhere((story) => story.name == StoryNames.accessibility);

      expect([
        for (final scenario in story.scenarios) scenario.name,
      ], StoryNames.accessibilityScenarios);
    });

    testWidgets('each $page Accessibility scenario draws its widget', (
      tester,
    ) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await open(tester, _page(page), name);
        expect(tester.takeException(), isNull, reason: name);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  test('the Loading pages sit in one Loading folder inside Feedback', () {
    expect(CatalogFolder.loading, startsWith(CatalogSection.feedback.label));
    expect(
      {for (final name in _loadingPages) _page(name).path},
      {CatalogFolder.loading},
    );
  });

  test('a Feedback page sits directly under Feedback or in a known Feedback '
      'folder', () {
    final others = feedbackPages.where(
      (component) =>
          component.path.startsWith(CatalogSection.feedback.label) &&
          !_loadingPages.contains(component.name),
    );
    final folders = {
      for (final page in others)
        if (page.path != CatalogSection.feedback.label) page.path,
    };

    expect(others, isNotEmpty);
    expect(folders, {CatalogFolder.toast});
    expect(
      others.where((page) => page.path == CatalogSection.feedback.label),
      isNotEmpty,
    );
  });

  for (final MapEntry(key: page, value: labels) in _stateLabels.entries) {
    testWidgets('the $page High contrast scenario shows each state with its '
        'cue', (tester) async {
      await _accessibilityOpeners[page]!(
        tester,
        _page(page),
        StoryNames.highContrast,
      );

      for (final label in labels) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: page, value: label) in _motionTriggers.entries) {
    testWidgets('the $page Reduced motion scenario offers its trigger', (
      tester,
    ) async {
      await _accessibilityOpeners[page]!(
        tester,
        _page(page),
        StoryNames.reducedMotion,
      );

      expect(find.text(label), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  group('range knobs are sliders', () {
    for (final (page, name) in [
      ('Spinner', 'value'),
      ('Progress bar', 'value'),
      ('Buffering bar', 'value'),
    ]) {
      test('$page $name', () {
        final knob = _knob(page, name);

        expect(knob, isA<NullableDoubleArg>());
        expect(
          (knob as NullableDoubleArg).style,
          isA<SliderDoubleArgStyle>()
              .having((style) => style.min, 'min', 0)
              .having((style) => style.max, 'max', 1),
        );
      });
    }

    for (final page in ['Square skeleton', 'Oval skeleton', 'List skeleton']) {
      test('$page dimension', () {
        final knob = _knob(page, 'dimension') as NullableDoubleArg;

        expect(knob.style, isA<SliderDoubleArgStyle>());
        expect(knob.value, isNotNull);
      });
    }

    test('Segmented bar segmentCount and completedCount', () {
      expect(
        (_knob('Segmented bar', 'segmentCount') as IntArg).style,
        isA<SliderIntArgStyle>(),
      );
      expect(
        (_knob('Segmented bar', 'completedCount') as NullableIntArg).style,
        isA<SliderIntArgStyle>(),
      );
    });
  });

  testWidgets('Spinner indeterminate customSize starts unset and its lowest '
      'selectable value opens with no error', (tester) async {
    final knob = _knob('Spinner indeterminate', 'customSize');
    expect(knob, isA<PresetArg<double>>());
    final presets = (knob as PresetArg<double>).values;
    expect(presets.first.name, Preset.noneName);
    final lowest = presets[1];

    await openStory<StratumSpinnerIndeterminate>(
      tester,
      '${_page('Spinner indeterminate').fullPath}/${StoryNames.playground}',
      knobs: {'customSize': lowest.name},
      catalog: [
        spinner_indeterminate_stories.StratumSpinnerIndeterminateComponent,
      ],
    );

    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<StratumSpinnerIndeterminate>(
            find.byType(StratumSpinnerIndeterminate),
          )
          .customSize,
      isNotNull,
    );
  });

  group('shimmer speed knob', () {
    for (final page in [
      'Skeleton',
      'Text skeleton',
      'Square skeleton',
      'Oval skeleton',
      'List skeleton',
    ]) {
      test('$page has a slider that starts at the default theme sweep', () {
        final knob = _knob(page, 'shimmerDuration') as IntArg;

        expect(knob.style, isA<SliderIntArgStyle>());
        expect(knob.value, defaultShimmerMilliseconds);
      });

      test('$page has a band slider that starts at the default theme band', () {
        final knob = _knob(page, 'shimmerBand') as DoubleArg;

        expect(knob.style, isA<SliderDoubleArgStyle>());
        expect(knob.value, defaultShimmerBand);
      });
    }

    testWidgets('the sweep length of the Skeleton story is the knob value', (
      tester,
    ) async {
      final set = await loadDefaultThemeSet();
      late (Duration, double) shown;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: set,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) => skeletonStorySetup(
              context,
              Builder(
                builder: (inner) {
                  final skeleton = StratumTheme.of(inner).component.skeleton;
                  shown = (skeleton.shimmerDuration, skeleton.shimmerBand);
                  return const SizedBox.shrink();
                },
              ),
              square_skeleton_stories.SquareSkeletonKnobsArgs.fixed(),
              milliseconds: 900,
              band: 0.8,
            ),
          ),
        ),
      );

      expect(shown.$1, const Duration(milliseconds: 900));
      expect(shown.$2, 0.8);
    });

    testWidgets('a shape story passes the knob values to its shape', (
      tester,
    ) async {
      final set = await loadDefaultThemeSet();
      Future<void> pumpShape(WidgetBuilder shape) => tester.pumpWidget(
        StratumThemeApplication(
          themes: set,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(builder: shape),
          ),
        ),
      );
      const duration = Duration(milliseconds: 900);

      await pumpShape(
        (context) => text_skeleton_stories.$Playground.builder(
          context,
          text_skeleton_stories.TextSkeletonKnobsArgs.fixed(
            metrics: textSkeletonMetricsPresets.first,
            shimmerDuration: 900,
            shimmerBand: 0.4,
          ),
        ),
      );
      final text = tester.widget<StratumTextSkeleton>(
        find.byType(StratumTextSkeleton),
      );
      expect(text.shimmerDuration, duration);
      expect(text.shimmerBand, 0.4);
      await tester.pumpWidget(const SizedBox.shrink());

      await pumpShape(
        (context) => square_skeleton_stories.$Playground.builder(
          context,
          square_skeleton_stories.SquareSkeletonKnobsArgs.fixed(
            shimmerDuration: 900,
            shimmerBand: 0.4,
          ),
        ),
      );
      final square = tester.widget<StratumSquareSkeleton>(
        find.byType(StratumSquareSkeleton),
      );
      expect(square.shimmerDuration, duration);
      expect(square.shimmerBand, 0.4);
      await tester.pumpWidget(const SizedBox.shrink());

      await pumpShape(
        (context) => oval_skeleton_stories.$Playground.builder(
          context,
          oval_skeleton_stories.OvalSkeletonKnobsArgs.fixed(
            shimmerDuration: 900,
            shimmerBand: 0.4,
          ),
        ),
      );
      final oval = tester.widget<StratumOvalSkeleton>(
        find.byType(StratumOvalSkeleton),
      );
      expect(oval.shimmerDuration, duration);
      expect(oval.shimmerBand, 0.4);
      await tester.pumpWidget(const SizedBox.shrink());

      await pumpShape(
        (context) => list_skeleton_stories.$Playground.builder(
          context,
          list_skeleton_stories.ListSkeletonKnobsArgs.fixed(
            shimmerDuration: 900,
            shimmerBand: 0.4,
          ),
        ),
      );
      final list = tester.widget<StratumListSkeleton>(
        find.byType(StratumListSkeleton),
      );
      expect(list.shimmerDuration, duration);
      expect(list.shimmerBand, 0.4);
    });
  });

  group('bar cycle knob', () {
    for (final (page, initial) in [
      ('Indeterminate progress bar', defaultIndeterminateCycleMilliseconds),
      ('Buffering bar', defaultBufferingCycleMilliseconds),
    ]) {
      test('$page has a slider that starts at the default theme cycle', () {
        final knob = _knob(page, 'cycle') as IntArg;

        expect(knob.style, isA<SliderIntArgStyle>());
        expect(knob.value, initial);
      });
    }

    testWidgets('the cycle of the story is the knob value', (tester) async {
      final set = await loadDefaultThemeSet();
      Future<void> pumpBar(WidgetBuilder bar) => tester.pumpWidget(
        StratumThemeApplication(
          themes: set,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(builder: bar),
          ),
        ),
      );

      await pumpBar(
        (context) => buffering_stories.$Playground.builder(
          context,
          buffering_stories.BufferingBarKnobsArgs.fixed(
            customHeight: barCustomHeights.first,
            customWidth: barCustomWidths.first,
            metrics: barMetricsPresets.first,
            cycle: 900,
          ),
        ),
      );
      expect(
        tester
            .widget<StratumBufferingBar>(find.byType(StratumBufferingBar))
            .cycle,
        const Duration(milliseconds: 900),
      );
      await tester.pumpWidget(const SizedBox.shrink());

      await pumpBar(
        (context) => indeterminate_stories.$Playground.builder(
          context,
          indeterminate_stories.IndeterminateProgressBarKnobsArgs.fixed(
            customHeight: barCustomHeights.first,
            customWidth: barCustomWidths.first,
            metrics: barMetricsPresets.first,
            cycle: 1200,
          ),
        ),
      );
      expect(
        tester
            .widget<StratumIndeterminateProgressBar>(
              find.byType(StratumIndeterminateProgressBar),
            )
            .cycle,
        const Duration(milliseconds: 1200),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  test('Spinner Playground opens with the size knob empty', () {
    final knob = _knob('Spinner', 'size') as NullableEnumArg<WidgetSize>;

    expect(knob.value, isNull);
  });

  group('Spinner Variants', () {
    testWidgets('draws every look plain and colored at the seven sizes, '
        'then the label row', (tester) async {
      await _pumpVariants(tester, _spinnerVariants);
      final spinners = tester.widgetList<StratumSpinner>(
        find.byType(StratumSpinner),
      );
      final looks = {
        for (final spinner in spinners.where(
          (spinner) => spinner.label == null,
        ))
          (spinner.type, spinner.feedbackState, spinner.colored),
      };

      expect(looks, hasLength(10));
      expect(spinners, hasLength(10 * _figmaSizes.length + _figmaSizes.length));
      expect(_sizeCounts(tester, find.byType(StratumSpinner)), {
        for (final size in _figmaSizes) size: 11,
      });
      expect(
        tester
            .widgetList<StratumSpinner>(find.byType(StratumSpinner))
            .where((spinner) => spinner.label != null),
        hasLength(_figmaSizes.length),
      );
    });

    testWidgets('wraps each row instead of scrolling it sideways', (
      tester,
    ) async {
      await _pumpVariants(tester, _spinnerVariants);

      expect(find.byType(Wrap), findsNWidgets(11));
      expect(
        tester
            .widgetList<Scrollable>(find.byType(Scrollable))
            .where((scrollable) => scrollable.axis == Axis.horizontal),
        isEmpty,
      );
    });
  });

  testWidgets('Spinner indeterminate Variants draw the seven sizes plain and '
      'colored', (tester) async {
    await _pumpVariants(tester, _spinnerIndeterminateVariants);
    final finder = find.byType(StratumSpinnerIndeterminate);

    expect(
      {
        for (final size in _figmaSizes)
          size: tester
              .widgetList<StratumSpinnerIndeterminate>(finder)
              .where((spinner) => spinner.size == size)
              .length,
      },
      {for (final size in _figmaSizes) size: 2},
    );
    expect(finder, findsNWidgets(2 * _figmaSizes.length));
  });

  test('Buffering bar has an animated switch that starts on', () {
    final knob = _knob('Buffering bar', 'animated');

    expect(knob, isA<BoolArg>());
    expect((knob as BoolArg).value, isTrue);
  });

  testWidgets('animated off stops the loop through reduced motion', (
    tester,
  ) async {
    late bool reduced;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Builder(
          builder: (context) => loopingStorySetup(
            context,
            Builder(
              builder: (inner) {
                reduced = inner.reducesMotion;
                return const SizedBox.shrink();
              },
            ),
            square_skeleton_stories.SquareSkeletonKnobsArgs.fixed(),
            animated: false,
          ),
        ),
      ),
    );

    expect(reduced, isTrue);
  });
}
