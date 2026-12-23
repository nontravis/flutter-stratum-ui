import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/pie_fill_painter.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/assertion_matchers.dart';
import '../fakes/fake_stratum_theme.dart';

const _frame = Duration(milliseconds: 500);

const _label = 'Saving';

Finder get _subject => find.byType(StratumSpinner);
Finder get _arc => find.byType(CircularProgressIndicator);

Widget _widget({
  WidgetSize? size,
  double? customSize,
  String? label,
  bool showLabel = true,
  bool colored = false,
  StratumSpinnerType type = StratumSpinnerType.indeterminate,
  double? value,
  ThemeMode? themeMode,
  FeedbackState? feedbackState,
  String? successMessage,
  String? errorMessage,
  StratumSpinnerMetrics? metrics,
}) => StratumSpinner(
  size: size,
  metrics: metrics,
  customSize: customSize,
  value: value,
  feedbackState: feedbackState,
  successMessage: successMessage,
  errorMessage: errorMessage,
  label: label,
  showLabel: showLabel,
  colored: colored,
  type: type,
  themeMode: themeMode,
);

/// [spinner] under the package default theme set, on the page background of
/// [mode].
Widget _defaultThemeHost(
  Widget spinner, {
  ThemeMode mode = ThemeMode.light,
  TextDirection textDirection = TextDirection.ltr,
  bool highContrast = false,
  Locale? locale,
  double? width,
  StratumThemeSet? themes,
}) {
  themes ??= defaultThemeSet;
  final theme = mode == ThemeMode.dark ? themes.dark! : themes.light;
  Widget child = Center(
    child: SizedBox(width: width, child: spinner),
  );
  if (locale != null) {
    child = Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: child,
    );
  }
  return StratumThemeApplication(
    themes: themes,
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

/// The package default theme set with its `space.4xs` and `space.5xs` tokens
/// set to [fourXs] and [fiveXs], neither of them a default value.
StratumThemeSet _spaces({double fourXs = 6, double fiveXs = 3}) =>
    StratumThemeSet(
      light: defaultThemeSet.light.copyWith(
        space: {
          ...defaultThemeSet.light.space,
          '4xs': StratumByWindowSize.all(StratumDimension.fixed(fourXs)),
          '5xs': StratumByWindowSize.all(StratumDimension.fixed(fiveXs)),
        },
      ),
    );

/// The start angle, sweep angle, color, stroke width, stroke cap, and bounds
/// of every arc the spinner draws now, in paint order.
List<List<Object>> _arcs(WidgetTester tester) {
  final arcs = <List<Object>>[];
  try {
    expect(
      _arc,
      paints..something((method, arguments) {
        if (method != #drawArc) return false;
        final paint = arguments[4] as Paint;
        arcs.add([
          arguments[1] as double,
          arguments[2] as double,
          paint.color,
          paint.strokeWidth,
          paint.strokeCap,
          arguments[0] as Rect,
        ]);
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return arcs;
}

/// The arc the spinner draws now: the last one, after any track.
List<Object> _look(WidgetTester tester) {
  final arcs = _arcs(tester).where((arc) => (arc[2] as Color).a > 0);
  expect(arcs, isNotEmpty);
  return arcs.last;
}

/// The track under a progress ring, null when the ring has none.
List<Object>? _track(WidgetTester tester) {
  final arcs = _arcs(tester).where((arc) => (arc[2] as Color).a > 0).toList();
  return arcs.length > 1 ? arcs.first : null;
}

Color _arcColor(WidgetTester tester) => _look(tester)[2] as Color;

double _sweep(WidgetTester tester) => _look(tester)[1] as double;

/// A sweep that reads as an arc: neither a dot nor a closed ring.
Matcher get _partialArc => allOf(greaterThan(1), lessThan(2 * math.pi - 1));

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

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

/// The sweep of the progress ring now, as a fraction of a full turn.
double _ringFraction(WidgetTester tester) => _sweep(tester) / (2 * math.pi);

Finder get _pie => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is PieFillPainter,
  ),
);

/// The sweep of the pie's sector now, as a fraction of a full turn; 0 when
/// the pie draws no sector, which expects the pie itself to be on screen.
double _pieFraction(WidgetTester tester) {
  expect(_pie, findsOneWidget);
  var sweep = 0.0;
  try {
    expect(
      _pie,
      paints..something((method, arguments) {
        if (method != #drawArc || arguments[3] != true) return false;
        sweep = arguments[2] as double;
        return true;
      }),
    );
  } on TestFailure {
    return 0;
  }
  return sweep / (2 * math.pi);
}

/// The widget size, spinner side, inset, stroke, pie outline, and pie
/// segment of each step of the spinner metrics, in px.
const List<(WidgetSize, double, double, double, double, double)> _steps = [
  (WidgetSize.extraTiny, 8.0, 0.0, 1.5, 1.0, 6.0),
  (WidgetSize.tiny, 16.0, 2.0, 2.0, 1.0, 8.0),
  (WidgetSize.small, 24.0, 4.0, 2.0, 1.0, 12.0),
  (WidgetSize.medium, 32.0, 4.0, 3.0, 2.0, 16.0),
  (WidgetSize.large, 48.0, 4.0, 4.0, 2.0, 32.0),
  (WidgetSize.huge, 64.0, 4.0, 4.0, 2.0, 48.0),
  (WidgetSize.extraHuge, 96.0, 4.0, 5.0, 3.0, 76.0),
];

/// The radius of every circle the pie paints now.
List<double> _pieCircleRadii(WidgetTester tester) {
  final radii = <double>[];
  try {
    expect(
      _pie,
      paints..something((method, arguments) {
        if (method == #drawCircle) radii.add(arguments[1] as double);
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return radii;
}

/// The radius and stroke width of every circle, and the bounds and sweep of
/// every sector, the pie paints now.
({List<(double, double)> circles, List<(Rect, double)> sectors}) _pieShapes(
  WidgetTester tester,
) {
  final circles = <(double, double)>[];
  final sectors = <(Rect, double)>[];
  try {
    expect(
      _pie,
      paints..something((method, arguments) {
        if (method == #drawCircle) {
          circles.add((
            arguments[1] as double,
            (arguments[2] as Paint).strokeWidth,
          ));
        } else if (method == #drawArc && arguments[3] == true) {
          sectors.add((arguments[0] as Rect, arguments[2] as double));
        }
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return (circles: circles, sectors: sectors);
}

Color _pieColor(WidgetTester tester) {
  late Color color;
  expect(
    _pie,
    paints..something((method, arguments) {
      if (method != #drawCircle) return false;
      color = (arguments[2] as Paint).color;
      return true;
    }),
  );
  return color;
}

/// The contrast ratio of [color] laid over [under], which is opaque.
double _contrast(Color color, Color under) {
  final a = Color.alphaBlend(color, under).computeLuminance();
  final b = under.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

/// The disc color the one spinner on screen paints.
Color _discColor(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find.descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.backgroundColor != null,
        ),
      ),
    )
    .style!
    .backgroundColor!;

/// The glyph color the one spinner on screen paints.
Color _glyphColor(WidgetTester tester) => tester
    .widget<Icon>(find.descendant(of: _subject, matching: find.byType(Icon)))
    .color!;

/// Shows [spinner] under each of the four themes of the default set and
/// runs [check] with that theme's page color, once it is on screen.
Future<void> _eachTheme(
  WidgetTester tester,
  Widget spinner,
  void Function(Color page) check,
) async {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final highContrast in [false, true]) {
      await tester.pumpWidget(
        _defaultThemeHost(spinner, mode: mode, highContrast: highContrast),
      );
      await tester.pump(_frame);
      final theme = StratumTheme.of(tester.element(_subject));
      check(theme.color.background.defaults.normal);
    }
  }
}

Duration get _fillDuration => defaultThemeSet.light.animation.normal.duration!;

/// [spinner] with reduced motion on or off, set through the app's
/// `disableAnimations` or, with [viaPlatform], the platform's `reduceMotion`.
Widget _reducedHost(
  Widget spinner, {
  required bool reduced,
  bool viaPlatform = false,
}) => MediaQuery(
  data: MediaQueryData(
    disableAnimations: reduced && !viaPlatform,
    reduceMotion: reduced && viaPlatform,
  ),
  child: _defaultThemeHost(spinner),
);

/// The semantics node a screen reader reads [label] from.
SemanticsNode _spinnerNode(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

void main() {
  group('StratumSpinner', () {
    testWidgets('spins the arc at the small step with its label below it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(size: WidgetSize.small, label: _label)),
      );
      expect(tester.getSize(_arc), const Size(24, 24));
      expect(find.text(_label), findsOneWidget);
      final arc = tester.getRect(_arc);
      final text = tester.getRect(find.text(_label));
      expect(text.top, greaterThanOrEqualTo(arc.bottom));
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
    });

    for (final (size, gap) in [
      (WidgetSize.extraTiny, 4.0),
      (WidgetSize.tiny, 0.0),
      (WidgetSize.small, 0.0),
      (WidgetSize.medium, 0.0),
      (WidgetSize.large, 2.0),
      (WidgetSize.extraHuge, 4.0),
    ]) {
      testWidgets('centers the label below the arc at the ${size.name} step '
          'with the step gap of $gap px', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: size, label: _label)),
        );
        final arc = tester.getRect(_arc);
        final text = tester.getRect(find.text(_label));
        expect(text.top - arc.bottom, gap);
        expect(text.center.dx, closeTo(arc.center.dx, 0.5));
      });
    }

    testWidgets('metrics with a 10 px label gap draws a 10 px gap at the '
        'large step, while a spinner with no metrics keeps its step gap', (
      tester,
    ) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
          .copyWith(labelGap: 10);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(size: WidgetSize.large, label: _label, metrics: metrics),
        ),
      );
      expect(
        tester.getRect(find.text(_label)).top - tester.getRect(_arc).bottom,
        10,
      );
      await tester.pumpWidget(
        _defaultThemeHost(_widget(size: WidgetSize.large, label: _label)),
      );
      expect(
        tester.getRect(find.text(_label)).top - tester.getRect(_arc).bottom,
        2,
      );
    });

    testWidgets('metrics with another side and a custom size draws the '
        'custom size box', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
          .copyWith(side: 70);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            size: WidgetSize.large,
            customSize: 44,
            label: _label,
            metrics: metrics,
          ),
        ),
      );
      expect(tester.getSize(_arc), const Size(44, 44));
    });

    testWidgets('metrics with another side draws that side with no custom '
        'size', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
          .copyWith(side: 70);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(size: WidgetSize.large, metrics: metrics)),
      );
      expect(tester.getSize(_arc), const Size(70, 70));
    });

    testWidgets('a success spinner with a custom size and metrics shows the '
        'bare glyph of the step the custom size picks, and the disc of a '
        'step from medium up', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.extraHuge);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            size: WidgetSize.large,
            customSize: 20,
            feedbackState: FeedbackState.positive,
            metrics: metrics,
          ),
        ),
      );
      expect(find.byType(Icon), findsOneWidget);
      expect(
        find.descendant(
          of: _subject,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ContainerLayout &&
                widget.style?.backgroundColor != null,
          ),
        ),
        findsNothing,
      );
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            size: WidgetSize.tiny,
            customSize: 44,
            feedbackState: FeedbackState.positive,
            metrics: StratumSpinnerMetrics.of(WidgetSize.tiny),
          ),
        ),
      );
      expect(_discColor(tester), isNotNull);
    });

    testWidgets('a spinner with no value and metrics with a 5 px stroke draws '
        'its arc with a 5 px stroke', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
          .copyWith(stroke: 5);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(size: WidgetSize.large, metrics: metrics)),
      );
      expect(_look(tester)[3], 5);
    });

    testWidgets('draws the label in the 12 px body style at the extra-tiny '
        'step and the 14 px body style above it', (tester) async {
      for (final (size, body) in [
        (WidgetSize.extraTiny, StratumTextStyle.body.s12),
        (WidgetSize.tiny, StratumTextStyle.body.s14),
        (WidgetSize.extraHuge, StratumTextStyle.body.s14),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: size, label: _label)),
        );
        final context = tester.element(find.text(_label));
        expect(
          tester.widget<Text>(find.text(_label)).style?.fontSize,
          body.build(context).fontSize,
          reason: size.name,
        );
      }
      await tester.pumpWidget(
        _defaultThemeHost(_widget(size: WidgetSize.extraTiny, label: _label)),
      );
      final small = tester.widget<Text>(find.text(_label)).style?.fontSize;
      await tester.pumpWidget(
        _defaultThemeHost(_widget(size: WidgetSize.tiny, label: _label)),
      );
      expect(
        tester.widget<Text>(find.text(_label)).style?.fontSize,
        greaterThan(small!),
      );
    });

    testWidgets('takes the theme default size when no size is passed', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      expect(tester.getSize(_arc), const Size(32, 32));
    });

    testWidgets('shows the arc alone by default, its label still read', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(const StratumSpinner(label: _label)),
      );
      expect(find.byType(Text), findsNothing);
      expect(_arc, findsOneWidget);
      expect(_spinnerNode(tester, _label).getSemanticsData().label, _label);
      handle.dispose();
    });

    testWidgets('shows the built-in loading label when showLabel is true, in '
        'English and Thai', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (locale, text) in [
        (const Locale('en'), 'Loading'),
        (const Locale('th'), 'กำลังโหลด'),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            const StratumSpinner(showLabel: true),
            locale: locale,
          ),
        );
        expect(find.text(text), findsOneWidget);
        expect(_spinnerNode(tester, text).getSemanticsData().label, text);
      }
      handle.dispose();
    });

    testWidgets('shows the built-in Thai label at twice the text size with no '
        'layout exception', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _defaultThemeHost(
            const StratumSpinner(size: WidgetSize.tiny, showLabel: true),
            locale: const Locale('th'),
            width: 60,
          ),
        ),
      );
      expect(find.text('กำลังโหลด'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reads the built-in loading label while hidden with no label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(const StratumSpinner(), locale: const Locale('en')),
      );
      expect(find.byType(Text), findsNothing);
      expect(
        _spinnerNode(tester, 'Loading').getSemanticsData().label,
        'Loading',
      );
      handle.dispose();
    });

    testWidgets('hides the label on screen when showLabel is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, showLabel: false)),
      );
      expect(find.text(_label), findsNothing);
      expect(_arc, findsOneWidget);
    });

    testWidgets('colors the arc with the brand icon token when colored', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(colored: true)));
      expect(
        _arcColor(tester),
        isSameColorAs(defaultThemeSet.light.color.icon.color.brand),
      );
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      expect(
        _arcColor(tester),
        isSameColorAs(defaultThemeSet.light.color.icon.defaults.tertiary),
      );
    });

    testWidgets('custom style: a foreground color paints the arc and the pie, '
        'while the side and stroke keep the theme step', (tester) async {
      const red = Color(0xFFFF0000);
      const style = WidgetStyle(foregroundColor: red);
      await tester.pumpWidget(
        _defaultThemeHost(
          const StratumSpinner(customStyle: style, showLabel: false),
        ),
      );
      expect(_arcColor(tester), isSameColorAs(red));
      expect(tester.getSize(_arc), const Size(32, 32));
      expect(_look(tester)[3], 3.0);
      await tester.pumpWidget(
        _defaultThemeHost(
          const StratumSpinner(
            type: StratumSpinnerType.pieFill,
            value: 0.5,
            customStyle: style,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_pieColor(tester), isSameColorAs(red));
      expect(tester.getSize(_pie), const Size(32, 32));
      expect(_pieShapes(tester).circles.single.$2, 2.0);
    });

    testWidgets('custom style: a foreground color set for desktop paints the '
        'arc and the pie on a desktop window and keeps the theme step', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1300, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const red = Color(0xFFFF0000);
      final style = const WidgetStyle().at(
        desktop: const WidgetStyle(foregroundColor: red),
      );
      await tester.pumpWidget(
        _defaultThemeHost(StratumSpinner(customStyle: style, showLabel: false)),
      );
      expect(_arcColor(tester), isSameColorAs(red));
      expect(tester.getSize(_arc), const Size(32, 32));
      await tester.pumpWidget(
        _defaultThemeHost(
          StratumSpinner(
            type: StratumSpinnerType.pieFill,
            value: 0.5,
            customStyle: style,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_pieColor(tester), isSameColorAs(red));
    });

    testWidgets('does not mirror the arc under right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      await tester.pump(_frame);
      final left = _look(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(label: _label),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump(_frame);
      expect(_look(tester), left);
      final transform = tester.renderObject(_arc).getTransformTo(null);
      expect(transform.getRow(0)[0], greaterThan(0));
      final arc = tester.getRect(_arc);
      expect(
        tester.getRect(find.text(_label)).top,
        greaterThanOrEqualTo(arc.bottom),
      );
    });

    testWidgets('theme look: the arc and label colors follow the theme', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      final arc = _arcColor(tester);
      final text = _textColor(tester, _label)!;
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label), mode: ThemeMode.dark),
      );
      expect(_arcColor(tester), isNot(isSameColorAs(arc)));
      expect(_textColor(tester, _label), isNot(isSameColorAs(text)));
    });

    testWidgets('colors the label with the primary text token', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      expect(
        _textColor(tester, _label),
        isSameColorAs(defaultThemeSet.light.color.text.defaults.primary),
      );
    });

    testWidgets('follows the themeMode it is given', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, themeMode: ThemeMode.dark)),
      );
      expect(
        _textColor(tester, _label),
        isSameColorAs(defaultThemeSet.dark!.color.text.defaults.primary),
      );
      expect(
        _arcColor(tester),
        isSameColorAs(defaultThemeSet.dark!.color.icon.defaults.tertiary),
      );
    });
  });

  group('StratumSpinner customSize', () {
    // The size step a custom box between two sides picks: the largest side
    // that fits it, with that step's stroke, outline, segment, and gap.
    for (final (custom, step, stroke, outline, segment, gap) in [
      (31.0, WidgetSize.small, 2.0, 1.0, 12.0, 0.0),
      (32.0, WidgetSize.medium, 3.0, 2.0, 16.0, 0.0),
      (44.0, WidgetSize.medium, 3.0, 2.0, 16.0, 0.0),
      (47.0, WidgetSize.medium, 3.0, 2.0, 16.0, 0.0),
      (48.0, WidgetSize.large, 4.0, 2.0, 32.0, 2.0),
      (60.0, WidgetSize.large, 4.0, 2.0, 32.0, 2.0),
      (63.0, WidgetSize.large, 4.0, 2.0, 32.0, 2.0),
      (64.0, WidgetSize.huge, 4.0, 2.0, 48.0, 2.0),
      (70.0, WidgetSize.huge, 4.0, 2.0, 48.0, 2.0),
      (95.0, WidgetSize.huge, 4.0, 2.0, 48.0, 2.0),
      (96.0, WidgetSize.extraHuge, 5.0, 3.0, 76.0, 4.0),
    ]) {
      for (final type in StratumSpinnerType.values) {
        testWidgets('draws a ${type.name} spinner in a $custom px box with '
            'the ${step.name} step stroke, label, and gap', (tester) async {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(
                type: type,
                value: 0.5,
                customSize: custom,
                size: WidgetSize.tiny,
                label: _label,
              ),
            ),
          );
          final isPie = type == StratumSpinnerType.pieFill;
          final box = isPie ? _pie : _arc;
          expect(tester.getSize(box), Size.square(custom));
          if (isPie) {
            final shapes = _pieShapes(tester);
            expect(shapes.circles.single.$2, outline);
            expect(shapes.sectors.single.$1.width, segment);
          } else {
            expect(_look(tester)[3], stroke);
          }
          final label = tester.widget<Text>(find.text(_label));
          expect(
            label.style?.fontSize,
            StratumTextStyle.body.s14
                .build(tester.element(find.text(_label)))
                .fontSize,
          );
          expect(
            tester.getRect(find.text(_label)).top - tester.getRect(box).bottom,
            gap,
          );
        });
      }
    }

    testWidgets('draws the pie outline across the custom box less the inset of '
        'the picked step', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.pieFill, value: 0.5, customSize: 44),
        ),
      );
      expect(_pieShapes(tester).circles, [((44 - 2 * 4 - 2) / 2, 2.0)]);
    });

    testWidgets(
      'draws the outcome disc across the custom box less the space.5xs '
      'inset',
      (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              customSize: 44,
              showLabel: false,
              feedbackState: FeedbackState.positive,
            ),
          ),
        );
        final disc = find.descendant(
          of: _subject,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ContainerLayout &&
                widget.style?.backgroundColor != null,
          ),
        );
        expect(tester.getSize(_subject), const Size.square(44));
        expect(tester.getSize(disc), const Size.square(44 - 2 * 2));
        expect(tester.widget<Icon>(find.byType(Icon)).size, 20);
      },
    );

    // The Figma set binds `space.5xs` at tiny and `space.4xs` above it, and no
    // inset at extra-tiny; the theme here holds 6 and 3, not the defaults.
    for (final (size, side, inset, stroke, outline) in [
      (WidgetSize.extraTiny, 8.0, 0.0, 1.5, 1.0),
      (WidgetSize.tiny, 16.0, 3.0, 2.0, 1.0),
      (WidgetSize.small, 24.0, 6.0, 2.0, 1.0),
      (WidgetSize.medium, 32.0, 6.0, 3.0, 2.0),
      (WidgetSize.large, 48.0, 6.0, 4.0, 2.0),
      (WidgetSize.huge, 64.0, 6.0, 4.0, 2.0),
      (WidgetSize.extraHuge, 96.0, 6.0, 5.0, 3.0),
    ]) {
      for (final type in StratumSpinnerType.values) {
        testWidgets('a ${size.name} ${type.name} spinner reads its inset from '
            'the theme space token of its step', (tester) async {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(type: type, value: 0.4, size: size, showLabel: false),
              themes: _spaces(),
            ),
          );
          switch (type) {
            case StratumSpinnerType.pieFill:
              expect(_pieShapes(tester).circles, [
                ((side - 2 * inset - outline) / 2, outline),
              ]);
            case StratumSpinnerType.progress ||
                StratumSpinnerType.indeterminate:
              expect(
                (_look(tester)[5] as Rect).width + stroke,
                side - 2 * inset,
              );
          }
        });
      }
    }

    // The outcome disc insets by `space.5xs` at every step from medium up,
    // whatever the arc inset is.
    for (final (size, side) in [
      (WidgetSize.medium, 32.0),
      (WidgetSize.large, 48.0),
      (WidgetSize.huge, 64.0),
      (WidgetSize.extraHuge, 96.0),
    ]) {
      for (final inset in <double?>[null, 12]) {
        testWidgets('the ${size.name} outcome disc insets by space.5xs with '
            'a metrics inset of $inset', (tester) async {
          await tester.pumpWidget(
            _defaultThemeHost(
              _widget(
                size: size,
                showLabel: false,
                feedbackState: FeedbackState.positive,
                metrics: inset == null
                    ? null
                    : StratumSpinnerMetrics.of(size).copyWith(inset: inset),
              ),
              themes: _spaces(),
            ),
          );
          final disc = find.descendant(
            of: _subject,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is ContainerLayout &&
                  widget.style?.backgroundColor != null,
            ),
          );
          expect(tester.getSize(disc), Size.square(side - 2 * 3));
        });
      }
    }

    testWidgets('a custom size outcome disc insets by space.5xs', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            size: WidgetSize.tiny,
            customSize: 60,
            showLabel: false,
            feedbackState: FeedbackState.negative,
            metrics: StratumSpinnerMetrics.of(WidgetSize.large)
                .copyWith(inset: 12),
          ),
          themes: _spaces(),
        ),
      );
      final disc = find.descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.backgroundColor != null,
        ),
      );
      expect(tester.getSize(disc), const Size.square(60 - 2 * 3));
    });

    testWidgets('a metrics inset replaces the ring inset of its step', (
      tester,
    ) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
          .copyWith(inset: 10);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            type: StratumSpinnerType.progress,
            value: 0.4,
            size: WidgetSize.large,
            metrics: metrics,
          ),
          themes: _spaces(),
        ),
      );
      expect((_look(tester)[5] as Rect).width + 4, 48 - 2 * 10);
    });

    for (final type in [
      StratumSpinnerType.progress,
      StratumSpinnerType.pieFill,
    ]) {
      testWidgets('a 16 px ${type.name} with a metrics inset of 12 draws '
          'without an error', (tester) async {
        final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
            .copyWith(inset: 12);
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              type: type,
              value: 0.5,
              size: WidgetSize.large,
              customSize: 16,
              showLabel: false,
              metrics: metrics,
            ),
          ),
        );
        await tester.pump(_frame);
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject), const Size.square(16));
      });
    }

    testWidgets('a 16 px pie with a metrics inset of 12 keeps its '
        'outline ring radius at or above 0', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
          .copyWith(inset: 12);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            type: StratumSpinnerType.pieFill,
            value: 0.5,
            size: WidgetSize.large,
            customSize: 16,
            showLabel: false,
            metrics: metrics,
          ),
        ),
      );
      expect(_pieCircleRadii(tester), [greaterThanOrEqualTo(0)]);
    });

    testWidgets('a 40 px outcome disc with a metrics inset of 30 draws without '
        'an error', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.large)
          .copyWith(inset: 30);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            size: WidgetSize.large,
            customSize: 40,
            showLabel: false,
            feedbackState: FeedbackState.negative,
            metrics: metrics,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), const Size.square(40));
    });

    testWidgets('text scale: twice the text size wraps the label and keeps the '
        'custom box', (tester) async {
      const long = 'Uploading your photos to the shared album';
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _defaultThemeHost(
            _widget(customSize: 44, label: long),
            width: 160,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_arc), const Size.square(44));
      expect(tester.getSize(_subject).width, lessThanOrEqualTo(160));
      final style = tester.widget<Text>(find.text(long)).style!;
      final oneLine = style.fontSize! * 2 * (style.height ?? 1);
      expect(
        tester.getSize(find.text(long)).height,
        greaterThan(oneLine * 1.5),
      );
    });

    testWidgets('reduced motion: with a custom box the arc stops above its '
        'label', (tester) async {
      await tester.pumpWidget(
        _reducedHost(_widget(customSize: 44, label: _label), reduced: true),
      );
      final still = _look(tester);
      expect(tester.getSize(_arc), const Size.square(44));
      await tester.pump(_frame);
      expect(_look(tester), still);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpAndSettle();
    });
  });

  group('StratumSpinner accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled targets pass '
        'in the dark theme', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label), mode: ThemeMode.dark),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('text scale: twice the text size wraps the label and keeps '
        'the size step', (tester) async {
      const long = 'Uploading your photos to the shared album';
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _defaultThemeHost(
          _widget(size: WidgetSize.small, label: long),
          width: 160,
        ),
      );
      await tester.pumpWidget(host(1));
      final plain = tester.getSize(find.text(long));
      await tester.pumpWidget(host(2));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_arc), const Size(24, 24));
      expect(tester.getSize(find.text(long)).height, greaterThan(plain.height));
      expect(tester.getSize(_subject).width, lessThanOrEqualTo(160));
    });

    testWidgets('screen reader: reads as a loading spinner with its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      final node = _spinnerNode(tester, _label);
      final data = node.getSemanticsData();
      expect(data.label, _label);
      expect(data.role, SemanticsRole.loadingSpinner);
      expect(data.value, isEmpty);
      expect(node.childrenCount, 0);
      handle.dispose();
    });

    testWidgets('screen reader: reads the label while showLabel is false', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, showLabel: false)),
      );
      expect(_spinnerNode(tester, _label).getSemanticsData().label, _label);
      handle.dispose();
    });

    testWidgets('screen reader: reads the built-in loading label with no '
        'label, in English and Thai', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('en')),
      );
      expect(
        _spinnerNode(tester, 'Loading').getSemanticsData().label,
        'Loading',
      );
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('th')),
      );
      expect(
        _spinnerNode(tester, 'กำลังโหลด').getSemanticsData().label,
        'กำลังโหลด',
      );
      handle.dispose();
    });

    testWidgets('screen reader: the caller label wins over the built-in one', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label), locale: const Locale('th')),
      );
      expect(_spinnerNode(tester, _label).getSemanticsData().label, _label);
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in each dark '
        'theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final highContrast in [false, true]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(label: _label),
            mode: ThemeMode.dark,
            highContrast: highContrast,
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in each light theme',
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
        handle.dispose();
      },
    );

    testWidgets('contrast in every theme: the ring, the pie, the colored ring, '
        'the red outcome disc, and the glyph meet 3:1 against what they sit '
        'on', (tester) async {
      await _eachTheme(
        tester,
        _widget(type: StratumSpinnerType.progress, value: 0.5),
        (page) => expect(
          _contrast(_arcColor(tester), page),
          greaterThanOrEqualTo(3),
          reason: 'ring',
        ),
      );
      await _eachTheme(
        tester,
        _widget(type: StratumSpinnerType.pieFill, value: 0.5),
        (page) => expect(
          _contrast(_pieColor(tester), page),
          greaterThanOrEqualTo(3),
          reason: 'pie',
        ),
      );
      await _eachTheme(
        tester,
        _widget(type: StratumSpinnerType.progress, value: 0.5, colored: true),
        (page) => expect(
          _contrast(_arcColor(tester), page),
          greaterThanOrEqualTo(3),
          reason: 'colored ring',
        ),
      );
      await _eachTheme(
        tester,
        _widget(size: WidgetSize.medium, feedbackState: FeedbackState.negative),
        (page) {
          final disc = Color.alphaBlend(_discColor(tester), page);
          expect(
            _contrast(disc, page),
            greaterThanOrEqualTo(3),
            reason: 'disc',
          );
          expect(
            _contrast(_glyphColor(tester), disc),
            greaterThanOrEqualTo(3),
            reason: 'glyph on the disc',
          );
        },
      );
      await _eachTheme(
        tester,
        _widget(size: WidgetSize.tiny, feedbackState: FeedbackState.negative),
        (page) => expect(
          _contrast(_glyphColor(tester), page),
          greaterThanOrEqualTo(3),
          reason: 'glyph alone',
        ),
      );
    });

    testWidgets(
      'contrast in every theme: the plain arc meets 3:1 against the page',
      (tester) async {
        await _eachTheme(
          tester,
          _widget(),
          (page) => expect(
            _contrast(_arcColor(tester), page),
            greaterThanOrEqualTo(3),
          ),
        );
      },
      // WORKAROUND: Figma's plain arc is icon.default.tertiary, 1.8:1 in the
      // light theme, kept as drawn by the Owner's ruling, under the 3:1
      // non-text line; remove when that token reaches 3:1 or the ruling
      // changes.
      skip: true,
    );

    testWidgets(
      'contrast in every theme: the ring track meets 3:1 against the page',
      (tester) async {
        await _eachTheme(
          tester,
          _widget(type: StratumSpinnerType.progress, value: 0.5),
          (page) => expect(
            _contrast(
              tester.widget<CircularProgressIndicator>(_arc).backgroundColor!,
              page,
            ),
            greaterThanOrEqualTo(3),
          ),
        );
      },
      // WORKAROUND: Figma's ring track is background.control.progress, 1.14:1
      // in the light theme and 1.32:1 in the dark theme, kept as drawn by the
      // Owner's ruling, under the 3:1 non-text line; remove when that token
      // reaches 3:1 or the ruling changes.
      skip: true,
    );

    testWidgets(
      'contrast in every theme: the green outcome disc and its glyph meet 3:1 '
      'against what they sit on',
      (tester) async {
        await _eachTheme(
          tester,
          _widget(
            size: WidgetSize.medium,
            feedbackState: FeedbackState.positive,
          ),
          (page) {
            final disc = Color.alphaBlend(_discColor(tester), page);
            expect(_contrast(disc, page), greaterThanOrEqualTo(3));
            expect(
              _contrast(_glyphColor(tester), disc),
              greaterThanOrEqualTo(3),
            );
          },
        );
      },
      // WORKAROUND: Figma's green disc is background.color.positive, 2.3:1 in
      // the light theme, with a primary-on-color glyph at 2.3:1, kept as drawn
      // by the Owner's ruling, under the 3:1 non-text line; remove when those
      // tokens reach 3:1 or the ruling changes.
      skip: true,
    );

    for (final state in [FeedbackState.positive, FeedbackState.negative]) {
      testWidgets(
        'contrast in every theme: the ${state.name} glyph alone meets 3:1 '
        'against the page',
        (tester) async {
          await _eachTheme(
            tester,
            _widget(size: WidgetSize.tiny, feedbackState: state),
            (page) => expect(
              _contrast(_glyphColor(tester), page),
              greaterThanOrEqualTo(3),
            ),
          );
        },
      );
    }

    testWidgets('color-only meaning: the label and the moving arc show the '
        'wait under high contrast', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label), highContrast: true),
      );
      final first = _look(tester);
      await tester.pump(_frame);
      expect(_look(tester), isNot(first));
      expect(find.text(_label), findsOneWidget);
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the arc stops '
          'above its label', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _defaultThemeHost(_widget(label: _label)),
          ),
        );
        final still = _look(tester);
        expect(_sweep(tester), _partialArc);
        await tester.pump(_frame);
        expect(_look(tester), still);
        expect(tester.hasRunningAnimations, isFalse);
        expect(find.text(_label), findsOneWidget);
        await tester.pumpAndSettle();
      });
    }

    testWidgets('reduced motion: turned on mid-spin it stops the arc', (
      tester,
    ) async {
      Widget host({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: _defaultThemeHost(_widget(label: _label)),
      );
      await tester.pumpWidget(host(reduced: false));
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(host(reduced: true));
      await tester.pump();
      final still = _look(tester);
      await tester.pump(_frame);
      expect(_look(tester), still);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpAndSettle();
    });
  });

  group('StratumSpinner announcement', () {
    testWidgets('announces its label once when it shows', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(_defaultThemeHost(_widget(label: 'Uploading')));
      await tester.pump();
      expect(announced, ['Uploading']);
      await tester.pump(_frame);
      await tester.pump(_frame);
      expect(announced, ['Uploading']);
    });

    testWidgets('announces nothing more when its label or size changes', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(_defaultThemeHost(_widget(label: 'Uploading')));
      await tester.pump();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(label: 'Almost there', size: WidgetSize.large),
        ),
      );
      await tester.pump(_frame);
      expect(announced, ['Uploading']);
    });

    testWidgets('announces the label while showLabel is false', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: 'Uploading', showLabel: false)),
      );
      await tester.pump();
      expect(announced, ['Uploading']);
    });

    testWidgets('announces the built-in loading label once in English', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('en')),
      );
      await tester.pump();
      await tester.pump(_frame);
      expect(announced, ['Loading']);
    });

    testWidgets('announces the built-in loading label once in Thai', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(), locale: const Locale('th')),
      );
      await tester.pump();
      await tester.pump(_frame);
      expect(announced, ['กำลังโหลด']);
    });

    testWidgets('announces each spinner that shows, once', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(_defaultThemeHost(_widget(label: 'One')));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_defaultThemeHost(_widget(label: 'Two')));
      await tester.pump();
      expect(announced, ['One', 'Two']);
    });

    testWidgets('keeps the arc spinning when its label comes and goes', (
      tester,
    ) async {
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      await tester.pump(_frame);
      final before = tester.state(find.byType(CircularProgressIndicator));
      final look = _look(tester);
      await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
      expect(
        tester.state(find.byType(CircularProgressIndicator)),
        same(before),
      );
      expect(_look(tester), look);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, showLabel: false)),
      );
      expect(
        tester.state(find.byType(CircularProgressIndicator)),
        same(before),
      );
    });

    test('an empty text prop asserts in debug builds', () {
      expect(
        () => StratumSpinner(label: ''),
        throwsAssertionNaming('StratumSpinner.label'),
      );
      expect(
        () => StratumSpinner(successMessage: ''),
        throwsAssertionNaming('StratumSpinner.successMessage'),
      );
      expect(
        () => StratumSpinner(errorMessage: ''),
        throwsAssertionNaming('StratumSpinner.errorMessage'),
      );
    });

    testWidgets('announces nothing while its subtree is offstage', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        TickerMode(
          enabled: false,
          child: _defaultThemeHost(_widget(label: 'Uploading')),
        ),
      );
      await tester.pump();
      await tester.pump(_frame);
      expect(announced, isEmpty);
    });

    testWidgets('announces nothing when it leaves before its first frame '
        'ends', (tester) async {
      final announced = _announceRecorder(tester);
      // Registered before the spinner's own callback, so it runs first and
      // unmounts the spinner.
      tester.binding.addPostFrameCallback((_) {
        tester.binding.attachRootWidget(
          tester.binding.wrapWithDefaultView(const SizedBox.shrink()),
        );
        tester.binding.drawFrame();
      });
      await tester.pumpWidget(_defaultThemeHost(_widget(label: 'Uploading')));
      await tester.pump();
      expect(find.byType(StratumSpinner), findsNothing);
      expect(announced, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumSpinner fill', () {
    testWidgets('fills the progress ring to its value', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.progress, value: 0.4),
        ),
      );
      expect(_ringFraction(tester), closeTo(0.4, 0.01));
      expect(_pie, findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('fills the pie to three quarters of its disc at 0.75', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.pieFill, value: 0.75),
        ),
      );
      expect(_pieFraction(tester), closeTo(0.75, 0.001));
      expect(_arc, findsNothing);
    });

    testWidgets('moves the ring to a new value on the sine curve', (
      tester,
    ) async {
      Widget host(double value) => _defaultThemeHost(
        _widget(type: StratumSpinnerType.progress, value: value),
      );
      await tester.pumpWidget(host(0.2));
      await tester.pumpWidget(host(0.6));
      await tester.pump(_fillDuration * 0.25);
      // easeInOutSine at a quarter of the duration is 0.1464 of the way.
      expect(_ringFraction(tester), closeTo(0.2 + 0.4 * 0.1464, 0.02));
      await tester.pumpAndSettle();
      expect(_ringFraction(tester), closeTo(0.6, 0.01));
    });

    testWidgets('moves the pie to a new value on the sine curve', (
      tester,
    ) async {
      Widget host(double value) => _defaultThemeHost(
        _widget(type: StratumSpinnerType.pieFill, value: value),
      );
      await tester.pumpWidget(host(0.2));
      await tester.pumpWidget(host(0.6));
      await tester.pump(_fillDuration * 0.25);
      expect(_pieFraction(tester), closeTo(0.2 + 0.4 * 0.1464, 0.02));
      await tester.pumpAndSettle();
      expect(_pieFraction(tester), closeTo(0.6, 0.001));
    });

    for (final type in [
      StratumSpinnerType.progress,
      StratumSpinnerType.pieFill,
    ]) {
      for (final (source, viaPlatform) in [
        ('app', false),
        ('platform', true),
      ]) {
        testWidgets('reduced motion: with $source reduced motion a '
            '${type.name} value change jumps with no movement', (tester) async {
          double fraction() => type == StratumSpinnerType.progress
              ? _ringFraction(tester)
              : _pieFraction(tester);
          await tester.pumpWidget(
            _reducedHost(
              _widget(type: type, value: 0.2),
              reduced: true,
              viaPlatform: viaPlatform,
            ),
          );
          await tester.pumpWidget(
            _reducedHost(
              _widget(type: type, value: 0.6),
              reduced: true,
              viaPlatform: viaPlatform,
            ),
          );
          await tester.pump();
          expect(fraction(), closeTo(0.6, 0.01));
          expect(tester.hasRunningAnimations, isFalse);
        });
      }

      testWidgets('clamps a ${type.name} value below 0 and above 1', (
        tester,
      ) async {
        double fraction() => type == StratumSpinnerType.progress
            ? _ringFraction(tester)
            : _pieFraction(tester);
        await tester.pumpWidget(
          _defaultThemeHost(_widget(type: type, value: 1.7)),
        );
        expect(fraction(), closeTo(1, 0.01));
        await tester.pumpWidget(
          _defaultThemeHost(_widget(type: type, value: -0.5)),
        );
        await tester.pumpAndSettle();
        expect(fraction(), closeTo(0, 0.01));
      });

      testWidgets(
        'draws the indeterminate look for a ${type.name} with no value',
        (tester) async {
          await tester.pumpWidget(_defaultThemeHost(_widget(type: type)));
          await tester.pump(_frame);
          expect(_arc, findsOneWidget);
          expect(_sweep(tester), _partialArc);
          expect(_pie, findsNothing);
          expect(tester.hasRunningAnimations, isTrue);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }

    testWidgets('draws a full track under the progress ring in the progress '
        'surface color with no gap', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.progress, value: 0.4),
        ),
      );
      final track = _track(tester)!;
      expect(
        track[2],
        isSameColorAs(defaultThemeSet.light.color.background.control.progress),
      );
      expect(track[1] as double, closeTo(2 * math.pi, 0.01));
      expect(track[3], _look(tester)[3]);
      expect(track[5], _look(tester)[5]);
    });

    for (final (size, side, inset, stroke, outline, segment) in _steps) {
      testWidgets('ring geometry: a ${size.name} ring takes its side, inset, '
          'and stroke from its step', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(type: StratumSpinnerType.progress, value: 0.4, size: size),
          ),
        );
        expect(tester.getSize(_arc), Size.square(side));
        final look = _look(tester);
        expect(look[3], stroke);
        // The stroke lies inside the ring's outer edge, which the inset
        // keeps off the box.
        expect((look[5] as Rect).width + stroke, side - 2 * inset);
      });

      testWidgets('pie geometry: a ${size.name} pie takes its outline and '
          'segment from its step', (tester) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(type: StratumSpinnerType.pieFill, value: 0.5, size: size),
          ),
        );
        expect(tester.getSize(_pie), Size.square(side));
        final shapes = _pieShapes(tester);
        expect(shapes.circles, [((side - 2 * inset - outline) / 2, outline)]);
        expect(shapes.sectors.single.$1.width, segment);
        expect(shapes.sectors.single.$1.center, Offset(side / 2, side / 2));
      });
    }

    testWidgets('draws the pie outline at value 0 with no sector', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(type: StratumSpinnerType.pieFill, value: 0)),
      );
      final shapes = _pieShapes(tester);
      expect(shapes.circles, hasLength(1));
      expect(shapes.sectors, isEmpty);
    });

    testWidgets('colors a plain ring and pie with the secondary icon token and '
        'a colored one with the brand token', (tester) async {
      final icon = defaultThemeSet.light.color.icon;
      for (final colored in [false, true]) {
        final expected = colored ? icon.color.brand : icon.defaults.secondary;
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              type: StratumSpinnerType.progress,
              value: 0.4,
              colored: colored,
            ),
          ),
        );
        expect(_arcColor(tester), isSameColorAs(expected));
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              type: StratumSpinnerType.pieFill,
              value: 0.4,
              colored: colored,
            ),
          ),
        );
        expect(_pieColor(tester), isSameColorAs(expected));
      }
    });

    testWidgets('takes no value for the indeterminate type', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget(value: 0.4)));
      await tester.pump(_frame);
      expect(_sweep(tester), _partialArc);
      expect(_pie, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('screen reader: reads the percent of a progress value on '
        'request', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.progress, value: 0.4, label: _label),
        ),
      );
      final node = _spinnerNode(tester, _label);
      expect(node.getSemanticsData().value, '40%');
      expect(node.getSemanticsData().role, SemanticsRole.loadingSpinner);
      expect(node.childrenCount, 0);
      handle.dispose();
    });

    testWidgets('screen reader: reads the rounded percent of a pie value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            type: StratumSpinnerType.pieFill,
            value: 0.666,
            label: _label,
          ),
        ),
      );
      expect(_spinnerNode(tester, _label).getSemanticsData().value, '67%');
      handle.dispose();
    });

    testWidgets('screen reader: reads the clamped percent for a value out of '
        'range', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.progress, value: 3, label: _label),
        ),
      );
      expect(_spinnerNode(tester, _label).getSemanticsData().value, '100%');
      handle.dispose();
    });

    for (final type in [
      StratumSpinnerType.progress,
      StratumSpinnerType.pieFill,
    ]) {
      testWidgets('draws the indeterminate arc and reads no percent for a '
          '${type.name} NaN value', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(type: type, value: double.nan, label: _label),
          ),
        );
        expect(_pie, findsNothing);
        expect(_arc, findsOneWidget);
        expect(tester.widget<CircularProgressIndicator>(_arc).value, isNull);
        expect(_spinnerNode(tester, _label).getSemanticsData().value, isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        handle.dispose();
      });
    }

    testWidgets('screen reader: reads no percent without a value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.progress, label: _label),
        ),
      );
      expect(_spinnerNode(tester, _label).getSemanticsData().value, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      handle.dispose();
    });

    testWidgets('screen reader: announces nothing new when the value moves '
        'and reads the new percent on request', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announceRecorder(tester);
      Widget host(double value) => _defaultThemeHost(
        _widget(
          type: StratumSpinnerType.progress,
          value: value,
          label: 'Uploading',
        ),
      );
      await tester.pumpWidget(host(0.4));
      await tester.pump();
      expect(announced, ['Uploading']);
      for (var step = 1; step <= 30; step++) {
        await tester.pumpWidget(host(0.4 + step / 60));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(announced, ['Uploading']);
      expect(_spinnerNode(tester, 'Uploading').getSemanticsData().value, '90%');
      handle.dispose();
    });

    testWidgets('color-only meaning: the fill length and its percent value '
        'show the progress', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(type: StratumSpinnerType.progress, value: 0.4, label: _label),
          highContrast: true,
        ),
      );
      expect(_ringFraction(tester), closeTo(0.4, 0.01));
      expect(_spinnerNode(tester, _label).getSemanticsData().value, '40%');
      handle.dispose();
    });
  });

  group('StratumSpinner outcome', () {
    test('StratumSpinner asserts on info and warning feedback states', () {
      for (final state in [FeedbackState.info, FeedbackState.warning]) {
        expect(() => _widget(feedbackState: state), throwsAssertionError);
      }
    });

    const success = FeedbackState.positive;
    const error = FeedbackState.negative;
    final light = defaultThemeSet.light;

    /// The disc the outcome look paints, null when it paints none.
    Finder discs() => find.descendant(
      of: _subject,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ContainerLayout && widget.style?.backgroundColor != null,
      ),
    );

    Finder glyph(IconData icon) => find.descendant(
      of: _subject,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Icon &&
            widget.icon?.codePoint == icon.codePoint &&
            widget.icon?.fontFamily == icon.fontFamily,
      ),
    );

    Color glyphColor(WidgetTester tester, IconData icon) =>
        tester.widget<Icon>(glyph(icon)).color!;

    Color discColor(WidgetTester tester) =>
        tester.widget<ContainerLayout>(discs()).style!.backgroundColor!;

    testWidgets('shows a green disc with a check glyph in place of the arc '
        'on success', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(size: WidgetSize.medium, feedbackState: success),
        ),
      );
      expect(_arc, findsNothing);
      expect(discColor(tester), light.color.background.color.positive);
      expect(tester.getSize(discs()), const Size(28, 28));
      expect(
        glyphColor(tester, PhosphorIconsRegular.check),
        light.color.icon.defaults.primaryOnColor,
      );
      expect(glyph(PhosphorIconsRegular.warning), findsNothing);
    });

    testWidgets('shows a red disc with a warning glyph in place of the arc '
        'on error', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(size: WidgetSize.large, feedbackState: error),
        ),
      );
      expect(_arc, findsNothing);
      expect(discColor(tester), light.color.background.color.negative);
      expect(tester.getSize(discs()), const Size(44, 44));
      expect(
        glyphColor(tester, PhosphorIconsFill.warning),
        light.color.icon.defaults.primaryOnColor,
      );
      expect(glyph(PhosphorIconsRegular.check), findsNothing);
    });

    testWidgets('replaces the ring and the pie by the outcome look', (
      tester,
    ) async {
      for (final type in [
        StratumSpinnerType.progress,
        StratumSpinnerType.pieFill,
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(type: type, value: 0.4, feedbackState: success),
          ),
        );
        expect(_arc, findsNothing);
        expect(_pie, findsNothing);
        expect(discs(), findsOneWidget);
      }
    });

    testWidgets('shows the error disc and glyph in place of a ring or pie '
        'with a value', (tester) async {
      for (final type in [
        StratumSpinnerType.progress,
        StratumSpinnerType.pieFill,
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              type: type,
              value: 0.4,
              size: WidgetSize.large,
              feedbackState: error,
            ),
          ),
        );
        expect(_arc, findsNothing);
        expect(_pie, findsNothing);
        expect(discColor(tester), light.color.background.color.negative);
        expect(glyph(PhosphorIconsFill.warning), findsOneWidget);
      }
    });

    testWidgets('draws its type with the none outcome', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      expect(_arc, findsOneWidget);
      expect(discs(), findsNothing);
      expect(glyph(PhosphorIconsRegular.check), findsNothing);
      expect(glyph(PhosphorIconsRegular.warning), findsNothing);
    });

    testWidgets('draws the glyph alone, in the outcome icon color, at its '
        'size step and weight, from the small step down', (tester) async {
      for (final (size, check, warning, px) in [
        (
          WidgetSize.small,
          PhosphorIconsLight.check,
          PhosphorIconsLight.warning,
          24,
        ),
        (
          WidgetSize.tiny,
          PhosphorIconsRegular.check,
          PhosphorIconsRegular.warning,
          16,
        ),
        (
          WidgetSize.extraTiny,
          PhosphorIconsRegular.check,
          PhosphorIconsRegular.warning,
          8,
        ),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: size, feedbackState: success)),
        );
        expect(discs(), findsNothing);
        expect(glyphColor(tester, check), light.color.icon.color.positive);
        expect(tester.widget<Icon>(glyph(check)).size, px);
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: size, feedbackState: error)),
        );
        expect(discs(), findsNothing);
        expect(glyphColor(tester, warning), light.color.icon.color.negative);
        expect(tester.widget<Icon>(glyph(warning)).size, px);
      }
    });

    testWidgets('sizes the glyph on the disc by the size step', (tester) async {
      for (final (size, px) in [
        (WidgetSize.medium, 20),
        (WidgetSize.large, 24),
        (WidgetSize.extraHuge, 24),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(size: size, feedbackState: success)),
        );
        expect(tester.widget<Icon>(glyph(PhosphorIconsRegular.check)).size, px);
      }
    });

    testWidgets('keeps the outcome look until the app changes the outcome', (
      tester,
    ) async {
      await tester.pumpWidget(
        _defaultThemeHost(_widget(feedbackState: success)),
      );
      await tester.pump(const Duration(minutes: 5));
      expect(discs(), findsOneWidget);
      await tester.pumpWidget(_defaultThemeHost(_widget()));
      expect(discs(), findsNothing);
      expect(_arc, findsOneWidget);
    });

    testWidgets('contrast and labels: text contrast passes beside the outcome '
        'disc in each theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in ThemeMode.values.where((m) => m != ThemeMode.system)) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(label: _label, feedbackState: error),
            mode: mode,
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: the glyph shows beside the disc color '
        'under high contrast', (tester) async {
      for (final (outcome, icon) in [
        (success, PhosphorIconsRegular.check),
        (error, PhosphorIconsFill.warning),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(feedbackState: outcome),
            highContrast: true,
          ),
        );
        expect(glyph(icon), findsOneWidget);
      }
    });

    for (final (source, viaPlatform) in [('app', false), ('platform', true)]) {
      testWidgets('reduced motion: with $source reduced motion the outcome '
          'look shows at once and runs no animation', (tester) async {
        await tester.pumpWidget(
          _reducedHost(
            _widget(label: _label),
            reduced: true,
            viaPlatform: viaPlatform,
          ),
        );
        await tester.pumpWidget(
          _reducedHost(
            _widget(label: _label, feedbackState: success),
            reduced: true,
            viaPlatform: viaPlatform,
          ),
        );
        await tester.pump();
        expect(discs(), findsOneWidget);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('paints the label in the positive or negative text color '
        'while an outcome shows and the primary one while the work runs', (
      tester,
    ) async {
      final text = light.color.text;
      for (final (state, expected) in [
        (success, text.color.positive),
        (error, text.color.negative),
        (null, text.defaults.primary),
      ]) {
        await tester.pumpWidget(
          _defaultThemeHost(_widget(label: _label, feedbackState: state)),
        );
        expect(_textColor(tester, _label), isSameColorAs(expected));
      }
    });

    testWidgets('text scale: twice the text size wraps the label and keeps '
        'the outcome disc', (tester) async {
      const long = 'Uploading your photos to the shared album';
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _defaultThemeHost(
            _widget(label: long, feedbackState: error),
            width: 160,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(discs()), const Size(28, 28));
    });

    testWidgets('screen reader: the outcome reads as its message with no '
        'busy role or percent, and the loading node returns with none', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Widget host(FeedbackState? outcome) => _defaultThemeHost(
        _widget(
          label: _label,
          type: StratumSpinnerType.progress,
          value: 0.4,
          feedbackState: outcome,
          errorMessage: 'No network',
        ),
        locale: const Locale('en'),
      );
      await tester.pumpWidget(host(error));
      final node = _spinnerNode(tester, 'No network');
      expect(node.getSemanticsData().role, isNot(SemanticsRole.loadingSpinner));
      expect(node.getSemanticsData().value, isEmpty);
      expect(node.childrenCount, 0);
      expect(find.bySemanticsLabel(_label), findsNothing);
      await tester.pumpWidget(host(success));
      expect(_spinnerNode(tester, 'Done').getSemanticsData().value, isEmpty);
      await tester.pumpWidget(host(null));
      final loading = _spinnerNode(tester, _label).getSemanticsData();
      expect(loading.role, SemanticsRole.loadingSpinner);
      expect(loading.value, '40%');
      handle.dispose();
    });

    testWidgets('announces the outcome message, not the loading label, when it '
        'shows with an outcome', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            label: _label,
            feedbackState: success,
            successMessage: 'Saved',
          ),
        ),
      );
      await tester.pump();
      expect(announced, ['Saved']);
    });

    testWidgets('announces the success message once when the outcome turns '
        'to success', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, successMessage: 'Saved')),
      );
      await tester.pump();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            label: _label,
            successMessage: 'Saved',
            feedbackState: success,
          ),
        ),
      );
      await tester.pump(_frame);
      expect(announced, [_label, 'Saved']);
    });

    testWidgets('announces the error message once when the outcome turns to '
        'error', (tester) async {
      final announced = _announceRecorder(tester);
      await tester.pumpWidget(
        _defaultThemeHost(_widget(label: _label, errorMessage: 'No network')),
      );
      await tester.pump();
      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(
            label: _label,
            errorMessage: 'No network',
            feedbackState: error,
          ),
        ),
      );
      await tester.pump(_frame);
      expect(announced, [_label, 'No network']);
    });

    testWidgets('announces the built-in done and failed labels with no '
        'message, in English and Thai', (tester) async {
      for (final (locale, done, failed) in [
        (const Locale('en'), 'Done', 'Failed'),
        (const Locale('th'), 'เสร็จแล้ว', 'ไม่สำเร็จ'),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        final announced = _announceRecorder(tester);
        await tester.pumpWidget(
          _defaultThemeHost(_widget(label: _label), locale: locale),
        );
        await tester.pump();
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(label: _label, feedbackState: success),
            locale: locale,
          ),
        );
        await tester.pump();
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(label: _label, feedbackState: error),
            locale: locale,
          ),
        );
        await tester.pump();
        expect(announced.skip(1), [done, failed]);
      }
    });

    testWidgets('announces three outcome changes in a row once each', (
      tester,
    ) async {
      final announced = _announceRecorder(tester);
      Future<void> show(FeedbackState? outcome) async {
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              label: _label,
              feedbackState: outcome,
              successMessage: 'Saved',
              errorMessage: 'Failed to save',
            ),
          ),
        );
        await tester.pump(_frame);
      }

      await show(null);
      await show(error);
      await show(success);
      await show(error);
      expect(announced, [_label, 'Failed to save', 'Saved', 'Failed to save']);
    });

    testWidgets(
      'announces the loading start again when the feedback state returns '
      'to null, and nothing when it stays the same',
      (tester) async {
        final announced = _announceRecorder(tester);
        await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
        await tester.pump();
        await tester.pumpWidget(
          _defaultThemeHost(_widget(label: _label, feedbackState: success)),
        );
        await tester.pump();
        await tester.pumpWidget(
          _defaultThemeHost(
            _widget(
              label: _label,
              feedbackState: success,
              successMessage: 'Saved',
            ),
          ),
        );
        await tester.pumpWidget(_defaultThemeHost(_widget(label: _label)));
        await tester.pump(_frame);
        expect(announced, [_label, 'Done', _label]);
      },
    );

    testWidgets('announces nothing for an outcome while its subtree is '
        'offstage', (tester) async {
      final announced = _announceRecorder(tester);
      Widget host(FeedbackState? outcome) => TickerMode(
        enabled: false,
        child: _defaultThemeHost(
          _widget(label: _label, feedbackState: outcome),
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pump();
      await tester.pumpWidget(host(success));
      await tester.pump(_frame);
      expect(announced, isEmpty);
    });
  });
}
