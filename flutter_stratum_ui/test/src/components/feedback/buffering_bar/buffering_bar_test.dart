import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/stripes_painter.dart';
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

const _tick = Duration(milliseconds: 100);

const _label = 'Buffering';

const _barWidth = 200.0;

Finder get _subject => find.byType(StratumBufferingBar);
Finder get _indicator => find.byType(LinearProgressIndicator);
Finder get _stripesPaint => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is StripesPainter,
  ),
);

Widget _widget({
  WidgetSize? size,
  double? value,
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
}) => StratumBufferingBar(
  size: size,
  metrics: metrics,
  customHeight: customHeight,
  cycle: cycle,
  value: value,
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

/// Every band the indicator paints now, in paint order: the track first,
/// then the fill when it has any length.
List<(Rect, Color)> _bands(WidgetTester tester) {
  final bands = <(Rect, Color)>[];
  try {
    expect(
      _indicator,
      paints..something((method, arguments) {
        if (method != #drawRRect) return false;
        bands.add((
          (arguments[0] as RRect).outerRect,
          (arguments[1] as Paint).color,
        ));
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return bands;
}

(Rect, Color) _track(WidgetTester tester) => _bands(tester).first;

/// The fill band, null when the fill has no length.
(Rect, Color)? _fillBand(WidgetTester tester) {
  final bands = _bands(tester);
  return bands.length > 1 ? bands.last : null;
}

/// The fill's length as a fraction of the track's.
double _fraction(WidgetTester tester) {
  final fill = _fillBand(tester);
  return fill == null ? 0 : fill.$1.width / _track(tester).$1.width;
}

Color _fillColor(WidgetTester tester) => _fillBand(tester)!.$2;

/// What the stripes paint now: the box they cover and their color.
/// Null while they paint nothing.
({Rect clip, Color color})? _stripes(WidgetTester tester) {
  Rect? clip;
  try {
    expect(
      _stripesPaint,
      paints..something((method, arguments) {
        if (method == #drawRect) clip = arguments[0] as Rect;
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  if (clip == null) return null;
  return (clip: clip!, color: _painter(tester).color);
}

StripesPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(_stripesPaint).painter! as StripesPainter;

/// The stripes' clip as a fraction of the bar's width.
double _stripeFraction(WidgetTester tester) {
  final stripes = _stripes(tester);
  return stripes == null
      ? 0
      : stripes.clip.width / tester.getSize(_indicator).width;
}

/// How far through its cycle the stripes are, 0.0 to 1.0.
double _stripePhase(WidgetTester tester) => _painter(tester).offset.value;

/// Pumps two ticks and whether the stripes moved between them.
Future<bool> _stripesMove(WidgetTester tester) async {
  await tester.pump(_tick);
  final before = _stripePhase(tester);
  await tester.pump(_tick);
  return _stripePhase(tester) != before;
}

/// The alpha of each pixel of [painter] drawn black on a [size] box, row by
/// row.
Future<List<int>> _render(
  WidgetTester tester,
  StripesPainter painter,
  Size size,
) async {
  final alphas = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), size);
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final bytes = (await image.toByteData())!;
    return [for (var i = 3; i < bytes.lengthInBytes; i += 4) bytes.getUint8(i)];
  });
  return alphas!;
}

/// The stripes at offset [phase], over [extent] of the width, in [direction].
StripesPainter _stripesAt(
  double phase, {
  double extent = 1,
  TextDirection direction = TextDirection.ltr,
}) => StripesPainter(
  AlwaysStoppedAnimation<double>(phase),
  extent,
  const Color(0xFF000000),
  textDirection: direction,
);

/// The theme of the package default with its stripe cycle at [cycle].
StratumThemeData _themeWithCycle(Duration cycle) =>
    defaultThemeSet.light.copyWith(
      componentDurations: {
        ...defaultThemeSet.light.componentDurations,
        'buffering-bar.cycle': cycle,
      },
    );

Widget _slowHost(Duration cycle, Widget bar) => StratumThemeApplication(
  themes: StratumThemeSet(light: _themeWithCycle(cycle)),
  themeMode: ThemeMode.light,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(width: _barWidth, child: bar),
    ),
  ),
);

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

Duration get _fillDuration => defaultThemeSet.light.animation.normal.duration!;

Duration get _cycle => defaultThemeSet.light.component.bufferingBar.cycle;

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
  final stripeColor = light.color.background.defaults.normal.withValues(
    alpha: 0.3,
  );

  group('StratumBufferingBar', () {
    testWidgets('fills 30 percent of its length from the start side with '
        'stripes over the fill only', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3, label: _label)),
      );
      final track = _track(tester).$1;
      final fill = _fillBand(tester)!.$1;
      expect(track.width, _barWidth);
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(fill.left, track.left);
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      expect(_stripes(tester)!.clip.left, track.left);
      expect(find.text(_label), findsOneWidget);
    });

    testWidgets('fills from the right side under right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(value: 0.3),
          textDirection: TextDirection.rtl,
        ),
      );
      final track = _track(tester).$1;
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(_fillBand(tester)!.$1.right, track.right);
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      expect(_stripes(tester)!.clip.right, track.right);
    });

    testWidgets('draws no fill and no stripes at value 0 and the whole bar '
        'at value 1', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0)));
      expect(_fillBand(tester), isNull);
      expect(_stripes(tester), isNull);
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 1)));
      await tester.pump(_fillDuration * 2);
      expect(_fraction(tester), 1);
      expect(_stripeFraction(tester), 1);
    });

    for (final (value, expected) in [(-0.5, 0.0), (1.7, 1.0)]) {
      testWidgets('clamps a value of $value to $expected', (tester) async {
        await tester.pumpWidget(_defaultThemeHost(_widget(value: value)));
        expect(_fraction(tester), expected);
        expect(_stripeFraction(tester), expected);
      });
    }

    testWidgets('moves to a new value on the sine curve over the theme '
        'motion', (tester) async {
      Widget host(double value) => _defaultThemeHost(_widget(value: value));
      await tester.pumpWidget(host(0.2));
      await tester.pumpWidget(host(0.6));
      await tester.pump(_fillDuration * 0.25);
      // easeInOutSine at a quarter of the duration is 0.1464 of the way.
      expect(_fraction(tester), closeTo(0.2 + 0.4 * 0.1464, 0.02));
      expect(_stripeFraction(tester), closeTo(0.2 + 0.4 * 0.1464, 0.02));
      await tester.pump(_fillDuration);
      expect(_fraction(tester), closeTo(0.6, 0.001));
      expect(_stripeFraction(tester), closeTo(0.6, 0.001));
    });

    for (final value in [null, double.nan]) {
      testWidgets('runs its stripes across the whole bar with a value of '
          '$value', (tester) async {
        await tester.pumpWidget(_defaultThemeHost(_widget(value: value)));
        expect(tester.widget<LinearProgressIndicator>(_indicator).value, 1);
        expect(_fraction(tester), 1);
        expect(_stripeFraction(tester), 1);
        expect(await _stripesMove(tester), isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets('moves its stripes along the bar at constant speed over one '
        'cycle of the theme motion', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.5)));
      await tester.pump();
      await tester.pump(_cycle * 0.25);
      expect(_stripePhase(tester), closeTo(0.25, 0.01));
      await tester.pump(_cycle * 0.25);
      expect(_stripePhase(tester), closeTo(0.5, 0.01));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('runs one ticker for the stripes and keeps the fill value '
        'while they move', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.3)));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(_frame);
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('runs no stripe ticker while the fill has no length and '
        'runs it once the value rises', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0)));
      await tester.pump(_tick);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.3)));
      await tester.pump(_tick);
      expect(tester.hasRunningAnimations, isTrue);
      expect(await _stripesMove(tester), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('runs no stripe ticker under a theme whose buffering bar '
        'cycle is zero, with the fill intact', (tester) async {
      await tester.pumpWidget(_slowHost(Duration.zero, _widget(value: 0.3)));
      await tester.pump(_tick);
      expect(tester.hasRunningAnimations, isFalse);
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
    });

    group('cycle', () {
      const themeCycle = Duration(milliseconds: 400);

      testWidgets('an instance cycle wins over the theme: the stripes run '
          'one cycle in that time', (tester) async {
        await tester.pumpWidget(
          _slowHost(
            themeCycle,
            _widget(value: 0.5, cycle: const Duration(milliseconds: 1000)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(_stripePhase(tester), closeTo(0.25, 0.01));
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets("a bar with no cycle keeps the theme's", (tester) async {
        await tester.pumpWidget(_slowHost(themeCycle, _widget(value: 0.5)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(_stripePhase(tester), closeTo(0.25, 0.01));
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets("a cycle of 100 ms, under the theme's lower bound, runs "
          'one cycle in 100 ms', (tester) async {
        await tester.pumpWidget(
          _slowHost(
            themeCycle,
            _widget(value: 0.5, cycle: const Duration(milliseconds: 100)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(_stripePhase(tester), closeTo(0.5, 0.01));
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('a cycle changed on rebuild retimes the running loop', (
        tester,
      ) async {
        await tester.pumpWidget(
          _slowHost(
            themeCycle,
            _widget(value: 0.5, cycle: const Duration(milliseconds: 1000)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(_stripePhase(tester), closeTo(0.5, 0.01));
        await tester.pumpWidget(
          _slowHost(
            themeCycle,
            _widget(value: 0.5, cycle: const Duration(milliseconds: 2000)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(_stripePhase(tester), closeTo(0.75, 0.02));
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('a zero cycle runs no stripe ticker, with the fill '
          'intact', (tester) async {
        await tester.pumpWidget(
          _slowHost(_cycle, _widget(value: 0.3, cycle: Duration.zero)),
        );
        await tester.pump(_tick);
        expect(tester.hasRunningAnimations, isFalse);
        expect(_fraction(tester), closeTo(0.3, 0.001));
        expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      });

      testWidgets('reduced motion keeps the stripes still with a cycle '
          'set', (tester) async {
        await tester.pumpWidget(
          _reducedHost(
            _widget(value: 0.3, cycle: const Duration(milliseconds: 100)),
            reduced: true,
          ),
        );
        expect(tester.hasRunningAnimations, isFalse);
        final before = _stripePhase(tester);
        await tester.pump(_frame);
        expect(_stripePhase(tester), before);
      });

      testWidgets('a negative cycle stops a debug build', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(value: 0.3, cycle: const Duration(milliseconds: -1)),
          ),
        );
        expect(tester.takeException(), isA<AssertionError>());
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('takes a new cycle length from the theme mid-run', (
      tester,
    ) async {
      await tester.pumpWidget(_slowHost(_cycle, _widget(value: 0.5)));
      await tester.pump();
      await tester.pump(_tick);
      expect(_stripePhase(tester), closeTo(0.25, 0.02));
      await tester.pumpWidget(
        _slowHost(const Duration(milliseconds: 2000), _widget(value: 0.5)),
      );
      await tester.pump(_cycle);
      // At the old length the stripes would have wrapped; at 2 s they are
      // 0.45 through.
      expect(_stripePhase(tester), closeTo(0.45, 0.05));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('reduced motion: with a value the stripes stay drawn and '
        'run no ticker, from the start', (tester) async {
      await tester.pumpWidget(_reducedHost(_widget(value: 0.3), reduced: true));
      expect(tester.hasRunningAnimations, isFalse);
      final before = _stripePhase(tester);
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      await tester.pump(_frame);
      expect(_stripePhase(tester), before);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: with no value the stripes stay drawn across '
        'the whole bar and run no ticker', (tester) async {
      await tester.pumpWidget(_reducedHost(_widget(), reduced: true));
      expect(tester.hasRunningAnimations, isFalse);
      expect(_stripeFraction(tester), 1);
      expect(tester.widget<LinearProgressIndicator>(_indicator).value, 1);
    });

    testWidgets('reduced motion: turned on mid-run it stops the stripes and '
        'off again they move on', (tester) async {
      await tester.pumpWidget(
        _reducedHost(_widget(value: 0.4), reduced: false),
      );
      await tester.pump(_tick);
      expect(tester.hasRunningAnimations, isTrue);
      expect(await _stripesMove(tester), isTrue);
      await tester.pumpWidget(_reducedHost(_widget(value: 0.4), reduced: true));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      final stopped = _stripePhase(tester);
      await tester.pump(_frame);
      expect(_stripePhase(tester), stopped);
      expect(_fraction(tester), closeTo(0.4, 0.001));
      await tester.pumpWidget(
        _reducedHost(_widget(value: 0.4), reduced: false),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue);
      expect(await _stripesMove(tester), isTrue);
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
          child: _defaultThemeHost(
            _widget(value: 0.3, size: WidgetSize.small, colored: true),
          ),
        ),
      );
      final bands = _bands(tester);
      expect(bands, hasLength(2));
      expect(bands.first.$1.width, _barWidth);
      expect(bands.last.$1.width, closeTo(_barWidth * 0.3, 0.01));
      expect(
        bands.first.$2,
        isSameColorAs(light.color.background.control.progress),
      );
      expect(bands.last.$2, isSameColorAs(light.color.background.color.blue));
      expect(
        tester.getSize(_indicator).height,
        StratumProgressBarMetrics.of(WidgetSize.small).thickness,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    for (final (size, thickness, _) in _steps) {
      testWidgets('draw the Figma bar: a ${size.name} bar is $thickness px '
          'thick, and its stripes span that height', (tester) async {
        await tester.pumpWidget(
          _reducedHost(_widget(size: size, value: 0.3), reduced: true),
        );
        expect(tester.getSize(_indicator).height, thickness);
        final clip = _stripes(tester)!.clip;
        expect(clip.top, 0);
        expect(clip.height, thickness);
      });
    }

    testWidgets('draw the Figma bar: the track corner radius follows the size '
        'step', (tester) async {
      for (final (size, _, radius) in _steps) {
        await tester.pumpWidget(
          _reducedHost(_widget(size: size, value: 0.3), reduced: true),
        );
        expect(_trackRadius(tester), BorderRadius.circular(radius));
      }
    });

    testWidgets('draw the Figma bar: the stripes slant at 45 degrees, one '
        'stripe and one gap per thickness', (tester) async {
      const size = Size(200, 24);
      final alphas = await _render(tester, _stripesAt(0), size);
      int alpha(int x, int y) => alphas[y * 200 + x];
      // One period is the 24 px thickness and the first stripe of the top
      // row starts at 48 px, covering 12 px of each period.
      expect(alpha(54, 0), greaterThan(200));
      expect(alpha(66, 0), lessThan(50));
      expect(alpha(78, 0), greaterThan(200));
      // Half-way down, the stripe has moved half a period along.
      expect(alpha(65, 11), greaterThan(200));
      expect(alpha(54, 11), lessThan(50));
      // A later offset moves the stripes along by that share of a period.
      final moved = await _render(tester, _stripesAt(0.5), size);
      expect(moved[66], greaterThan(200));
      expect(moved[54], lessThan(50));
    });

    testWidgets('draw the Figma bar: right-to-left text mirrors the stripes '
        'and draws none past the filled length', (tester) async {
      const size = Size(200, 24);
      final alphas = await _render(
        tester,
        _stripesAt(0, extent: 0.5, direction: TextDirection.rtl),
        size,
      );
      int alpha(int x, int y) => alphas[y * 200 + x];
      expect(alpha(199 - 54, 0), greaterThan(200));
      expect(alpha(199 - 66, 0), lessThan(50));
      expect(alpha(199 - 65, 11), greaterThan(200));
      expect(alpha(40, 0), 0);
    });

    testWidgets('draw the Figma bar: right-to-left stripes at a later offset '
        'mirror the left-to-right ones', (tester) async {
      const size = Size(200, 24);
      for (final phase in [0.3, 0.5, 1.0]) {
        final ltr = await _render(tester, _stripesAt(phase), size);
        final rtl = await _render(
          tester,
          _stripesAt(phase, direction: TextDirection.rtl),
          size,
        );
        for (final y in [0, 11, 23]) {
          for (var x = 0; x < 200; x++) {
            expect(
              rtl[y * 200 + x],
              closeTo(ltr[y * 200 + 199 - x], 2),
              reason: 'phase $phase at ($x, $y)',
            );
          }
        }
      }
    });

    testWidgets('draws the same stripes from one painter at a later offset as '
        'from a new painter, with its shader reused', (tester) async {
      const size = Size(200, 24);
      final controller = AnimationController(vsync: tester);
      addTearDown(controller.dispose);
      final reused = StripesPainter(controller, 1, const Color(0xFF000000));
      final alphas = <List<int>>[];
      for (final phase in [0.0, 0.5, 0.25]) {
        controller.value = phase;
        alphas.add(await _render(tester, reused, size));
        expect(alphas.last, await _render(tester, _stripesAt(phase), size));
      }
      expect(alphas[0], isNot(alphas[1]));
    });

    testWidgets('keeps one stripe shader cache while the fill value moves', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.2)));
      final first = _painter(tester);
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.6)));
      await tester.pump(_tick);
      final second = _painter(tester);

      expect(second, isNot(same(first)));
      expect(second.cache, same(first.cache));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    test('builds the stripe shader again only when its size, color, or '
        'direction changes', () {
      final cache = StripesShaderCache();
      const black = Color(0xFF000000);
      final shader = cache.paintFor(24, 200, black, rtl: false).shader;

      expect(cache.paintFor(24, 200, black, rtl: false).shader, same(shader));
      expect(
        cache.paintFor(24, 200, const Color(0xFFFFFFFF), rtl: false).shader,
        isNot(same(shader)),
      );
      expect(
        cache.paintFor(24, 200, black, rtl: true).shader,
        isNot(same(shader)),
      );
    });

    testWidgets('paints the stripes in a layer of their own so the label and '
        'helper text stay out of their repaint', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(value: 0.3, label: _label, helperText: 'Ahead of playback'),
        ),
      );
      final boundary = find
          .ancestor(of: _stripesPaint, matching: find.byType(RepaintBoundary))
          .first;
      expect(
        tester.widget<RepaintBoundary>(boundary).child,
        tester.widget<CustomPaint>(_stripesPaint),
      );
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
              value: 0.3,
              metrics: medium.copyWith(thickness: 12),
            ),
          ),
        );
        expect(tester.getSize(_indicator).height, 12);
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: WidgetSize.medium, value: 0.3)),
        );
        expect(tester.getSize(_indicator).height, medium.thickness);
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('a custom height wins over metrics', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              size: WidgetSize.medium,
              value: 0.3,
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
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.3)));
      final size = light.defaultWidgetSize.valueForWindow(
        () => WindowSize.mobile,
      );
      expect(
        tester.getSize(_indicator).height,
        StratumProgressBarMetrics.of(size).thickness,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('draws the plain bar as the progress track under stripes in '
        'the same token and the colored bar in blue under white stripes at 30 '
        'percent', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.3)));
      final progress = light.color.background.control.progress;
      expect(_bands(tester), hasLength(2));
      expect(_track(tester).$2, isSameColorAs(progress));
      expect(_fillColor(tester).a, 0);
      expect(_stripes(tester)!.color, isSameColorAs(progress));
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3, colored: true)),
      );
      expect(
        _fillColor(tester),
        isSameColorAs(light.color.background.color.blue),
      );
      expect(_stripes(tester)!.color, isSameColorAs(stripeColor));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('shows the label above the bar and the helper text under it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(value: 0.3, label: _label, helperText: 'Ahead of playback'),
        ),
      );
      final bar = tester.getRect(_indicator);
      expect(
        tester.getBottomLeft(find.text(_label)).dy,
        lessThanOrEqualTo(bar.top),
      );
      expect(
        tester.getTopLeft(find.text('Ahead of playback')).dy,
        greaterThanOrEqualTo(bar.bottom),
      );
      expect(_textColor(tester, _label), light.color.text.defaults.primary);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('shows no text with no label shown and no helper text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3, showLabel: false)),
      );
      expect(find.byType(Text), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('hides its label by default and shows it with showLabel', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(const StratumBufferingBar(value: 0.3, label: _label)),
      );
      expect(find.text(_label), findsNothing);
      await tester.pumpWidget(
        _defaultThemeHost(
          const StratumBufferingBar(value: 0.3, label: _label, showLabel: true),
        ),
      );
      expect(find.text(_label), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('an empty text prop asserts in debug builds', (tester) async {
      <String, Widget Function()>{
        'StratumBufferingBar.label': () => StratumBufferingBar(label: ''),
        'StratumBufferingBar.helperText': () =>
            StratumBufferingBar(helperText: ''),
        'StratumBufferingBar.errorMessage': () =>
            StratumBufferingBar(errorMessage: ''),
        'StratumBufferingBar.successMessage': () =>
            StratumBufferingBar(successMessage: ''),
      }.forEach((prop, build) {
        expect(build, throwsAssertionNaming(prop));
      });
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3, colored: true)),
      );
      final lightFill = _fillColor(tester);
      final lightStripes = _stripes(tester)!.color;
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(value: 0.3, colored: true),
          mode: ThemeMode.dark,
        ),
      );
      expect(_fillColor(tester), isNot(lightFill));
      expect(_stripes(tester)!.color, isNot(lightStripes));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('follows the themeMode it is given', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(value: 0.3, colored: true, themeMode: ThemeMode.dark),
        ),
      );
      expect(
        _fillColor(tester),
        isSameColorAs(defaultThemeSet.dark!.color.background.color.blue),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('StratumBufferingBar accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled targets pass '
        'in the dark theme', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _defaultThemeHost(
            _widget(value: 0.3, label: _label, helperText: 'Ahead of playback'),
            mode: ThemeMode.dark,
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('text scale: twice the text size wraps the label and helper '
        'text and keeps the thickness step', (tester) async {
      const long = 'Loading the next chapter of the episode';
      const helper = 'This takes a few seconds on a slow connection';
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: _defaultThemeHost(
          _widget(
            size: WidgetSize.medium,
            value: 0.3,
            label: long,
            helperText: helper,
          ),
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
    });

    testWidgets('screen reader: reads as a progress bar with its label and '
        'percent', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _reducedHost(
          _widget(value: 0.3, label: _label, helperText: 'Ahead of playback'),
          reduced: true,
        ),
      );
      final node = _barNode(tester, _label);
      final data = node.getSemanticsData();
      expect(data.label, _label);
      expect(data.role, SemanticsRole.progressBar);
      expect(data.value, '30%');
      expect(data.hint, 'Ahead of playback');
      expect(node.childrenCount, 0);
      handle.dispose();
    });

    testWidgets('screen reader: reads the built-in loading label with no '
        'label, in English and Thai', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3), locale: const Locale('en')),
      );
      expect(_barNode(tester, 'Loading').getSemanticsData().label, 'Loading');
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3), locale: const Locale('th')),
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
        _defaultThemeHost(
          _widget(value: 0.3, label: _label),
          locale: const Locale('th'),
        ),
      );
      expect(_barNode(tester, _label).getSemanticsData().label, _label);
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets('screen reader: reads the rounded and clamped percent, and '
        'none without a value', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (value, percent) in [
        (0.666, '67%'),
        (3.0, '100%'),
        (-1.0, '0%'),
        (null, ''),
        (double.nan, ''),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(value: value, label: _label)),
        );
        expect(
          _barNode(tester, _label).getSemanticsData().value,
          percent,
          reason: 'value: $value',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
      handle.dispose();
    });

    testWidgets('screen reader: announces nothing new when the value moves '
        'and reads the new percent on request', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announceRecorder(tester);
      Widget host(double value) =>
          _defaultThemeHost(_widget(value: value, label: _label));
      await tester.pumpWidget(host(0.3));
      await tester.pump();
      expect(announced, [_label]);
      await tester.pumpWidget(host(0.8));
      await tester.pump(_fillDuration * 2);
      expect(announced, [_label]);
      expect(_barNode(tester, _label).getSemanticsData().value, '80%');
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets('screen reader: the outcome reads as its message with no '
        'progress role or percent, and the bar node returns with none', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          value: 0.4,
          label: _label,
          feedbackState: outcome,
          errorMessage: 'No network',
        ),
        locale: const Locale('en'),
      );
      await tester.pumpWidget(host(error));
      final node = _barNode(tester, 'No network');
      expect(node.getSemanticsData().role, isNot(SemanticsRole.progressBar));
      expect(node.getSemanticsData().value, isEmpty);
      expect(node.childrenCount, 0);
      expect(find.bySemanticsLabel(_label), findsNothing);
      await tester.pumpWidget(host(success));
      expect(_barNode(tester, 'Done').getSemanticsData().value, isEmpty);
      await tester.pumpWidget(host(null));
      await tester.pump(_fillDuration * 2);
      final bar = _barNode(tester, _label).getSemanticsData();
      expect(bar.role, SemanticsRole.progressBar);
      expect(bar.value, '40%');
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in each dark theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: _defaultThemeHost(
                _widget(
                  value: 0.3,
                  label: _label,
                  helperText: 'Ahead of playback',
                ),
                mode: ThemeMode.dark,
                highContrast: highContrast,
              ),
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: label contrast passes in each light theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: _defaultThemeHost(
                _widget(value: 0.3, label: _label),
                highContrast: highContrast,
              ),
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: helper text contrast passes in each light '
      'theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: _defaultThemeHost(
                _widget(value: 0.3, helperText: 'Ahead of playback'),
                highContrast: highContrast,
              ),
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
      // WORKAROUND: Figma text/default/secondary is 4.00:1 on the page background; remove when Figma raises it
      skip: true,
    );

    testWidgets(
      'contrast in every theme: the plain fill, the colored fill, and the '
      'outcome fills meet 3:1 against the page',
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
          final plain = Color.alphaBlend(fills.control.progress, page);
          expect(_contrast(plain, page), greaterThanOrEqualTo(3));
          expect(_contrast(fills.color.blue, page), greaterThanOrEqualTo(3));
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
      // WORKAROUND: Figma's plain fill and track are
      // background.control.progress (black at 4%, 1.1:1 on the page) and its
      // outcome fills are
      // background.color.negative (3.8:1 in light) and
      // background.color.positive (2.2:1 in light), kept as drawn by the
      // Owner's ruling, under the 3:1 non-text line; remove when those
      // tokens reach 3:1 or the ruling changes.
      skip: true,
    );

    testWidgets('color-only meaning: the fill length, its stripes, and its '
        'percent value show the progress under high contrast', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _defaultThemeHost(
            _widget(value: 0.3, label: _label),
            highContrast: true,
          ),
        ),
      );
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      expect(_barNode(tester, _label).getSemanticsData().value, '30%');
      handle.dispose();
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a value change '
          'jumps with no movement and the stripes stop', (tester) async {
        Widget host(double value) => MediaQuery(
          data: MediaQueryData(disableAnimations: app, reduceMotion: platform),
          child: _defaultThemeHost(_widget(value: value)),
        );
        await tester.pumpWidget(host(0.2));
        await tester.pumpWidget(host(0.6));
        await tester.pump();
        expect(_fraction(tester), closeTo(0.6, 0.001));
        expect(_stripeFraction(tester), closeTo(0.6, 0.001));
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('reduced motion: the outcome fill shows at once with no '
        'movement', (tester) async {
      await tester.pumpWidget(_reducedHost(_widget(value: 0.3), reduced: true));
      await tester.pumpWidget(
        _reducedHost(_widget(value: 0.3, feedbackState: error), reduced: true),
      );
      await tester.pump();
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('fills the whole bar in the error color when no value is '
        'known', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(feedbackState: error)));
      await tester.pump(_fillDuration * 2);
      expect(_fraction(tester), 1);
      expect(_stripeFraction(tester), 1);
    });
  });

  group('StratumBufferingBar announcement', () {
    testWidgets('announces its label once when it shows', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3, label: _label)),
      );
      await tester.pump();
      await tester.pump(_frame);
      expect(announced, [_label]);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('announces the built-in loading label once in English and '
        'Thai', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3), locale: const Locale('en')),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3), locale: const Locale('th')),
      );
      await tester.pump();
      expect(announced, ['Loading', 'กำลังโหลด']);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('announces nothing more when 30 value changes come in 30 '
        'frames, and ends on the last value', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(double value) =>
          _defaultThemeHost(_widget(value: value, label: _label));
      await tester.pumpWidget(host(0.1));
      await tester.pump();
      for (var step = 1; step <= 30; step++) {
        await tester.pumpWidget(host(0.1 + step * 0.03));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(_fillDuration * 2);
      expect(announced, [_label]);
      expect(_fraction(tester), closeTo(1, 0.001));
      expect(_stripeFraction(tester), closeTo(1, 0.001));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('announces nothing when its label or size changes', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3, label: _label)),
      );
      await tester.pump();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(value: 0.3, label: 'Saving', size: WidgetSize.large),
        ),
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
          child: _defaultThemeHost(_widget(value: 0.3, label: _label)),
        ),
      );
      await tester.pump(_frame);
      expect(announced, isEmpty);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('announces nothing when it leaves before its first frame '
        'ends', (tester) async {
      final announced = _announceRecorder(tester);
      // Registered before the bar's own callback, so it runs first and
      // unmounts the bar.
      tester.binding.addPostFrameCallback((_) {
        tester.binding.attachRootWidget(
          tester.binding.wrapWithDefaultView(const SizedBox.shrink()),
        );
        tester.binding.drawFrame();
      });
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.3, label: _label)),
      );
      await tester.pump();
      expect(_subject, findsNothing);
      expect(announced, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumBufferingBar outcome', () {
    test('StratumBufferingBar asserts on info and warning feedback states', () {
      for (final state in [FeedbackState.info, FeedbackState.warning]) {
        expect(() => _widget(feedbackState: state), throwsAssertionError);
      }
    });

    testWidgets('draws its progress, with no glyph or message, with no '
        'feedback state', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            value: 0.3,
            errorMessage: 'Buffering failed',
            successMessage: 'Buffered',
          ),
        ),
      );
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(find.text('Buffering failed'), findsNothing);
      expect(find.text('Buffered'), findsNothing);
      expect(_glyph(PhosphorIconsFill.warning), findsNothing);
      expect(_glyph(PhosphorIconsRegular.check), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('shows the error fill at its value with its stripes still, the '
        'message under the bar, and the warning glyph', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            value: 0.3,
            feedbackState: error,
            errorMessage: 'Buffering failed',
          ),
        ),
      );
      await tester.pump(_fillDuration * 2);
      expect(tester.hasRunningAnimations, isFalse);
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(
        _fillColor(tester),
        isSameColorAs(light.color.background.color.negative),
      );
      expect(_stripeFraction(tester), closeTo(0.3, 0.001));
      expect(_stripes(tester)!.color, isSameColorAs(stripeColor));
      final still = _stripePhase(tester);
      await tester.pump(_frame);
      expect(_stripePhase(tester), still);
      expect(find.text('Buffering failed'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Buffering failed')).dy,
        greaterThanOrEqualTo(tester.getRect(_indicator).bottom),
      );
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      expect(_glyph(PhosphorIconsRegular.check), findsNothing);
      expect(
        _textColor(tester, 'Buffering failed'),
        light.color.text.color.negative,
      );
      expect(
        tester.widget<Icon>(_glyph(PhosphorIconsFill.warning)).color,
        light.color.text.color.negative,
      );
    });

    testWidgets('shows the success fill with no stripes, the message under '
        'the bar, and the check glyph', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            value: 0.3,
            feedbackState: success,
            successMessage: 'Buffered',
          ),
        ),
      );
      await tester.pump(_fillDuration * 2);
      expect(tester.hasRunningAnimations, isFalse);
      expect(_fraction(tester), 1);
      expect(
        _fillColor(tester),
        isSameColorAs(light.color.background.color.positive),
      );
      expect(_stripes(tester), isNull);
      expect(find.text('Buffered'), findsOneWidget);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
      expect(_glyph(PhosphorIconsFill.warning), findsNothing);
      expect(_textColor(tester, 'Buffered'), light.color.text.color.positive);
    });

    testWidgets('shows only the glyph when the caller hides the error text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            feedbackState: error,
            errorMessage: 'Buffering failed',
            showErrorText: false,
          ),
        ),
      );
      await tester.pump(_fillDuration * 2);
      expect(find.text('Buffering failed'), findsNothing);
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
    });

    testWidgets('shows only the glyph when the caller hides the success '
        'text', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            feedbackState: success,
            successMessage: 'Buffered',
            showSuccessText: false,
          ),
        ),
      );
      await tester.pump(_fillDuration * 2);
      expect(find.text('Buffered'), findsNothing);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
    });

    testWidgets('keeps the helper text under the bar beside the outcome', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            feedbackState: error,
            errorMessage: 'Buffering failed',
            helperText: 'Try again',
          ),
        ),
      );
      await tester.pump(_fillDuration * 2);
      expect(
        tester.getTopLeft(find.text('Try again')).dy,
        greaterThan(tester.getTopLeft(find.text('Buffering failed')).dy),
      );
    });

    testWidgets('wraps a message longer than the bar under the bar', (
      tester,
    ) async {
      const long = 'Buffering failed because the network dropped twice';
      Widget host(double width) => _defaultThemeHost(
        _widget(feedbackState: error, errorMessage: long),
        width: width,
      );
      await tester.pumpWidget(host(600));
      await tester.pump(_fillDuration * 2);
      final single = tester.getSize(find.text(long)).height;
      await tester.pumpWidget(host(120));
      await tester.pump(_fillDuration * 2);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.text(long)).height, greaterThan(single));
      expect(tester.getSize(find.text(long)).width, lessThanOrEqualTo(120));
    });

    testWidgets('moves the fill to the whole bar over the theme motion when '
        'the outcome turns', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.2)));
      await tester.pumpWidget(
        _defaultThemeHost(_widget(value: 0.2, feedbackState: success)),
      );
      await tester.pump(_fillDuration * 0.25);
      expect(_fraction(tester), closeTo(0.2 + 0.8 * 0.1464, 0.02));
      await tester.pump(_fillDuration);
      expect(_fraction(tester), 1);
    });

    testWidgets('stops its stripes when the outcome turns and moves them on '
        'when it goes back to none', (tester) async {
      Widget host(FeedbackState? outcome) =>
          _defaultThemeHost(_widget(value: 0.3, feedbackState: outcome));
      await tester.pumpWidget(host(null));
      expect(await _stripesMove(tester), isTrue);
      await tester.pumpWidget(host(error));
      await tester.pump(_fillDuration * 2);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(host(null));
      await tester.pump(_fillDuration * 2);
      expect(_fraction(tester), closeTo(0.3, 0.001));
      expect(_stripes(tester), isNotNull);
      expect(tester.hasRunningAnimations, isTrue);
      expect(await _stripesMove(tester), isTrue);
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
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: _defaultThemeHost(
                _widget(
                  label: _label,
                  feedbackState: outcome,
                  errorMessage: 'Buffering failed',
                  successMessage: 'Buffered',
                ),
                mode: mode,
              ),
            ),
          );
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
          _widget(feedbackState: error, errorMessage: 'Buffering failed'),
          highContrast: true,
        ),
      );
      await tester.pump(_fillDuration * 2);
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      expect(find.text('Buffering failed'), findsOneWidget);
    });

    testWidgets('color-only meaning: the success glyph and message show beside '
        'the outcome color under high contrast', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(feedbackState: success, successMessage: 'Buffered'),
          highContrast: true,
        ),
      );
      await tester.pump(_fillDuration * 2);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
      expect(find.text('Buffered'), findsOneWidget);
    });

    testWidgets('text scale: twice the text size grows the glyph with the '
        'message', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _defaultThemeHost(
          _widget(feedbackState: error, errorMessage: 'Buffering failed'),
        ),
      );
      await tester.pumpWidget(host(1));
      await tester.pump(_fillDuration * 2);
      final plain = tester.getSize(_glyph(PhosphorIconsFill.warning)).height;
      await tester.pumpWidget(host(2));
      await tester.pump(_fillDuration * 2);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_glyph(PhosphorIconsFill.warning)).height,
        greaterThan(plain),
      );
    });

    testWidgets('announces the outcome message, not the loading label, when '
        'it shows with an outcome', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            label: _label,
            feedbackState: success,
            successMessage: 'Buffered',
          ),
        ),
      );
      await tester.pump();
      expect(announced, ['Buffered']);
    });

    testWidgets('announces the error message once when the outcome turns to '
        'error, even when its text is hidden', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          value: 0.3,
          label: _label,
          errorMessage: 'Buffering failed',
          showErrorText: false,
          feedbackState: outcome,
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pump();
      await tester.pumpWidget(host(error));
      await tester.pump(_frame);
      expect(announced, [_label, 'Buffering failed']);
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
              _widget(value: 0.3, label: _label, feedbackState: outcome),
              locale: locale,
            ),
          );
          await tester.pump();
        }
        expect(announced.skip(1), [done, failed]);
      }
    });

    testWidgets('announces the built-in label for no message', (tester) async {
      final announced = _announceRecorder(tester);
      for (final outcome in [null, success]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(value: 0.3, feedbackState: outcome),
            locale: const Locale('en'),
          ),
        );
        await tester.pump();
      }
      expect(announced, ['Loading', 'Done']);
      expect(find.text(''), findsNothing);
    });

    testWidgets('announces three outcome changes in a row once each', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      Future<void> show(FeedbackState? outcome) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              value: 0.3,
              label: _label,
              feedbackState: outcome,
              successMessage: 'Buffered',
              errorMessage: 'Buffering failed',
            ),
          ),
        );
        await tester.pump(_frame);
      }

      await show(null);
      await show(error);
      await show(success);
      await show(error);
      expect(announced, [
        _label,
        'Buffering failed',
        'Buffered',
        'Buffering failed',
      ]);
    });

    testWidgets(
      'announces the loading start again when the feedback state returns '
      'to null, and nothing when it stays the same',
      (tester) async {
        final announced = _announceRecorder(tester);
        Widget host(FeedbackState? outcome, {String? message}) =>
            _defaultThemeHost(
              _widget(
                value: 0.3,
                label: _label,
                feedbackState: outcome,
                successMessage: message,
              ),
            );
        await tester.pumpWidget(host(null));
        await tester.pump();
        await tester.pumpWidget(host(success));
        await tester.pump();
        await tester.pumpWidget(host(success, message: 'Buffered'));
        await tester.pumpWidget(host(null));
        await tester.pump(_frame);
        expect(announced, [_label, 'Done', _label]);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('announces nothing for an outcome while its subtree is '
        'offstage', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(FeedbackState? outcome) => TickerMode(
        enabled: false,
        child: _defaultThemeHost(
          _widget(value: 0.3, label: _label, feedbackState: outcome),
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pump();
      await tester.pumpWidget(host(error));
      await tester.pump(_frame);
      expect(announced, isEmpty);
    });
  });
}
