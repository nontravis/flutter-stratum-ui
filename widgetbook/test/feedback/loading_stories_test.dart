import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/feedback/buffering_bar.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/loading_range_knob.dart';
import 'package:stratum_ui_widgetbook/feedback/spinner.stories.dart'
    as spinner_stories;
import 'package:stratum_ui_widgetbook/feedback/spinner_indeterminate.stories.dart'
    as spinner_indeterminate_stories;
import 'package:stratum_ui_widgetbook/feedback/square_skeleton.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';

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
    components.singleWhere((component) => component.name == name);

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

void main() {
  test('the Loading pages sit in one Loading folder inside Feedback', () {
    expect(CatalogFolder.loading, startsWith(CatalogSection.feedback.label));
    expect(
      {for (final name in _loadingPages) _page(name).path},
      {CatalogFolder.loading},
    );
  });

  test('the other Feedback pages stay directly under Feedback', () {
    final others = components.where(
      (component) =>
          component.path.startsWith(CatalogSection.feedback.label) &&
          !_loadingPages.contains(component.name),
    );

    expect(others, isNotEmpty);
    expect(
      {for (final page in others) page.path},
      {CatalogSection.feedback.label},
    );
  });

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

    testWidgets('the sweep length of the story is the knob value', (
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
              SquareSkeletonKnobsArgs.fixed(),
              milliseconds: 900,
              band: 0.8,
            ),
          ),
        ),
      );

      expect(shown.$1, const Duration(milliseconds: 900));
      expect(shown.$2, 0.8);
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
      late StratumTheme shown;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: set,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) => barStorySetup(
              context,
              Builder(
                builder: (inner) {
                  shown = StratumTheme.of(inner);
                  return const SizedBox.shrink();
                },
              ),
              BufferingBarKnobsArgs.fixed(),
              durationKey: 'buffering-bar.cycle',
              milliseconds: 900,
            ),
          ),
        ),
      );

      expect(
        shown.component.bufferingBar.cycle,
        const Duration(milliseconds: 900),
      );
      expect(
        shown.component.indeterminateProgressBar.cycle,
        const Duration(milliseconds: 1800),
      );
    });
  });

  test('Spinner Playground opens at the medium size', () {
    final knob = _knob('Spinner', 'size') as NullableEnumArg<WidgetSize>;

    expect(knob.value, WidgetSize.medium);
  });

  group('Spinner Variants', () {
    testWidgets('draws every look plain and colored at the six sizes, '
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

  testWidgets('Spinner indeterminate Variants draw the six sizes plain and '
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
            SquareSkeletonKnobsArgs.fixed(),
            animated: false,
          ),
        ),
      ),
    );

    expect(reduced, isTrue);
  });
}
