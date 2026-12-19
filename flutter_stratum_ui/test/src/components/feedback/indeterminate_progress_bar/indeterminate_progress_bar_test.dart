import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/indeterminate_bar_painter.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _frame = Duration(milliseconds: 500);

const _label = 'Scanning files';

const _barWidth = 200.0;

Finder get _subject => find.byType(StratumIndeterminateProgressBar);
Finder get _indicator => find.byWidgetPredicate(
  (widget) =>
      widget is LinearProgressIndicator ||
      (widget is CustomPaint && widget.painter is IndeterminateBarPainter),
);

Widget _widget({
  WidgetSize? size,
  String? label,
  bool showLabel = true,
  String? helperText,
  String? errorMessage,
  String? successMessage,
  bool showErrorText = true,
  bool showSuccessText = true,
  bool colored = false,
  ThemeMode? themeMode,
  FeedbackState? feedbackState,
  StratumProgressBarMetrics? metrics,
  double? customHeight,
  Duration? cycle,
}) => StratumIndeterminateProgressBar(
  size: size,
  metrics: metrics,
  customHeight: customHeight,
  cycle: cycle,
  label: label,
  showLabel: showLabel,
  helperText: helperText,
  errorMessage: errorMessage,
  successMessage: successMessage,
  showErrorText: showErrorText,
  showSuccessText: showSuccessText,
  colored: colored,
  themeMode: themeMode,
  feedbackState: feedbackState,
);

/// [bar] under the package default theme set, on the page background of
/// [mode].
Widget _defaultThemeHost(
  Widget bar, {
  ThemeMode mode = ThemeMode.light,
  TextDirection textDirection = TextDirection.ltr,
  bool highContrast = false,
  Locale? locale,
  double width = _barWidth,
}) {
  final theme = mode == ThemeMode.dark
      ? defaultThemeSet.dark!
      : defaultThemeSet.light;
  Widget child = Center(
    child: SizedBox(width: width, child: bar),
  );
  if (locale != null) {
    child = Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: child,
    );
  }
  return StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    highContrast: highContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: Directionality(
      textDirection: textDirection,
      child: ColoredBox(
        color: theme.color.background.defaults.normal,
        child: child,
      ),
    ),
  );
}

Widget _reducedHost(Widget bar, {required bool reduced}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: _defaultThemeHost(bar),
);

/// Every band the indicator paints now, in paint order: the track, drawn in
/// the pieces the moving fill leaves, and the fill bands that have any
/// length.
List<(Rect, Color)> _bands(WidgetTester tester) {
  final bands = <(Rect, Color)>[];
  try {
    expect(
      _indicator,
      paints..something((method, arguments) {
        if (method == #drawRRect) {
          bands.add((
            (arguments[0] as RRect).outerRect,
            (arguments[1] as Paint).color,
          ));
        } else if (method == #drawRect) {
          bands.add((arguments[0] as Rect, (arguments[1] as Paint).color));
        }
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return bands;
}

/// A matcher for a rect within 0.01 px of [expected] on every side.
Matcher _closeToRect(Rect expected) => isA<Rect>()
    .having((r) => r.left, 'left', closeTo(expected.left, 0.01))
    .having((r) => r.top, 'top', closeTo(expected.top, 0.01))
    .having((r) => r.right, 'right', closeTo(expected.right, 0.01))
    .having((r) => r.bottom, 'bottom', closeTo(expected.bottom, 0.01));

/// The bands drawn in the track color of [theme].
List<(Rect, Color)> _trackBands(WidgetTester tester, StratumThemeData theme) =>
    _bands(tester).where((band) => _isTrack(band.$2, theme)).toList();

/// The fill bands of [theme]: none when the fill has no length.
List<(Rect, Color)> _fills(WidgetTester tester, [StratumThemeData? theme]) {
  final themed = theme ?? defaultThemeSet.light;
  return _bands(tester).where((band) => !_isTrack(band.$2, themed)).toList();
}

bool _isTrack(Color color, StratumThemeData theme) =>
    color.toARGB32() == theme.color.background.control.progress.toARGB32();

/// The fill's length as a fraction of the bar's, for a bar that fills the
/// whole track.
double _fraction(WidgetTester tester) {
  final fills = _fills(tester);
  return fills.isEmpty
      ? 0
      : fills.last.$1.width / tester.getSize(_indicator).width;
}

/// Pumps two frames and whether the fill bands moved between them.
Future<bool> _fillMoves(WidgetTester tester) async {
  await tester.pump(_frame);
  final before = _fills(tester).map((band) => band.$1).toList();
  await tester.pump(_frame);
  final after = _fills(tester).map((band) => band.$1).toList();
  return before.isNotEmpty && after.toString() != before.toString();
}

/// The corner radius token the clip of the track carries.
BorderRadiusGeometry? _trackRadius(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find.descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout && widget.style?.clipBehavior != null,
        ),
      ),
    )
    .style
    ?.borderRadius;

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

Finder _glyph(IconData icon) => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Icon &&
        widget.icon?.codePoint == icon.codePoint &&
        widget.icon?.fontFamily == icon.fontFamily,
  ),
);

/// Records every `announce` message of [SystemChannels.accessibility].
List<String> _announceRecorder(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        announced.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

/// The semantics node a screen reader reads [label] from.
SemanticsNode _barNode(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

/// The contrast ratio of two opaque colors.
double _contrast(Color a, Color b) {
  final lighter = math.max(a.computeLuminance(), b.computeLuminance());
  final darker = math.min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

/// The widget size, thickness, and corner radius token of each size the bars
/// draw, plus `huge`, which takes its nearest step.
final List<(WidgetSize, double, double)> _steps = [
  (WidgetSize.small, 2.0, 0.0),
  (WidgetSize.medium, 8.0, 6.0),
  (WidgetSize.large, 24.0, 8.0),
  (WidgetSize.huge, 24.0, 8.0),
];

void main() {
  const success = FeedbackState.positive;
  const error = FeedbackState.negative;
  final light = defaultThemeSet.light;

  group('StratumIndeterminateProgressBar', () {
    testWidgets('moves its fill along the bar with no value', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      await tester.pump(_frame);
      final before = _fills(tester).map((band) => band.$1).toList();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(before, isNotEmpty);
      expect(tester.hasRunningAnimations, isTrue);
      expect(tester.binding.transientCallbackCount, 1);
      await tester.pump(_frame);
      final after = _fills(tester).map((band) => band.$1).toList();
      expect(after, isNot(before));
      expect(find.text(_label), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('takes one cycle from the theme: the segments return to the '
        'start after it', (tester) async {
      Widget host(Duration cycle) => StratumThemeApplication(
        themes: StratumThemeSet(
          light: light.copyWith(
            componentDurations: {
              ...light.componentDurations,
              'indeterminate-progress-bar.cycle': cycle,
            },
          ),
        ),
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(width: _barWidth, child: _widget()),
          ),
        ),
      );

      List<Rect> fills() => _fills(tester).map((band) => band.$1).toList();
      await tester.pumpWidget(host(const Duration(milliseconds: 900)));
      await tester.pump();
      final start = fills();
      await tester.pump(const Duration(milliseconds: 450));
      expect(fills(), isNot(start));
      await tester.pump(const Duration(milliseconds: 450));
      expect(fills(), [for (final fill in start) _closeToRect(fill)]);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    group('cycle', () {
      Widget themed(Widget bar, Duration themeCycle) => StratumThemeApplication(
        themes: StratumThemeSet(
          light: light.copyWith(
            componentDurations: {
              ...light.componentDurations,
              'indeterminate-progress-bar.cycle': themeCycle,
            },
          ),
        ),
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(width: _barWidth, child: bar),
          ),
        ),
      );

      List<Rect> fills(WidgetTester tester) =>
          _fills(tester).map((band) => band.$1).toList();

      testWidgets('an instance cycle wins over the theme: the segments '
          'return to the start after it', (tester) async {
        await tester.pumpWidget(
          themed(
            _widget(cycle: const Duration(milliseconds: 900)),
            const Duration(milliseconds: 3000),
          ),
        );
        await tester.pump();
        final start = fills(tester);
        await tester.pump(const Duration(milliseconds: 450));
        expect(fills(tester), isNot(start));
        await tester.pump(const Duration(milliseconds: 450));
        expect(fills(tester), [for (final fill in start) _closeToRect(fill)]);
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets("a bar with no cycle keeps the theme's", (tester) async {
        await tester.pumpWidget(
          themed(_widget(), const Duration(milliseconds: 900)),
        );
        await tester.pump();
        final start = fills(tester);
        await tester.pump(const Duration(milliseconds: 900));
        expect(fills(tester), [for (final fill in start) _closeToRect(fill)]);
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets("a cycle of 100 ms, under the theme's lower bound, runs "
          'one cycle in 100 ms', (tester) async {
        await tester.pumpWidget(
          themed(
            _widget(cycle: const Duration(milliseconds: 100)),
            const Duration(milliseconds: 1800),
          ),
        );
        await tester.pump();
        final start = fills(tester);
        await tester.pump(const Duration(milliseconds: 50));
        expect(fills(tester), isNot(start));
        await tester.pump(const Duration(milliseconds: 50));
        expect(fills(tester), [for (final fill in start) _closeToRect(fill)]);
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('a cycle changed on rebuild retimes the running loop', (
        tester,
      ) async {
        await tester.pumpWidget(
          themed(
            _widget(cycle: const Duration(milliseconds: 900)),
            const Duration(milliseconds: 1800),
          ),
        );
        await tester.pump();
        await tester.pumpWidget(
          themed(
            _widget(cycle: const Duration(milliseconds: 400)),
            const Duration(milliseconds: 1800),
          ),
        );
        await tester.pump();
        final start = fills(tester);
        await tester.pump(const Duration(milliseconds: 200));
        expect(fills(tester), isNot(start));
        await tester.pump(const Duration(milliseconds: 200));
        expect(fills(tester), [for (final fill in start) _closeToRect(fill)]);
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('a zero cycle holds a still band and runs no ticker', (
        tester,
      ) async {
        await tester.pumpWidget(
          themed(
            _widget(cycle: Duration.zero),
            const Duration(milliseconds: 1800),
          ),
        );
        await tester.pump(_frame);
        expect(tester.hasRunningAnimations, isFalse);
        expect(_fills(tester), isEmpty);
        final still = tester.getSize(find.byType(ColoredBox).last);
        expect(still.width, closeTo(_barWidth * 304 / 560, 0.01));
      });

      testWidgets('reduced motion keeps the still band with a cycle set', (
        tester,
      ) async {
        await tester.pumpWidget(
          _reducedHost(
            _widget(cycle: const Duration(milliseconds: 900)),
            reduced: true,
          ),
        );
        await tester.pump(_frame);
        expect(tester.hasRunningAnimations, isFalse);
        expect(_fills(tester), isEmpty);
      });

      testWidgets('a negative cycle stops a debug build', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(cycle: const Duration(milliseconds: -1))),
        );
        expect(tester.takeException(), isA<AssertionError>());
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('moves its segments as the Material indicator does at fixed '
        'shares of the cycle', (tester) async {
      Future<List<Rect>> materialFills(int milliseconds) async {
        final controller = AnimationController(
          vsync: const TestVSync(),
          value: milliseconds / 1800,
        );
        addTearDown(controller.dispose);
        const fill = Color(0xFFFF0000);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: _barWidth,
                child: LinearProgressIndicator(
                  controller: controller,
                  minHeight: 8,
                  color: fill,
                  backgroundColor: const Color(0xFF0000FF),
                  borderRadius: BorderRadius.zero,
                  stopIndicatorRadius: 0,
                  trackGap: 0,
                  // ignore: deprecated_member_use, the 2024 look has no other switch until the flag's default flips
                  year2023: false,
                ),
              ),
            ),
          ),
        );
        final fills = <Rect>[];
        try {
          expect(
            find.byType(LinearProgressIndicator),
            paints..something((method, arguments) {
              if (method == #drawRRect &&
                  (arguments[1] as Paint).color == fill) {
                fills.add((arguments[0] as RRect).outerRect);
              }
              return false;
            }),
          );
        } on TestFailure {
          // The matcher never accepts: it only collects.
        }
        await tester.pumpWidget(const SizedBox.shrink());
        return fills;
      }

      for (final milliseconds in [0, 333, 1000, 1267, 1500]) {
        final expected = await materialFills(milliseconds);
        await tester.pumpWidget(_defaultThemeHost(_widget()));
        await tester.pump();
        await tester.pump(Duration(milliseconds: milliseconds));
        expect(_fills(tester).map((band) => band.$1).toList(), [
          for (final rect in expected) _closeToRect(rect),
        ], reason: 'at $milliseconds ms of 1800');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('holds a still band and runs no ticker when the theme cycle '
        'is zero', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(
            light: light.copyWith(
              componentDurations: {
                ...light.componentDurations,
                'indeterminate-progress-bar.cycle': Duration.zero,
              },
            ),
          ),
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(width: _barWidth, child: _widget()),
            ),
          ),
        ),
      );
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isFalse);
      expect(_fills(tester), isEmpty);
      final still = tester.getSize(find.byType(ColoredBox).last);
      expect(still.width, closeTo(_barWidth * 304 / 560, 0.01));
    });

    testWidgets('keeps the fill inside the track', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      await tester.pump(_frame);
      expect(tester.getSize(_indicator).width, _barWidth);
      for (final (fill, _) in _fills(tester)) {
        expect(fill.left, greaterThanOrEqualTo(0));
        expect(fill.right, lessThanOrEqualTo(_barWidth));
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('right-to-left: the moving fill is the mirror of its '
        'left-to-right fill, over the same track', (tester) async {
      Future<List<Rect>> fillsIn(TextDirection direction) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _defaultThemeHost(_widget(), textDirection: direction),
        );
        await tester.pump(_frame);
        final fills = _fills(tester).map((band) => band.$1).toList()
          ..sort((a, b) => a.left.compareTo(b.left));
        await tester.pumpWidget(const SizedBox.shrink());
        return fills;
      }

      final ltr = await fillsIn(TextDirection.ltr);
      final rtl = await fillsIn(TextDirection.rtl);
      expect(ltr, isNotEmpty);
      expect(
        rtl,
        [
          for (final fill in ltr.reversed)
            Rect.fromLTRB(
              _barWidth - fill.right,
              fill.top,
              _barWidth - fill.left,
              fill.bottom,
            ),
        ].map(_closeToRect).toList(),
      );
      expect(rtl, isNot(ltr));
    });

    testWidgets('keeps running its fill through a rebuild', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      await tester.pump(_frame);
      await tester.pumpWidget(_defaultThemeHost(_widget(label: 'Saving')));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('reduced motion: shows a still band and runs no ticker, from '
        'the start', (tester) async {
      await tester.pumpWidget(_reducedHost(_widget(), reduced: true));
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.getSize(_indicator).width, _barWidth);
      expect(_fills(tester), isEmpty);
      final still = tester.getSize(find.byType(ColoredBox).last);
      expect(still.width, closeTo(_barWidth * 304 / 560, 0.01));
      final center = tester.getCenter(find.byType(ColoredBox).last).dx;
      expect(center, tester.getCenter(_indicator).dx);
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: turned on mid-run it stops the bar, and '
        'turned off it runs on', (tester) async {
      await tester.pumpWidget(_reducedHost(_widget(), reduced: false));
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(_reducedHost(_widget(), reduced: true));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(_reducedHost(_widget(), reduced: false));
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue);
      expect(tester.binding.transientCallbackCount, 1);
      expect(await _fillMoves(tester), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('takes the 2024 Material look whatever Material theme sits '
        'above it', (tester) async {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(
            progressIndicatorTheme: const ProgressIndicatorThemeData(
              borderRadius: BorderRadius.all(Radius.circular(9)),
              stopIndicatorRadius: 4,
              trackGap: 6,
              linearMinHeight: 30,
              color: Color(0xFF00FF00),
              linearTrackColor: Color(0xFFFF00FF),
            ),
          ),
          child: _defaultThemeHost(_widget(size: WidgetSize.small)),
        ),
      );
      await tester.pump(_frame);
      expect(_trackBands(tester, light), isNotEmpty);
      for (final (_, color) in _fills(tester)) {
        expect(
          color,
          isSameColorAs(light.color.background.defaults.normalInverse),
        );
      }
      expect(
        tester.getSize(_indicator).height,
        StratumProgressBarMetrics.of(WidgetSize.small).thickness,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    for (final (size, thickness, _) in _steps) {
      testWidgets('draw the Figma bar: a ${size.name} bar is $thickness px '
          'thick', (tester) async {
        await tester.pumpWidget(_defaultThemeHost(_widget(size: size)));
        expect(tester.getSize(_indicator).height, thickness);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets('draw the Figma bar: the track corner radius follows the size '
        'step', (tester) async {
      for (final (size, _, radius) in _steps) {
        await tester.pumpWidget(_defaultThemeHost(_widget(size: size)));
        expect(_trackRadius(tester), BorderRadius.circular(radius));
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    group('metrics', () {
      final medium = StratumProgressBarMetrics.of(WidgetSize.medium);

      testWidgets('a bar given metrics draws that thickness while one with '
          'none keeps its step', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              size: WidgetSize.medium,
              metrics: medium.copyWith(thickness: 12),
            ),
          ),
        );
        expect(tester.getSize(_indicator).height, 12);
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: WidgetSize.medium)),
        );
        expect(tester.getSize(_indicator).height, medium.thickness);
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('a custom height wins over metrics', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              size: WidgetSize.medium,
              metrics: medium.copyWith(thickness: 12),
              customHeight: 5,
            ),
          ),
        );
        expect(tester.getSize(_indicator).height, 5);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('takes the theme default size when no size is passed', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      final size = light.defaultWidgetSize.valueForWindow(
        () => WindowSize.mobile,
      );
      expect(
        tester.getSize(_indicator).height,
        StratumProgressBarMetrics.of(size).thickness,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('fills in the inverse background token, or the blue one when '
        'colored, on the progress track', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      await tester.pump(_frame);
      expect(_trackBands(tester, light), isNotEmpty);
      expect(_fills(tester), isNotEmpty);
      for (final (_, color) in _fills(tester)) {
        expect(
          color,
          isSameColorAs(light.color.background.defaults.normalInverse),
        );
      }
      await tester.pumpWidget(_defaultThemeHost(_widget(colored: true)));
      await tester.pump();
      for (final (_, color) in _fills(tester)) {
        expect(color, isSameColorAs(light.color.background.color.blue));
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('shows the label above the bar and the helper text under it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, helperText: 'About a minute')),
      );
      final bar = tester.getRect(_indicator);
      expect(
        tester.getBottomLeft(find.text(_label)).dy,
        lessThanOrEqualTo(bar.top),
      );
      expect(
        tester.getTopLeft(find.text('About a minute')).dy,
        greaterThanOrEqualTo(bar.bottom),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('shows no text with no label shown and no helper text', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(showLabel: false)));
      expect(find.byType(Text), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('hides its label by default and shows it with showLabel', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(const StratumIndeterminateProgressBar(label: _label)),
      );
      expect(find.text(_label), findsNothing);
      await tester.pumpWidget(
        _defaultThemeHost(
          const StratumIndeterminateProgressBar(label: _label, showLabel: true),
        ),
      );
      expect(find.text(_label), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('an empty text prop asserts in debug builds', (tester) async {
      <String, Widget Function()>{
        'StratumIndeterminateProgressBar.label': () =>
            StratumIndeterminateProgressBar(label: ''),
        'StratumIndeterminateProgressBar.helperText': () =>
            StratumIndeterminateProgressBar(helperText: ''),
        'StratumIndeterminateProgressBar.errorMessage': () =>
            StratumIndeterminateProgressBar(errorMessage: ''),
        'StratumIndeterminateProgressBar.successMessage': () =>
            StratumIndeterminateProgressBar(successMessage: ''),
      }.forEach((prop, build) {
        expect(build, throwsAssertionNaming(prop));
      });
    });

    testWidgets('colors the label with the primary and the helper text with '
        'the secondary text token', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, helperText: 'About a minute')),
      );
      final text = light.color.text.defaults;
      expect(_textColor(tester, _label), text.primary);
      expect(_textColor(tester, 'About a minute'), text.secondary);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      await tester.pump(_frame);
      final lightFill = _fills(tester).first.$2;
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), mode: ThemeMode.dark),
      );
      await tester.pump();
      expect(_fills(tester, defaultThemeSet.dark).first.$2, isNot(lightFill));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('follows the themeMode it is given', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(themeMode: ThemeMode.dark)),
      );
      await tester.pump(_frame);
      expect(
        _fills(tester, defaultThemeSet.dark).first.$2,
        isSameColorAs(
          defaultThemeSet.dark!.color.background.defaults.normalInverse,
        ),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('StratumIndeterminateProgressBar accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled targets pass '
        'in the dark theme', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(label: _label, helperText: 'About a minute'),
          mode: ThemeMode.dark,
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets('text scale: twice the text size wraps the label and helper '
        'text and keeps the thickness step', (tester) async {
      const long = 'Scanning your photos in the shared album';
      const helper = 'This takes about a minute on a slow connection';
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _defaultThemeHost(
          _widget(size: WidgetSize.medium, label: long, helperText: helper),
          width: 300,
        ),
      );
      await tester.pumpWidget(host(1));
      final plainLabel = tester.getSize(find.text(long));
      final plainHelper = tester.getSize(find.text(helper));
      final plainBar = tester.getSize(_subject);
      await tester.pumpWidget(host(2));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_indicator).height, 8);
      expect(
        tester.getSize(find.text(long)).height,
        greaterThan(plainLabel.height),
      );
      expect(
        tester.getSize(find.text(helper)).height,
        greaterThan(plainHelper.height),
      );
      expect(tester.getSize(_subject).height, greaterThan(plainBar.height));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('screen reader: reads as a busy indicator with its label and '
        'no value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, helperText: 'About a minute')),
      );
      final node = _barNode(tester, _label);
      final data = node.getSemanticsData();
      expect(data.label, _label);
      expect(data.role, SemanticsRole.loadingSpinner);
      expect(data.value, isEmpty);
      expect(data.hint, 'About a minute');
      expect(node.childrenCount, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets('screen reader: reads the built-in loading label with no '
        'label, in English and Thai', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('en')),
      );
      expect(_barNode(tester, 'Loading').getSemanticsData().label, 'Loading');
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('th')),
      );
      expect(
        _barNode(tester, 'กำลังโหลด').getSemanticsData().label,
        'กำลังโหลด',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets('screen reader: the caller label wins over the built-in one', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label), locale: const Locale('th')),
      );
      expect(_barNode(tester, _label).getSemanticsData().label, _label);
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets('screen reader: the outcome reads as its message with no '
        'role, and the bar node returns with none', (tester) async {
      final handle = tester.ensureSemantics();
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          label: _label,
          feedbackState: outcome,
          errorMessage: 'No network',
        ),
        locale: const Locale('en'),
      );
      await tester.pumpWidget(host(error));
      final node = _barNode(tester, 'No network');
      expect(node.getSemanticsData().role, isNot(SemanticsRole.loadingSpinner));
      expect(node.getSemanticsData().value, isEmpty);
      expect(node.childrenCount, 0);
      expect(find.bySemanticsLabel(_label), findsNothing);
      await tester.pumpWidget(host(success));
      expect(_barNode(tester, 'Done').getSemanticsData().value, isEmpty);
      await tester.pumpWidget(host(null));
      expect(
        _barNode(tester, _label).getSemanticsData().role,
        SemanticsRole.loadingSpinner,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in the dark themes',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(label: _label, helperText: 'About a minute'),
              mode: ThemeMode.dark,
              highContrast: highContrast,
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        await tester.pumpWidget(const SizedBox.shrink());
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: label contrast passes in the light themes',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(label: _label),
              highContrast: highContrast,
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        await tester.pumpWidget(const SizedBox.shrink());
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: helper text contrast passes in the light '
      'themes',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(helperText: 'About a minute'),
              highContrast: highContrast,
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        await tester.pumpWidget(const SizedBox.shrink());
        handle.dispose();
      },
      // WORKAROUND: Figma text/default/secondary is 4.00:1 on the page background; remove when Figma raises it
      skip: true,
    );

    testWidgets('contrast in every theme: the plain and colored fill meet 3:1 '
        'against the page', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        final page = theme.color.background.defaults.normal;
        final fills = theme.color.background;
        expect(
          _contrast(fills.defaults.normalInverse, page),
          greaterThanOrEqualTo(3),
        );
        expect(_contrast(fills.color.blue, page), greaterThanOrEqualTo(3));
      }
    });

    testWidgets(
      'contrast in every theme: the track and the outcome fills meet 3:1 '
      'against the page',
      (tester) async {
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          final page = theme.color.background.defaults.normal;
          final fills = theme.color.background;
          final track = Color.alphaBlend(fills.control.progress, page);
          expect(_contrast(track, page), greaterThanOrEqualTo(3));
          expect(
            _contrast(fills.color.negative, page),
            greaterThanOrEqualTo(3),
          );
          expect(
            _contrast(fills.color.positive, page),
            greaterThanOrEqualTo(3),
          );
        }
      },
      // WORKAROUND: Figma's track is background.control.progress (black at
      // 4%, 1.1:1 on the page) and its outcome fills are
      // background.color.negative (3.8:1 in light) and
      // background.color.positive (2.2:1 in light), kept as drawn by the
      // Owner's ruling, under the 3:1 non-text line; remove when those
      // tokens reach 3:1 or the ruling changes.
      skip: true,
    );

    testWidgets('color-only meaning: the busy fill moves and the label names '
        'the work under high contrast', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label), highContrast: true),
      );
      await tester.pump(_frame);
      final before = _fills(tester).map((band) => band.$1).toList();
      await tester.pump(_frame);
      expect(_fills(tester).map((band) => band.$1).toList(), isNot(before));
      expect(_barNode(tester, _label).getSemanticsData().label, _label);
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the bar holds '
          'still', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _defaultThemeHost(_widget()),
          ),
        );
        await tester.pump(_frame);
        expect(_fills(tester), isEmpty);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('reduced motion: the outcome fill shows at once with no '
        'movement', (tester) async {
      await tester.pumpWidget(_reducedHost(_widget(), reduced: true));
      await tester.pumpWidget(
        _reducedHost(_widget(feedbackState: error), reduced: true),
      );
      await tester.pump();
      expect(_fraction(tester), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('StratumIndeterminateProgressBar announcement', () {
    testWidgets('announces its label once when it shows, and nothing as the '
        'fill moves', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      await tester.pump();
      await tester.pump(_frame);
      await tester.pump(_frame);
      expect(announced, [_label]);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('announces the built-in loading label once in English and '
        'Thai', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('en')),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('th')),
      );
      await tester.pump();
      expect(announced, ['Loading', 'กำลังโหลด']);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('announces nothing when its label or size changes', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      await tester.pump();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: 'Saving', size: WidgetSize.large)),
      );
      await tester.pump(_frame);
      expect(announced, [_label]);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('announces nothing while its subtree is offstage', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        TickerMode(
          enabled: false,
          child: _defaultThemeHost(_widget(label: _label)),
        ),
      );
      await tester.pump(_frame);
      expect(announced, isEmpty);
    });

    testWidgets('announces the outcome message, not the loading label, when '
        'it shows with an outcome', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            label: _label,
            feedbackState: success,
            successMessage: 'Scanned',
          ),
        ),
      );
      await tester.pump();
      expect(announced, ['Scanned']);
    });

    testWidgets('announces the error message once when the outcome turns to '
        'error, even when its text is hidden', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          label: _label,
          errorMessage: 'Scan failed',
          showErrorText: false,
          feedbackState: outcome,
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pump();
      await tester.pumpWidget(host(error));
      await tester.pump(_frame);
      expect(announced, [_label, 'Scan failed']);
    });

    testWidgets('announces the built-in done and failed labels with no '
        'message, in English and Thai', (tester) async {
      for (final (locale, done, failed) in [
        (const Locale('en'), 'Done', 'Failed'),
        (const Locale('th'), 'เสร็จแล้ว', 'ไม่สำเร็จ'),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        final announced = _announceRecorder(tester);
        for (final outcome in [null, success, error]) {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(label: _label, feedbackState: outcome),
              locale: locale,
            ),
          );
          await tester.pump();
        }
        expect(announced.skip(1), [done, failed]);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('announces the built-in label for no message', (tester) async {
      final announced = _announceRecorder(tester);
      for (final outcome in [null, success]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(feedbackState: outcome),
            locale: const Locale('en'),
          ),
        );
        await tester.pump();
      }
      expect(announced, ['Loading', 'Done']);
      expect(find.text(''), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
      'announces the loading start again when the feedback state returns '
      'to null, and nothing when it stays the same',
      (tester) async {
        final announced = _announceRecorder(tester);
        Widget host(FeedbackState? outcome, {String? message}) =>
            _defaultThemeHost(
              _widget(
                label: _label,
                feedbackState: outcome,
                successMessage: message,
              ),
            );
        await tester.pumpWidget(host(null));
        await tester.pump();
        await tester.pumpWidget(host(success));
        await tester.pump();
        await tester.pumpWidget(host(success, message: 'Scanned'));
        await tester.pumpWidget(host(null));
        await tester.pump(_frame);
        expect(announced, [_label, 'Done', _label]);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });

  group('StratumIndeterminateProgressBar outcome', () {
    test('asserts on info and warning feedback states', () {
      for (final state in [FeedbackState.info, FeedbackState.warning]) {
        expect(() => _widget(feedbackState: state), throwsAssertionError);
      }
    });

    testWidgets('draws the moving bar, with no glyph or message, with no '
        'feedback state', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(errorMessage: 'Scan failed', successMessage: 'Scanned'),
        ),
      );
      await tester.pump(_frame);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('Scan failed'), findsNothing);
      expect(find.text('Scanned'), findsNothing);
      expect(_glyph(PhosphorIconsFill.warning), findsNothing);
      expect(_glyph(PhosphorIconsRegular.check), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('shows the error fill and message under the bar, with the '
        'warning glyph', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(feedbackState: error, errorMessage: 'Scan failed'),
        ),
      );
      await tester.pump(_frame);
      expect(_fraction(tester), 1);
      expect(
        _fills(tester).last.$2,
        isSameColorAs(light.color.background.color.negative),
      );
      expect(find.text('Scan failed'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Scan failed')).dy,
        greaterThanOrEqualTo(tester.getRect(_indicator).bottom),
      );
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      expect(_glyph(PhosphorIconsRegular.check), findsNothing);
      expect(
        _textColor(tester, 'Scan failed'),
        light.color.text.color.negative,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('shows the success fill and message under the bar, with the '
        'check glyph', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(feedbackState: success, successMessage: 'Scanned'),
        ),
      );
      await tester.pump(_frame);
      expect(_fraction(tester), 1);
      expect(
        _fills(tester).last.$2,
        isSameColorAs(light.color.background.color.positive),
      );
      expect(find.text('Scanned'), findsOneWidget);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
      expect(_glyph(PhosphorIconsFill.warning), findsNothing);
      expect(_textColor(tester, 'Scanned'), light.color.text.color.positive);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('shows only the glyph when the caller hides the message text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            feedbackState: error,
            errorMessage: 'Scan failed',
            showErrorText: false,
          ),
        ),
      );
      await tester.pump(_frame);
      expect(find.text('Scan failed'), findsNothing);
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            feedbackState: success,
            successMessage: 'Scanned',
            showSuccessText: false,
          ),
        ),
      );
      await tester.pump(_frame);
      expect(find.text('Scanned'), findsNothing);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
    });

    testWidgets('keeps the helper text under the bar beside the outcome', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            feedbackState: error,
            errorMessage: 'Scan failed',
            helperText: 'Try again',
          ),
        ),
      );
      await tester.pump(_frame);
      expect(
        tester.getTopLeft(find.text('Try again')).dy,
        greaterThan(tester.getTopLeft(find.text('Scan failed')).dy),
      );
    });

    testWidgets('moves again when the outcome goes back to none', (
      tester,
    ) async {
      Widget host(FeedbackState? outcome) =>
          _defaultThemeHost(_widget(feedbackState: outcome));
      await tester.pumpWidget(host(error));
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(host(null));
      await tester.pump(_frame);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.hasRunningAnimations, isTrue);
      expect(tester.binding.transientCallbackCount, 1);
      expect(await _fillMoves(tester), isTrue);
      expect(
        _fills(tester).first.$2,
        isSameColorAs(light.color.background.defaults.normalInverse),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    for (final (mode, outcome) in [
      (ThemeMode.light, error),
      (ThemeMode.dark, error),
      (ThemeMode.light, success),
      (ThemeMode.dark, success),
    ]) {
      testWidgets(
        'contrast and labels: text contrast passes beside the ${outcome.name} '
        'fill in the ${mode.name} theme',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(
                label: _label,
                feedbackState: outcome,
                errorMessage: 'Scan failed',
                successMessage: 'Scanned',
              ),
              mode: mode,
            ),
          );
          await tester.pump(_frame);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );
    }

    testWidgets('color-only meaning: the glyph and message show beside the '
        'outcome color under high contrast', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(feedbackState: error, errorMessage: 'Scan failed'),
          highContrast: true,
        ),
      );
      await tester.pump(_frame);
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      expect(find.text('Scan failed'), findsOneWidget);
    });

    testWidgets('color-only meaning: the success glyph and message show beside '
        'the outcome color under high contrast', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(feedbackState: success, successMessage: 'Scan done'),
          highContrast: true,
        ),
      );
      await tester.pump(_frame);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
      expect(find.text('Scan done'), findsOneWidget);
    });

    testWidgets('text scale: twice the text size grows the glyph with the '
        'message', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _defaultThemeHost(
          _widget(feedbackState: error, errorMessage: 'Scan failed'),
        ),
      );
      await tester.pumpWidget(host(1));
      final plain = tester.getSize(_glyph(PhosphorIconsFill.warning)).height;
      await tester.pumpWidget(host(2));
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_glyph(PhosphorIconsFill.warning)).height,
        greaterThan(plain),
      );
    });
  });
}
