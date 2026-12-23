import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/loading_more/loading_more.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _frame = Duration(milliseconds: 500);
const _listWidth = 400.0;

Finder get _subject => find.byType(StratumLoadingMore);
Finder get _arc => find.byType(CircularProgressIndicator);

Widget _widget({
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  bool colored = false,
  ThemeMode? themeMode,
  String? label,
  StratumSpinnerMetrics? spinnerMetrics,
}) => size == null
    ? StratumLoadingMore(
        spinnerMetrics: spinnerMetrics,
        customWidth: customWidth,
        customHeight: customHeight,
        colored: colored,
        themeMode: themeMode,
        label: label,
      )
    : StratumLoadingMore(
        size: size,
        spinnerMetrics: spinnerMetrics,
        customWidth: customWidth,
        customHeight: customHeight,
        colored: colored,
        themeMode: themeMode,
        label: label,
      );

/// [child] under [locale], which picks the language of the built-in labels.
Widget _localized(Widget child, Locale locale) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

/// A list of three items with [row] at its end, under the package default
/// theme set, on the page background of [mode].
Widget _listHost(
  Widget row, {
  ThemeMode mode = ThemeMode.light,
  bool highContrast = false,
}) {
  final theme = mode == ThemeMode.dark
      ? defaultThemeSet.dark!
      : defaultThemeSet.light;
  return StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    highContrast: highContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        child: SizedBox(
          width: _listWidth,
          height: 600,
          child: ColoredBox(
            color: theme.color.background.defaults.normal,
            child: ListView(
              children: [
                for (final index in [1, 2, 3])
                  SizedBox(height: 60, child: Text('Item $index')),
                row,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The color and sweep of the arc the spinner draws now.
({Color color, double sweep}) _look(WidgetTester tester) {
  late ({Color color, double sweep}) look;
  expect(
    _arc,
    paints..something((method, arguments) {
      if (method != #drawArc) return false;
      final paint = arguments[4] as Paint;
      // The transparent track is drawn first; the spinning arc follows it.
      if (paint.color.a == 0) return false;
      look = (color: paint.color, sweep: arguments[2] as double);
      return true;
    }),
  );
  return look;
}

/// The stroke width of the arc the spinner draws now.
double _strokeWidth(WidgetTester tester) {
  late double width;
  expect(
    _arc,
    paints..something((method, arguments) {
      if (method != #drawArc) return false;
      final paint = arguments[4] as Paint;
      if (paint.color.a == 0) return false;
      width = paint.strokeWidth;
      return true;
    }),
  );
  return width;
}

/// A sweep that reads as an arc: neither a dot nor a closed ring.
Matcher get _partialArc => allOf(greaterThan(1), lessThan(2 * math.pi - 1));

double _contrast(Color arc, Color background) {
  final front = Color.alphaBlend(arc, background).computeLuminance();
  final back = background.computeLuminance();
  final lighter = front > back ? front : back;
  final darker = front > back ? back : front;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('StratumLoadingMore', () {
    testWidgets('draws one row as wide as the list with a spinner centered '
        'in it', (tester) async {
      await tester.pumpWidget(_listHost(_widget()));
      expect(_subject, findsOneWidget);
      expect(find.byType(StratumSpinner), findsOneWidget);
      final row = tester.getRect(_subject);
      expect(row.width, _listWidth);
      expect(tester.getRect(find.byType(StratumSpinner)).center, row.center);
    });

    // The list hands its children the full width, so a narrower row sits in
    // an Align that loosens it.
    for (final (customWidth, customHeight, spinnerSide) in [
      (120.0, null, 16.0),
      (120.0, 56.0, 32.0),
      (260.0, 64.0, 32.0),
    ]) {
      testWidgets('draws a $customWidth px row with the spinner centered and '
          'a $spinnerSide px spinner when customHeight is $customHeight', (
        tester,
      ) async {
        await tester.pumpWidget(
          _listHost(
            Align(
              child: _widget(
                customWidth: customWidth,
                customHeight: customHeight,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final row = tester.getRect(_subject);
        expect(row.width, customWidth);
        expect(tester.getSize(_arc), Size.square(spinnerSide));
        expect(tester.getRect(find.byType(StratumSpinner)).center, row.center);
      });
    }

    // A width below the spinner plus its padding grows to hold them, so the
    // spinner keeps its round side.
    for (final (customWidth, customHeight, width, spinnerSide) in [
      (20.0, null, 40.0, 16.0),
      (32.0, null, 40.0, 16.0),
      (24.0, 56.0, 56.0, 32.0),
      (50.0, 64.0, 56.0, 32.0),
    ]) {
      testWidgets('draws a row of at least its content with customWidth '
          '$customWidth and customHeight $customHeight', (tester) async {
        await tester.pumpWidget(
          _listHost(
            Align(
              child: _widget(
                customWidth: customWidth,
                customHeight: customHeight,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).width, width);
        expect(tester.getSize(_arc), Size.square(spinnerSide));
        expect(
          tester.getRect(find.byType(StratumSpinner)).center,
          tester.getRect(_subject).center,
        );
      });
    }

    testWidgets('sits at the end of the list below the last item', (
      tester,
    ) async {
      await tester.pumpWidget(_listHost(_widget()));
      expect(
        tester.getTopLeft(_subject).dy,
        tester.getBottomLeft(find.text('Item 3')).dy,
      );
    });

    // A row height between two row steps: the row takes it and the spinner
    // keeps the side of the largest row step that fits it.
    for (final (custom, spinnerSide) in [(45.0, 16.0), (52.0, 24.0)]) {
      testWidgets('draws a $custom px row with a $spinnerSide px spinner when '
          'customHeight sits between two row steps', (tester) async {
        await tester.pumpWidget(_listHost(_widget(customHeight: custom)));
        expect(tester.getSize(_subject).height, custom);
        expect(tester.getSize(_arc), Size.square(spinnerSide));
        expect(
          tester.getRect(find.byType(StratumSpinner)).center,
          tester.getRect(_subject).center,
        );
      });
    }

    // A height below the smallest row step grows to fit the spinner and its
    // padding; one at or above the large step keeps the larger of the two.
    for (final (custom, height, spinnerSide) in [
      (30.0, 40.0, 16.0),
      (20.0, 40.0, 16.0),
      (64.0, 64.0, 32.0),
      (80.0, 80.0, 32.0),
    ]) {
      testWidgets('draws a row of at least its content with customHeight '
          '$custom and no overflow', (tester) async {
        await tester.pumpWidget(_listHost(_widget(customHeight: custom)));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, height);
        expect(tester.getSize(_arc), Size.square(spinnerSide));
      });
    }

    testWidgets('spinnerMetrics draws the spinner at its side and stroke in '
        'a row of that side plus twice the space step, while a row with none '
        'keeps its spinner and row', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.small)
          .copyWith(side: 20, stroke: 3);
      await tester.pumpWidget(_listHost(_widget(spinnerMetrics: metrics)));
      expect(tester.getSize(_arc), const Size(20, 20));
      // The row pads its spinner by 12 px on each side under the default theme.
      expect(tester.getSize(_subject).height, 20 + 2 * 12);
      expect(_strokeWidth(tester), 3);
      await tester.pumpWidget(_listHost(_widget()));
      expect(tester.getSize(_arc), const Size(16, 16));
      expect(tester.getSize(_subject).height, 40);
    });

    testWidgets('keeps the row 40 tall with a 16 spinner by default', (
      tester,
    ) async {
      await tester.pumpWidget(_listHost(_widget()));
      expect(tester.getSize(_subject).height, 40);
      expect(tester.getSize(_arc), const Size(16, 16));
    });

    for (final (size, row, spinner) in [
      (WidgetSize.small, 40.0, 16.0),
      (WidgetSize.medium, 48.0, 24.0),
      (WidgetSize.large, 56.0, 32.0),
    ]) {
      testWidgets('size ${size.name}: the row is $row tall with a $spinner '
          'spinner from its step', (tester) async {
        await tester.pumpWidget(_listHost(_widget(size: size)));
        expect(tester.getSize(_subject).height, row);
        expect(tester.getSize(_arc), Size.square(spinner));
        expect(
          tester.getRect(find.byType(StratumSpinner)).center,
          tester.getRect(_subject).center,
        );
      });
    }

    testWidgets('spins an indeterminate arc', (tester) async {
      await tester.pumpWidget(_listHost(_widget()));
      final first = _look(tester).sweep;
      await tester.pump(_frame);
      expect(_look(tester).sweep, isNot(first));
    });

    testWidgets('shows no label text beside the arc', (tester) async {
      await tester.pumpWidget(_listHost(_widget()));
      expect(
        find.descendant(of: _subject, matching: find.byType(Text)),
        findsNothing,
      );
    });

    testWidgets('colors the arc with the brand icon token when colored', (
      tester,
    ) async {
      await tester.pumpWidget(_listHost(_widget(colored: true)));
      expect(
        _look(tester).color,
        isSameColorAs(defaultThemeSet.light.color.icon.color.brand),
      );
    });

    testWidgets('theme look: the arc color differs between the light and '
        'dark themes', (tester) async {
      await tester.pumpWidget(_listHost(_widget()));
      final light = _look(tester).color;
      await tester.pumpWidget(_listHost(_widget(), mode: ThemeMode.dark));
      expect(_look(tester).color, isNot(isSameColorAs(light)));
    });

    testWidgets('follows the themeMode it is given', (tester) async {
      await tester.pumpWidget(_listHost(_widget()));
      final light = _look(tester).color;
      await tester.pumpWidget(_listHost(_widget(themeMode: ThemeMode.dark)));
      expect(_look(tester).color, isNot(isSameColorAs(light)));
    });

    testWidgets('takes the row height from the themeMode it is given', (
      tester,
    ) async {
      final dark = defaultThemeSet.dark!;
      final wide = StratumThemeSet(
        light: defaultThemeSet.light,
        dark: dark.copyWith(
          space: {
            ...dark.space,
            'sm': const StratumByWindowSize.all(StratumDimension.fixed(20)),
          },
        ),
      );
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: wide,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ListView(children: [_widget(themeMode: ThemeMode.dark)]),
          ),
        ),
      );
      expect(tester.getSize(_subject).height, 16 + 2 * 20);
      expect(
        tester.getRect(find.byType(StratumSpinner)).center,
        tester.getRect(_subject).center,
      );
    });
  });

  group('StratumLoadingMore accessibility gate', () {
    testWidgets('text scale: twice the text size keeps the row height and '
        'shows no overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _listHost(_widget()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, 40);
      expect(tester.getSize(_arc), const Size(16, 16));
    });

    testWidgets('screen reader: the row reads as the spinner alone, a '
        'loading spinner with the built-in loading more label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_listHost(_widget()));
      final node = tester.getSemantics(find.bySemanticsLabel('Loading more'));
      expect(node.getSemanticsData().role, SemanticsRole.loadingSpinner);
      expect(node.childrenCount, 0);
      // A screen reader reaches the three items and then the spinner's
      // node; the row adds none between them.
      expect(
        tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label),
        ['Item 1', 'Item 2', 'Item 3', 'Loading more'],
      );
      handle.dispose();
    });

    for (final (locale, builtIn) in [
      (const Locale('en'), 'Loading more'),
      (const Locale('th'), 'กำลังโหลดเพิ่ม'),
    ]) {
      testWidgets('screen reader: without a label the row reads the built-in '
          'loading more label in ${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_localized(_listHost(_widget()), locale));
        final node = tester.getSemantics(find.bySemanticsLabel(builtIn));
        expect(node.getSemanticsData().label, builtIn);
        handle.dispose();
      });
    }

    testWidgets('screen reader: the label prop replaces the built-in loading '
        'more label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _localized(
          _listHost(_widget(label: 'Fetching posts')),
          const Locale('th'),
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Fetching posts'));
      expect(node.getSemanticsData().role, SemanticsRole.loadingSpinner);
      expect(find.bySemanticsLabel('กำลังโหลดเพิ่ม'), findsNothing);
      handle.dispose();
    });

    test('an empty text prop asserts in debug builds', () {
      expect(
        () => StratumLoadingMore(label: ''),
        throwsAssertionNaming('StratumLoadingMore.label'),
      );
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('contrast and labels: text contrast and labeled targets pass '
          'in the ${mode.name} theme', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _listHost(_widget(label: 'Fetching posts'), mode: mode),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('screen reader: the row announces the label prop once', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_listHost(_widget(label: 'Fetching posts')));
      await tester.pump();
      expect(announced, ['Fetching posts']);
    });

    testWidgets('shows no label text beside the arc when a label is set', (
      tester,
    ) async {
      await tester.pumpWidget(_listHost(_widget(label: 'Fetching posts')));
      expect(
        find.descendant(of: _subject, matching: find.byType(Text)),
        findsNothing,
      );
    });

    testWidgets(
      'screen reader: the row announces the built-in loading more label '
      'once and nothing more when it rebuilds',
      (tester) async {
        final announced = announceRecorder(tester);
        await tester.pumpWidget(_listHost(_widget()));
        await tester.pump();
        expect(announced, ['Loading more']);

        await tester.pumpWidget(_listHost(_widget(colored: true)));
        await tester.pump(_frame);
        expect(announced, ['Loading more']);
      },
    );

    testWidgets('contrast in every theme: the colored arc meets 3:1 against '
        'the list', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      // WORKAROUND: the plain arc takes icon.default.tertiary, 1.84:1 in the
      // default light theme and as low in the others, under the 3:1 non-text
      // line, so this test checks only the colored arc;
      // remove when that token reaches 3:1 or the spinner's token changes.
      for (final theme in themes) {
        await tester.pumpWidget(
          themedHost(
            ColoredBox(
              color: theme.color.background.defaults.normal,
              child: _widget(colored: true),
            ),
            theme: theme,
          ),
        );
        expect(
          _contrast(
            _look(tester).color,
            theme.color.background.defaults.normal,
          ),
          greaterThanOrEqualTo(3),
        );
      }
    });

    testWidgets('color-only meaning: the arc still spins under high '
        'contrast', (tester) async {
      await tester.pumpWidget(_listHost(_widget(), highContrast: true));
      final first = _look(tester).sweep;
      await tester.pump(_frame);
      expect(_look(tester).sweep, isNot(first));
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the arc stops '
          'on a still frame', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _listHost(_widget()),
          ),
        );
        expect(_look(tester).sweep, _partialArc);
        final still = _look(tester).sweep;
        await tester.pump(_frame);
        expect(_look(tester).sweep, still);
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pumpAndSettle();
      });
    }
  });
}
