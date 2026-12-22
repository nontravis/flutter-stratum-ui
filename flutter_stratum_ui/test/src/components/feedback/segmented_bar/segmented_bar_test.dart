import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _frame = Duration(milliseconds: 500);

const _label = 'Uploading';

const _barWidth = 300.0;

Finder get _subject => find.byType(StratumSegmentedBar);

/// The boxes of the bar, one per segment, in layout order.
Finder get _segments => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is ContainerLayout && widget.style?.height != null,
  ),
);

Widget _widget({
  WidgetSize? size,
  int segmentCount = 6,
  int? completedCount,
  String? label,
  bool showLabel = true,
  String? helperText,
  String? errorMessage,
  String? successMessage,
  bool showErrorText = true,
  bool showSuccessText = true,
  bool colored = false,
  ThemeMode? themeMode,
  String Function(int completed, int total)? progressCountLabel,
  FeedbackState? feedbackState,
  StratumProgressBarMetrics? metrics,
  double? customHeight,
}) => StratumSegmentedBar(
  size: size,
  metrics: metrics,
  customHeight: customHeight,
  segmentCount: segmentCount,
  completedCount: completedCount,
  label: label,
  showLabel: showLabel,
  helperText: helperText,
  errorMessage: errorMessage,
  successMessage: successMessage,
  showErrorText: showErrorText,
  showSuccessText: showSuccessText,
  colored: colored,
  themeMode: themeMode,
  progressCountLabel: progressCountLabel,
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

/// The color the segment at [index] paints now.
Color _paintedColor(WidgetTester tester, int index) {
  Color? painted;
  try {
    expect(
      _segments.at(index),
      paints..something((method, arguments) {
        if (painted != null) return false;
        if (method != #drawRRect &&
            method != #drawRect &&
            method != #drawPath) {
          return false;
        }
        painted = (arguments[1] as Paint).color;
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return painted!;
}

/// The colors of every segment, in layout order.
List<Color> _colors(WidgetTester tester) => [
  for (var i = 0; i < _segments.evaluate().length; i++)
    _paintedColor(tester, i),
];

/// How many segments paint [fill], from the first.
int _filled(WidgetTester tester, Color fill) {
  final colors = _colors(tester);
  final filled = colors.where((color) => _same(color, fill)).length;
  final firstTrack = colors.indexWhere((color) => !_same(color, fill));
  expect(
    firstTrack == -1 || firstTrack == filled,
    isTrue,
    reason: 'the filled segments come first',
  );
  return filled;
}

bool _same(Color a, Color b) =>
    (a.a - b.a).abs() < 0.005 &&
    (a.r - b.r).abs() < 0.005 &&
    (a.g - b.g).abs() < 0.005 &&
    (a.b - b.b).abs() < 0.005;

/// The corner radius the segment at [index] carries.
BorderRadiusGeometry? _radius(WidgetTester tester, int index) =>
    tester.widget<ContainerLayout>(_segments.at(index)).style?.borderRadius;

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

/// The semantics node a screen reader reads a label starting with [label]
/// from.
SemanticsNode _barNode(WidgetTester tester, String label) => tester
    .getSemantics(find.bySemanticsLabel(RegExp('^${RegExp.escape(label)}')));

Duration get _fillDuration => defaultThemeSet.light.animation.normal.duration!;

Widget _reducedHost(Widget bar, {required bool reduced}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: _defaultThemeHost(bar),
);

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
  final inverse = light.color.background.defaults.normalInverse;
  final track = light.color.background.control.progress;

  group('StratumSegmentedBar', () {
    testWidgets('fills 2 whole segments of 6 and leaves 4 as track', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 2)));
      expect(_segments, findsNWidgets(6));
      expect(_filled(tester, inverse), 2);
      expect(_same(_paintedColor(tester, 2), track), isTrue);
    });

    testWidgets('draws 6 segments when no segment count is given', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(const StratumSegmentedBar(completedCount: 1)),
      );
      expect(_segments, findsNWidgets(6));
    });

    for (final count in [1, 3, 10]) {
      testWidgets('draws $count segments of equal width across the bar', (
        tester,
      ) async {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(segmentCount: count, completedCount: 0)),
        );
        expect(_segments, findsNWidgets(count));
        final widths = [
          for (var i = 0; i < count; i++) tester.getSize(_segments.at(i)).width,
        ];
        expect(
          widths.every((width) => (width - widths.first).abs() < 0.01),
          isTrue,
        );
        final span =
            tester.getRect(_segments.at(count - 1)).right -
            tester.getRect(_segments.at(0)).left;
        expect(span, closeTo(_barWidth, 0.01));
      });
    }

    for (final completed in [null, 0, -1, -40]) {
      testWidgets('fills no segment for a completed count of $completed', (
        tester,
      ) async {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(completedCount: completed)),
        );
        expect(_filled(tester, inverse), 0);
      });
    }

    for (final completed in [6, 7, 100]) {
      testWidgets('fills every segment for a completed count of $completed', (
        tester,
      ) async {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(completedCount: completed)),
        );
        expect(_filled(tester, inverse), 6);
      });
    }

    testWidgets('fills from the right side under right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getRect(_segments.at(0)).left,
        greaterThan(tester.getRect(_segments.at(5)).left),
      );
      expect(_filled(tester, inverse), 2);
    });

    testWidgets('moves a segment color to the new count over the theme motion '
        'on the sine curve', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 1)));
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 2)));
      await tester.pump(_fillDuration * 0.25);
      final progress = Curves.easeInOutSine.transform(0.25);
      final expected = Color.lerp(track, inverse, progress)!;
      expect(_same(_paintedColor(tester, 1), expected), isTrue);
      await tester.pumpAndSettle();
      expect(_filled(tester, inverse), 2);
    });

    testWidgets('moves nothing of the first segments when the count rises', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 1)));
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 3)));
      await tester.pump(_fillDuration * 0.5);
      expect(_same(_paintedColor(tester, 0), inverse), isTrue);
    });

    for (final (size, thickness, radius) in _steps) {
      testWidgets('draw the Figma bar: a ${size.name} bar is $thickness px '
          'thick with a corner radius of $radius', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: size, completedCount: 2)),
        );
        for (var i = 0; i < 6; i++) {
          expect(tester.getSize(_segments.at(i)).height, thickness);
          expect(_radius(tester, i), BorderRadius.circular(radius));
        }
      });
    }

    testWidgets('draw the Figma bar: the segments sit one 5xs step apart', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 2)));
      for (var i = 0; i < 5; i++) {
        expect(
          tester.getRect(_segments.at(i + 1)).left -
              tester.getRect(_segments.at(i)).right,
          closeTo(StratumTheme.of(tester.element(_subject)).space.xs5, 0.001),
        );
      }
    });

    for (final MapEntry(key: step, value: token) in {
      WidgetSize.medium: 'xs',
      WidgetSize.large: 'sm',
    }.entries) {
      testWidgets("a ${step.name} segment takes the theme's radius.$token "
          'token', (tester) async {
        final themed = StratumThemeSet(
          light: light.copyWith(
            radius: {
              ...light.radius,
              token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
            },
          ),
        );
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: themed,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: _barWidth,
                  child: _widget(size: step, completedCount: 2),
                ),
              ),
            ),
          ),
        );
        expect(
          tester.widget<ContainerLayout>(_segments.first).style?.borderRadius,
          BorderRadius.circular(3),
        );
      });
    }

    group('metrics', () {
      final medium = StratumProgressBarMetrics.of(WidgetSize.medium);

      testWidgets('a bar given metrics draws that thickness while one with '
          'none keeps its step', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              size: WidgetSize.medium,
              completedCount: 2,
              metrics: medium.copyWith(thickness: 12),
            ),
          ),
        );
        expect(tester.getSize(_segments.first).height, 12);
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(size: WidgetSize.medium, completedCount: 2),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(_segments.first).height, medium.thickness);
      });

      testWidgets('a custom height wins over metrics', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              size: WidgetSize.medium,
              completedCount: 2,
              metrics: medium.copyWith(thickness: 12),
              customHeight: 5,
            ),
          ),
        );
        expect(tester.getSize(_segments.first).height, 5);
      });
    });

    testWidgets('takes the theme default size when no size is passed', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 2)));
      final size = light.defaultWidgetSize.valueForWindow(
        () => WindowSize.mobile,
      );
      expect(
        tester.getSize(_segments.first).height,
        StratumProgressBarMetrics.of(size).thickness,
      );
    });

    testWidgets('fills in the inverse background token, or the blue one when '
        'colored', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 2)));
      expect(_same(_paintedColor(tester, 0), inverse), isTrue);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(completedCount: 2, colored: true)),
      );
      await tester.pumpAndSettle();
      expect(
        _same(_paintedColor(tester, 0), light.color.background.color.blue),
        isTrue,
      );
    });

    testWidgets('shows the label above the bar and the helper text under it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, label: _label, helperText: 'Step 2'),
        ),
      );
      final bar = tester.getRect(_segments.first);
      expect(
        tester.getBottomLeft(find.text(_label)).dy,
        lessThanOrEqualTo(bar.top),
      );
      expect(
        tester.getTopLeft(find.text('Step 2')).dy,
        greaterThanOrEqualTo(bar.bottom),
      );
    });

    testWidgets('shows no text with no label shown and no helper text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(completedCount: 2, showLabel: false)),
      );
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('hides its label by default and shows it with showLabel', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          const StratumSegmentedBar(completedCount: 2, label: _label),
        ),
      );
      expect(find.text(_label), findsNothing);
      await tester.pumpWidget(
        _defaultThemeHost(
          const StratumSegmentedBar(
            completedCount: 2,
            label: _label,
            showLabel: true,
          ),
        ),
      );
      expect(find.text(_label), findsOneWidget);
    });

    testWidgets('an empty text prop asserts in debug builds', (tester) async {
      <String, Widget Function()>{
        'StratumSegmentedBar.label': () => StratumSegmentedBar(label: ''),
        'StratumSegmentedBar.helperText': () =>
            StratumSegmentedBar(helperText: ''),
        'StratumSegmentedBar.errorMessage': () =>
            StratumSegmentedBar(errorMessage: ''),
        'StratumSegmentedBar.successMessage': () =>
            StratumSegmentedBar(successMessage: ''),
      }.forEach((prop, build) {
        expect(build, throwsAssertionNaming(prop));
      });
    });

    testWidgets('a progressCountLabel that returns an empty text stops a '
        'debug build', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, progressCountLabel: (_, _) => ''),
        ),
      );
      expect(
        tester.takeException(),
        isAssertionNaming('StratumSegmentedBar.progressCountLabel'),
      );
    });

    testWidgets('colors the label with the primary and the helper text with '
        'the secondary text token', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, label: _label, helperText: 'Step 2'),
        ),
      );
      final text = light.color.text.defaults;
      expect(_same(_textColor(tester, _label)!, text.primary), isTrue);
      expect(_same(_textColor(tester, 'Step 2')!, text.secondary), isTrue);
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(completedCount: 2)));
      final lightFill = _paintedColor(tester, 0);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(completedCount: 2), mode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();
      expect(_same(_paintedColor(tester, 0), lightFill), isFalse);
    });

    testWidgets('follows the themeMode it is given', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, themeMode: ThemeMode.dark),
        ),
      );
      expect(
        _same(
          _paintedColor(tester, 0),
          defaultThemeSet.dark!.color.background.defaults.normalInverse,
        ),
        isTrue,
      );
    });
  });

  group('StratumSegmentedBar accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled targets pass '
        'in the dark theme', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, label: _label, helperText: 'Step 2'),
          mode: ThemeMode.dark,
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('text scale: twice the text size wraps the label and helper '
        'text and keeps the thickness step', (tester) async {
      const long = 'Uploading your photos to the shared album';
      const helper = 'This takes about a minute on a slow connection';
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _defaultThemeHost(
          _widget(
            size: WidgetSize.medium,
            completedCount: 2,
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
      expect(tester.getSize(_segments.first).height, 8);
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
        'the count of completed segments', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            completedCount: 2,
            label: _label,
            helperText: 'About a minute',
          ),
          locale: const Locale('en'),
        ),
      );
      final node = _barNode(tester, _label);
      final data = node.getSemanticsData();
      expect(tester.takeException(), isNull);
      expect(data.label, contains(_label));
      expect(data.label, contains('2 of 6'));
      expect(data.role, SemanticsRole.progressBar);
      expect(data.value, '2');
      expect(data.minValue, '0');
      expect(data.maxValue, '6');
      expect(data.hint, 'About a minute');
      expect(node.childrenCount, 0);
      handle.dispose();
    });

    testWidgets('screen reader: reads the count in English and Thai', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2),
          locale: const Locale('en'),
        ),
      );
      expect(
        _barNode(tester, 'Loading').getSemanticsData().label,
        'Loading\n2 of 6',
      );
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2),
          locale: const Locale('th'),
        ),
      );
      expect(
        _barNode(tester, 'กำลังโหลด').getSemanticsData().label,
        'กำลังโหลด\n2 จาก 6',
      );
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: the caller label wins over the built-in '
        'loading label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, label: _label),
          locale: const Locale('th'),
        ),
      );
      expect(
        _barNode(tester, _label).getSemanticsData().label,
        startsWith(_label),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the caller count label wins over the '
        'built-in one', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            completedCount: 2,
            label: _label,
            progressCountLabel: (completed, total) =>
                '$completed stages done of $total',
          ),
          locale: const Locale('en'),
        ),
      );
      final data = _barNode(tester, _label).getSemanticsData();
      expect(data.label, contains('2 stages done of 6'));
      expect(data.label, isNot(contains('2 of 6')));
      expect(data.value, '2');
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: reads the count clamped to the segment count', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (completed, read) in [
        (null, '0'),
        (-3, '0'),
        (4, '4'),
        (9, '6'),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(completedCount: completed, label: _label),
            locale: const Locale('en'),
          ),
        );
        final data = _barNode(tester, _label).getSemanticsData();
        expect(data.value, read, reason: 'completed: $completed');
        expect(data.label, contains('$read of 6'));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
      handle.dispose();
    });

    testWidgets('screen reader: announces nothing new when the count moves '
        'and reads the new count on request', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announceRecorder(tester);
      Widget host(int completed) => _defaultThemeHost(
        _widget(completedCount: completed, label: _label),
        locale: const Locale('en'),
      );
      await tester.pumpWidget(host(2));
      await tester.pump();
      expect(announced, [_label]);
      await tester.pumpWidget(host(5));
      await tester.pumpAndSettle();
      expect(announced, [_label]);
      final data = _barNode(tester, _label).getSemanticsData();
      expect(data.value, '5');
      expect(data.label, contains('5 of 6'));
      handle.dispose();
    });

    testWidgets('screen reader: the outcome reads as its message with no '
        'progress role or count, and the bar node returns with none', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          completedCount: 4,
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
      expect(node.getSemanticsData().label, 'No network');
      expect(node.childrenCount, 0);
      expect(find.bySemanticsLabel(RegExp('^$_label')), findsNothing);
      await tester.pumpWidget(host(success));
      expect(_barNode(tester, 'Done').getSemanticsData().value, isEmpty);
      await tester.pumpWidget(host(null));
      await tester.pumpAndSettle();
      final bar = _barNode(tester, _label).getSemanticsData();
      expect(bar.role, SemanticsRole.progressBar);
      expect(bar.value, '4');
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in each dark '
        'and light theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.dark, ThemeMode.light]) {
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(completedCount: 2, label: _label, helperText: 'Step 2'),
              mode: mode,
              highContrast: highContrast,
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      }
      handle.dispose();
    });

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
          final trackOnPage = Color.alphaBlend(fills.control.progress, page);
          expect(_contrast(trackOnPage, page), greaterThanOrEqualTo(3));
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

    testWidgets('color-only meaning: the filled segments and the count value '
        'show the progress under high contrast', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, label: _label),
          highContrast: true,
        ),
      );
      final contrast = defaultThemeSet.highContrastLight!;
      expect(
        _filled(tester, contrast.color.background.defaults.normalInverse),
        2,
      );
      expect(_barNode(tester, _label).getSemanticsData().value, '2');
      handle.dispose();
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a count change '
          'jumps with no movement', (tester) async {
        Widget host(int completed) => MediaQuery(
          data: MediaQueryData(disableAnimations: app, reduceMotion: platform),
          child: _defaultThemeHost(_widget(completedCount: completed)),
        );
        await tester.pumpWidget(host(1));
        await tester.pumpWidget(host(4));
        await tester.pump();
        expect(_filled(tester, inverse), 4);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('reduced motion: the outcome fill shows at once with no '
        'movement', (tester) async {
      await tester.pumpWidget(
        _reducedHost(_widget(completedCount: 2), reduced: true),
      );
      await tester.pumpWidget(
        _reducedHost(
          _widget(completedCount: 2, feedbackState: success),
          reduced: true,
        ),
      );
      await tester.pump();
      expect(_filled(tester, light.color.background.color.positive), 6);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('StratumSegmentedBar announcement', () {
    testWidgets('announces its label once when it shows', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(completedCount: 2, label: _label)),
      );
      await tester.pump();
      await tester.pump(_frame);
      expect(announced, [_label]);
    });

    testWidgets('announces the built-in loading label once in English and '
        'Thai', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2),
          locale: const Locale('en'),
        ),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2),
          locale: const Locale('th'),
        ),
      );
      await tester.pump();
      expect(announced, ['Loading', 'กำลังโหลด']);
    });

    testWidgets('announces nothing more when the count moves through every '
        'segment in 6 frames, and ends on the last count', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(int completed) =>
          _defaultThemeHost(_widget(completedCount: completed, label: _label));
      await tester.pumpWidget(host(0));
      await tester.pump();
      for (var count = 1; count <= 6; count++) {
        await tester.pumpWidget(host(count));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(announced, [_label]);
      expect(_filled(tester, inverse), 6);
    });

    testWidgets('announces nothing when its label or size changes', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(completedCount: 2, label: _label)),
      );
      await tester.pump();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 2, label: 'Saving', size: WidgetSize.large),
        ),
      );
      await tester.pump(_frame);
      expect(announced, [_label]);
    });

    testWidgets('announces nothing while its subtree is offstage', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        TickerMode(
          enabled: false,
          child: _defaultThemeHost(_widget(completedCount: 2, label: _label)),
        ),
      );
      await tester.pump(_frame);
      expect(announced, isEmpty);
    });
  });

  group('StratumSegmentedBar outcome', () {
    test('StratumSegmentedBar asserts on info and warning feedback states', () {
      for (final state in [FeedbackState.info, FeedbackState.warning]) {
        expect(() => _widget(feedbackState: state), throwsAssertionError);
      }
    });

    testWidgets('draws its progress, with no glyph or message, with no '
        'feedback state', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            completedCount: 2,
            errorMessage: 'Upload failed',
            successMessage: 'Uploaded',
          ),
        ),
      );
      expect(_filled(tester, inverse), 2);
      expect(find.text('Upload failed'), findsNothing);
      expect(find.text('Uploaded'), findsNothing);
      expect(_glyph(PhosphorIconsFill.warning), findsNothing);
      expect(_glyph(PhosphorIconsRegular.check), findsNothing);
    });

    testWidgets('shows the error fill on the completed segments and the '
        'message under the bar, with the warning glyph', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            completedCount: 3,
            feedbackState: error,
            errorMessage: 'Upload failed',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_filled(tester, light.color.background.color.negative), 3);
      expect(find.text('Upload failed'), findsOneWidget);
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      expect(
        _same(
          _textColor(tester, 'Upload failed')!,
          light.color.text.color.negative,
        ),
        isTrue,
      );
      expect(
        tester.getTopLeft(find.text('Upload failed')).dy,
        greaterThanOrEqualTo(tester.getRect(_segments.first).bottom),
      );
    });

    for (final (completed, filled) in [(null, 0), (0, 0), (9, 6)]) {
      testWidgets('shows the error fill on $filled segments for a completed '
          'count of $completed', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(completedCount: completed, feedbackState: error),
          ),
        );
        await tester.pumpAndSettle();
        expect(_filled(tester, light.color.background.color.negative), filled);
      });
    }

    testWidgets('shows the success fill on every segment with no completed '
        'count', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(feedbackState: success)),
      );
      await tester.pumpAndSettle();
      expect(_filled(tester, light.color.background.color.positive), 6);
    });

    testWidgets('shows the success fill on every segment and the message '
        'under the bar, with the check glyph', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            completedCount: 2,
            feedbackState: success,
            successMessage: 'Uploaded',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_filled(tester, light.color.background.color.positive), 6);
      expect(find.text('Uploaded'), findsOneWidget);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
      expect(
        _same(_textColor(tester, 'Uploaded')!, light.color.text.color.positive),
        isTrue,
      );
    });

    testWidgets('shows only the glyph when the caller hides the error text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            completedCount: 3,
            feedbackState: error,
            errorMessage: 'Upload failed',
            showErrorText: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Upload failed'), findsNothing);
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      expect(_filled(tester, light.color.background.color.negative), 3);
    });

    testWidgets('shows only the glyph when the caller hides the success '
        'text', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            feedbackState: success,
            successMessage: 'Uploaded',
            showSuccessText: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Uploaded'), findsNothing);
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
    });

    testWidgets('wraps a message longer than the bar under the bar', (
      tester,
    ) async {
      const long =
          'The upload failed because the connection dropped twice in a row';
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(completedCount: 3, feedbackState: error, errorMessage: long),
          width: 160,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.text(long)).width, lessThanOrEqualTo(160));
      expect(tester.getSize(find.text(long)).height, greaterThan(20));
    });

    testWidgets('returns to its progress when the outcome goes back to none', (
      tester,
    ) async {
      Widget host(FeedbackState? outcome) =>
          _defaultThemeHost(_widget(completedCount: 3, feedbackState: outcome));
      await tester.pumpWidget(host(success));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(null));
      await tester.pumpAndSettle();
      expect(_filled(tester, inverse), 3);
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
                errorMessage: 'Upload failed',
                successMessage: 'Uploaded',
              ),
              mode: mode,
            ),
          );
          await tester.pumpAndSettle();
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
          _widget(feedbackState: error, errorMessage: 'Upload failed'),
          highContrast: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(_glyph(PhosphorIconsFill.warning), findsOneWidget);
      expect(find.text('Upload failed'), findsOneWidget);
    });

    testWidgets('color-only meaning: the success glyph and message show beside '
        'the outcome color under high contrast', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(feedbackState: success, successMessage: 'Uploaded'),
          highContrast: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(_glyph(PhosphorIconsRegular.check), findsOneWidget);
      expect(find.text('Uploaded'), findsOneWidget);
    });

    testWidgets('announces the outcome message, not the loading label, when '
        'it shows with an outcome', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            label: _label,
            feedbackState: success,
            successMessage: 'Uploaded',
          ),
        ),
      );
      await tester.pump();
      expect(announced, ['Uploaded']);
    });

    testWidgets('announces the error message once when the outcome turns to '
        'error', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          completedCount: 3,
          label: _label,
          errorMessage: 'Upload failed',
          feedbackState: outcome,
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pump();
      await tester.pumpWidget(host(error));
      await tester.pump(_frame);
      expect(announced, [_label, 'Upload failed']);
    });

    testWidgets('announces the error message even when its text is hidden', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          completedCount: 3,
          label: _label,
          errorMessage: 'Upload failed',
          showErrorText: false,
          feedbackState: outcome,
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pump();
      await tester.pumpWidget(host(error));
      await tester.pump(_frame);
      expect(announced, [_label, 'Upload failed']);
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
              _widget(completedCount: 3, label: _label, feedbackState: outcome),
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
            _widget(completedCount: 3, feedbackState: outcome),
            locale: const Locale('en'),
          ),
        );
        await tester.pump();
      }
      expect(announced, ['Loading', 'Done']);
      expect(find.text(''), findsNothing);
    });

    testWidgets('announces nothing for an outcome while its subtree is '
        'offstage', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(FeedbackState? outcome) => TickerMode(
        enabled: false,
        child: _defaultThemeHost(
          _widget(completedCount: 3, label: _label, feedbackState: outcome),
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
