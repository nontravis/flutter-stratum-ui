import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart'
    show StratumSpinner;
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart'
    show StratumSpinnerIndeterminate;
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart'
    show StratumCaret;
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart'
    show StratumIconButton;
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart'
    show StratumCircleAvatar;
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart'
    show StratumSquaredAvatar;
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart'
    show StratumStatusDot;
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart'
    show StratumThemeConfig;
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart'
    show StratumThemeSource;
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart'
    show PhosphorIconsRegular;
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_stratum_theme.dart';

class _StatelessProbe extends StratumStatelessWidget {
  const new({
    super.size,
    super.customWidth,
    super.customHeight,
    super.color,
    super.themeMode,
    super.windowSize,
    this.customStyle,
  });

  /// The probe's own instance style, declared on the component as every
  /// component that takes one declares it.
  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A component that gives [child] the theme mode [themeMode].
class _ModeHolder extends StratumStatelessWidget {
  const new({super.themeMode, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

class _StatefulProbe extends StratumStatefulWidget {
  const new({super.size, super.customWidth, super.customHeight, super.color});

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// Overrides [StratumWidgetProps.resolveTheme] to prove [resolveDefaultSize]
/// reads through it.
class _StatelessThemeOverrideProbe extends StratumStatelessWidget {
  const new({required this.overrideTheme});

  final StratumThemeData overrideTheme;

  @override
  StratumThemeData resolveTheme(BuildContext context) => overrideTheme;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The stateful twin of [_StatelessThemeOverrideProbe].
class _StatefulThemeOverrideProbe extends StratumStatefulWidget {
  const new({required this.overrideTheme});

  final StratumThemeData overrideTheme;

  @override
  StratumThemeData resolveTheme(BuildContext context) => overrideTheme;

  @override
  State<_StatefulThemeOverrideProbe> createState() =>
      _StatefulThemeOverrideProbeState();
}

class _StatefulThemeOverrideProbeState
    extends State<_StatefulThemeOverrideProbe> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}

final StratumThemeData _light = fakeTheme.copyWith(
  defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.small),
);
final StratumThemeData _dark = fakeTheme.copyWith(
  defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.large),
);

const _fallback = Color(0xFF0A0B0C);

/// The icon group of [colors], the caret's group.
StratumColorEnumTokens _icon(StratumColorTokens colors) => colors.icon.color;

/// A group that holds the `negative` token alone: the shape a `<group>.color`
/// class takes when the yaml has `<group>.color.negative` and no other hue.
final class _NegativeOnly implements StratumColorEnumTokens {
  const new();

  static const negative = Color(0xFFAA0000);

  @override
  Color? operator [](ColorEnum color) =>
      color == ColorEnum.red ? negative : null;
}

/// Props that skip the base constructor assert, so a custom axis the base
/// refuses can reach [StratumWidgetProps.resolveBoxSize].
class _RawProps with StratumWidgetProps {
  new({this.size, this.customWidth, this.customHeight, this.windowSize});

  @override
  final WidgetSize? size;
  @override
  final double? customWidth;
  @override
  final double? customHeight;
  @override
  ColorEnum? get color => null;
  @override
  ThemeMode? get themeMode => null;
  @override
  final WindowSize? windowSize;
  @override
  FullWidgetState get state => FullWidgetState.normal;
  @override
  FeedbackState? get feedbackState => null;
  @override
  bool get disabled => false;
  @override
  bool get loading => false;
}

const Map<WidgetSize, double> _ladder = {
  WidgetSize.small: 24.0,
  WidgetSize.medium: 32.0,
  WidgetSize.large: 48.0,
};

const List<WidgetSize> _ladderSteps = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];

/// One public constructor of a square or round component, built at a side.
class _SquareCase {
  new(this.name, this.build, this.customSizeOf);

  final String name;
  final StratumWidgetProps Function(double side) build;

  /// The component's own `customSize` field.
  final double? Function(StratumWidgetProps component) customSizeOf;
}

final _squareCases = [
  _SquareCase(
    'StratumCircleAvatar',
    (side) => StratumCircleAvatar(customSize: side),
    (component) => (component as StratumCircleAvatar).customSize,
  ),
  _SquareCase(
    'StratumCircleAvatar.decorative',
    (side) => StratumCircleAvatar.decorative(customSize: side),
    (component) => (component as StratumCircleAvatar).customSize,
  ),
  _SquareCase(
    'StratumSquaredAvatar',
    (side) => StratumSquaredAvatar(customSize: side),
    (component) => (component as StratumSquaredAvatar).customSize,
  ),
  _SquareCase(
    'StratumSquaredAvatar.decorative',
    (side) => StratumSquaredAvatar.decorative(customSize: side),
    (component) => (component as StratumSquaredAvatar).customSize,
  ),
  _SquareCase(
    'StratumStatusDot',
    (side) => StratumStatusDot(semanticsLabel: 'Online', customSize: side),
    (component) => (component as StratumStatusDot).customSize,
  ),
  _SquareCase(
    'StratumStatusDot.decorative',
    (side) => StratumStatusDot.decorative(customSize: side),
    (component) => (component as StratumStatusDot).customSize,
  ),
  _SquareCase(
    'StratumSpinner',
    (side) => StratumSpinner(customSize: side),
    (component) => (component as StratumSpinner).customSize,
  ),
  _SquareCase(
    'StratumSpinnerIndeterminate',
    (side) => StratumSpinnerIndeterminate(customSize: side),
    (component) => (component as StratumSpinnerIndeterminate).customSize,
  ),
  _SquareCase(
    'StratumCaret',
    (side) => StratumCaret(customSize: side),
    (component) => (component as StratumCaret).customSize,
  ),
  _SquareCase(
    'StratumIconButton',
    (side) => StratumIconButton(
      icon: PhosphorIconsRegular.check,
      semanticLabel: 'Done',
      customSize: side,
    ),
    (component) => (component as StratumIconButton).customSize,
  ),
];

/// Every shared prop of [props], in constructor order.
List<Object?> _props(StratumWidgetProps props) => [
  props.size,
  props.customWidth,
  props.customHeight,
  props.color,
  props.themeMode,
  props.windowSize,
  props.state,
  props.feedbackState,
  props.disabled,
  props.loading,
];

Widget _themed(Widget child, {ThemeMode themeMode = ThemeMode.light}) =>
    StratumThemeApplication(
      themes: StratumThemeSet(light: _light, dark: _dark),
      themeMode: themeMode,
      child: child,
    );

/// Pumps a reader, wrapped by [wrap] when given, and returns what [read]
/// returned during its build.
Future<T> _readInBuild<T>(
  WidgetTester tester,
  T Function(BuildContext context) read, {
  Widget Function(Widget child)? wrap,
}) async {
  late T result;
  final reader = Builder(
    builder: (context) {
      result = read(context);
      return const SizedBox();
    },
  );
  await tester.pumpWidget(wrap == null ? reader : wrap(reader));
  return result;
}

/// The package default with `component.default-size` set to [defaultSize].
StratumThemeData _sizedData(String defaultSize) => StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: const StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeSource,
    ),
    layers: [
      StratumThemeSource(
        id: 'app',
        folder: 'themes/app',
        yaml:
            r'$schema: stratum-theme/v2.0.0'
            '\n'
            'component:\n  default-size: $defaultSize',
      ),
    ],
  ),
).light;

void _setView(WidgetTester tester, double width, double height) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

/// Builds [probe] under [data], inside a `WindowSizeScope` when [scope] is
/// set, and records what `resolveDefaultSize` returns on every build.
Future<List<WidgetSize>> _pumpSized(
  WidgetTester tester,
  StratumWidgetProps probe,
  StratumThemeData data, {
  bool scope = true,
}) async {
  final sizes = <WidgetSize>[];
  final reader = Builder(
    builder: (context) {
      sizes.add(probe.resolveDefaultSize(context));
      return const SizedBox();
    },
  );
  await tester.pumpWidget(
    StratumThemeApplication(
      themes: StratumThemeSet(light: data),
      themeMode: ThemeMode.light,
      child: scope ? WindowSizeScope(child: reader) : reader,
    ),
  );
  return sizes;
}

void main() {
  test('StratumStatelessWidget holds the ten shared props '
      'at their defaults', () {
    expect(_props(const _StatelessProbe()), [
      null,
      null,
      null,
      null,
      null,
      null,
      FullWidgetState.normal,
      null,
      false,
      false,
    ]);
  });

  group('resolveDefaultSize', () {
    testWidgets('returns the given size without a theme in the tree', (
      tester,
    ) async {
      final size = await _readInBuild(
        tester,
        const _StatelessProbe(size: WidgetSize.extraHuge).resolveDefaultSize,
      );

      expect(size, WidgetSize.extraHuge);
    });

    testWidgets('falls back to the theme defaultWidgetSize', (tester) async {
      final size = await _readInBuild(
        tester,
        const _StatelessProbe().resolveDefaultSize,
        wrap: _themed,
      );

      expect(size, WidgetSize.small);
    });

    testWidgets('a dark themeMode reads the dark default size', (tester) async {
      final size = await _readInBuild(
        tester,
        const _StatelessProbe(themeMode: ThemeMode.dark).resolveDefaultSize,
        wrap: _themed,
      );

      expect(size, WidgetSize.large);
    });

    testWidgets('a subclass that overrides resolveTheme sets '
        'the default size', (tester) async {
      final override = fakeTheme.copyWith(
        defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.extraHuge),
      );
      final probe = _StatelessThemeOverrideProbe(overrideTheme: override);

      final size = await _readInBuild(
        tester,
        probe.resolveDefaultSize,
        wrap: _themed,
      );

      expect(size, WidgetSize.extraHuge);
    });
  });

  group('resolveDefaultSize per window size', () {
    final data = _sizedData('{ mobile: medium, desktop: large }');
    final cases = <(String, double, double, WidgetSize)>[
      ('desktop', 1300, 800, WidgetSize.large),
      ('tablet', 900, 1000, WidgetSize.medium),
      ('watch', 200, 200, WidgetSize.medium),
      ('big desktop', 1700, 900, WidgetSize.large),
    ];
    for (final (name, width, height, expected) in cases) {
      testWidgets('$name gives $expected', (tester) async {
        _setView(tester, width, height);

        final sizes = await _pumpSized(tester, const _StatelessProbe(), data);

        expect(sizes, [expected]);
      });
    }

    testWidgets('a single default size reads no '
        'WindowSizeScope and does not throw', (tester) async {
      final sizes = await _pumpSized(
        tester,
        const _StatelessProbe(),
        _sizedData('small'),
        scope: false,
      );

      expect(tester.takeException(), isNull);
      expect(sizes, [WidgetSize.small]);
    });

    testWidgets('a passed size wins on '
        'desktop', (tester) async {
      _setView(tester, 1300, 800);

      final sizes = await _pumpSized(
        tester,
        const _StatelessProbe(size: WidgetSize.small),
        data,
      );

      expect(sizes, [WidgetSize.small]);
    });

    testWidgets('a passed windowSize wins over the scope', (tester) async {
      _setView(tester, 1300, 800);

      final sizes = await _pumpSized(
        tester,
        const _StatelessProbe(windowSize: WindowSize.mobile),
        data,
      );

      expect(sizes, [WidgetSize.medium]);
    });

    testWidgets('a resize from 1100 to 1300 px wide '
        'rebuilds the probe once, at large', (tester) async {
      _setView(tester, 1100, 800);
      final sizes = await _pumpSized(tester, const _StatelessProbe(), data);
      expect(sizes, [WidgetSize.medium]);

      tester.view.physicalSize = const Size(1300, 800);
      await tester.pump();

      expect(sizes, [WidgetSize.medium, WidgetSize.large]);
    });
  });

  group('resolveBoxSize', () {
    Future<StratumBoxSize> fitOf(
      WidgetTester tester,
      _RawProps props, {
      WidgetStyle? bounds,
      bool square = false,
    }) => _readInBuild(
      tester,
      (context) => props.resolveBoxSize(
        context,
        boxOf: (step) => _ladder[step]!,
        steps: _ladderSteps,
        bounds: bounds,
        square: square,
      ),
      wrap: _themed,
    );

    final cases =
        <(WidgetSize?, double?, double?, double?, double?, WidgetSize)>[
          (null, null, 40, null, 40, WidgetSize.medium),
          (null, 80, 24, 80, 24, WidgetSize.small),
          (WidgetSize.large, null, 40, null, 40, WidgetSize.medium),
          (WidgetSize.large, 80, null, 80, null, WidgetSize.large),
          (null, null, 10, null, 10, WidgetSize.small),
          // The theme default of the light test theme is small.
          (null, null, null, null, null, WidgetSize.small),
        ];
    for (final (size, customWidth, customHeight, width, height, step)
        in cases) {
      testWidgets('size $size, customWidth $customWidth, and customHeight '
          '$customHeight give $width by $height at step $step', (tester) async {
        final props = _RawProps(
          size: size,
          customWidth: customWidth,
          customHeight: customHeight,
        );

        expect(await fitOf(tester, props), (
          width: width,
          height: height,
          step: step,
        ));
      });
    }

    for (final invalid in [double.nan, double.infinity, 0.0, -1.0]) {
      testWidgets('a customWidth of $invalid reads as unset while '
          'customHeight stands', (tester) async {
        final props = _RawProps(customWidth: invalid, customHeight: 40);

        expect(await fitOf(tester, props), (
          width: null,
          height: 40,
          step: WidgetSize.medium,
        ));
      });

      testWidgets('a customHeight of $invalid reads as unset while '
          'customWidth stands', (tester) async {
        final props = _RawProps(
          size: WidgetSize.large,
          customWidth: 80,
          customHeight: invalid,
        );

        expect(await fitOf(tester, props), (
          width: 80,
          height: null,
          step: WidgetSize.large,
        ));
      });
    }

    final boundCases =
        <(double?, double?, WidgetStyle, double?, double?, WidgetSize)>[
          (
            80,
            null,
            const WidgetStyle(maxWidth: 60),
            60,
            null,
            WidgetSize.medium,
          ),
          (
            20,
            null,
            const WidgetStyle(minWidth: 30),
            30,
            null,
            WidgetSize.medium,
          ),
          (
            null,
            40,
            const WidgetStyle(minHeight: 50),
            null,
            50,
            WidgetSize.large,
          ),
          (
            null,
            40,
            const WidgetStyle(maxHeight: 30),
            null,
            30,
            WidgetSize.small,
          ),
        ];
    for (final (customWidth, customHeight, bounds, width, height, step)
        in boundCases) {
      testWidgets("an instance style's bounds clamp the custom size on their "
          'axis: $customWidth by $customHeight within $bounds', (tester) async {
        final props = _RawProps(
          size: WidgetSize.medium,
          customWidth: customWidth,
          customHeight: customHeight,
        );

        expect(await fitOf(tester, props, bounds: bounds), (
          width: width,
          height: height,
          step: step,
        ));
      });
    }

    // When a bound pair crosses, the minimum wins, whatever the value was.
    final crossedBounds = <(double, double, double)>[
      (50, 40, 30),
      (20, 40, 30),
      (35, 40, 30),
    ];
    for (final (custom, min, max) in crossedBounds) {
      testWidgets('a min of $min above a max of $max wins over a custom size '
          'of $custom on each axis', (tester) async {
        final props = _RawProps(
          size: WidgetSize.medium,
          customWidth: custom,
          customHeight: custom,
        );
        final bounds = WidgetStyle(
          minWidth: min,
          maxWidth: max,
          minHeight: min,
          maxHeight: max,
        );

        expect(await fitOf(tester, props, bounds: bounds), (
          width: min,
          height: min,
          step: WidgetSize.medium,
        ));
      });
    }

    testWidgets("an instance style's bounds clamp a square's side inside "
        'both axes', (tester) async {
      final props = _RawProps(
        size: WidgetSize.medium,
        customWidth: 40,
        customHeight: 40,
      );

      expect(
        await fitOf(
          tester,
          props,
          bounds: const WidgetStyle(maxWidth: 30),
          square: true,
        ),
        (width: 30, height: 30, step: WidgetSize.small),
      );
    });

    testWidgets("an instance style's bounds clamp at the component's window "
        'size', (tester) async {
      final props = _RawProps(customHeight: 40, windowSize: WindowSize.desktop);
      final bounds = const WidgetStyle(maxHeight: 60)
          .at(desktop: const WidgetStyle(maxHeight: 30));

      expect(await fitOf(tester, props, bounds: bounds), (
        width: null,
        height: 30,
        step: WidgetSize.small,
      ));
    });

    for (final square in _squareCases) {
      test('${square.name} customSize sets customWidth, customHeight, '
          'and its own customSize', () {
        final component = square.build(40);
        expect(
          [
            component.customWidth,
            component.customHeight,
            square.customSizeOf(component),
          ],
          [40, 40, 40],
        );
      });

      test('${square.name} with a customSize of NaN fails the assertion', () {
        expect(() => square.build(double.nan), throwsAssertionError);
      });
    }

    // The probes are built in a non-const call: a const call fails the
    // assertion at compile time instead.
    for (final invalid in [0.0, -1.0, double.infinity, double.nan]) {
      test('a free-size customWidth of $invalid fails the assertion', () {
        expect(
          () => _StatelessProbe(customWidth: invalid),
          throwsAssertionError,
        );
        expect(
          () => _StatefulProbe(customWidth: invalid),
          throwsAssertionError,
        );
      });

      test('a free-size customHeight of $invalid fails the assertion', () {
        expect(
          () => _StatelessProbe(customHeight: invalid),
          throwsAssertionError,
        );
        expect(
          () => _StatefulProbe(customHeight: invalid),
          throwsAssertionError,
        );
      });
    }
  });

  group('resolveWindowSize', () {
    testWidgets('returns the given window size without a WindowSizeScope', (
      tester,
    ) async {
      final windowSize = await _readInBuild(
        tester,
        const _StatelessProbe(windowSize: WindowSize.desktop).resolveWindowSize,
      );

      expect(windowSize, WindowSize.desktop);
    });

    testWidgets('reads the nearest WindowSizeScope when windowSize is null', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 800);
      addTearDown(tester.view.reset);

      final windowSize = await _readInBuild(
        tester,
        const _StatelessProbe().resolveWindowSize,
        wrap: (child) => WindowSizeScope(child: child),
      );

      expect(windowSize, WindowSize.tablet);
    });

    testWidgets('throws a FlutterError when null and no scope exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            const _StatelessProbe().resolveWindowSize(context);
            return const SizedBox();
          },
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          contains('No WindowSizeScope found'),
        ),
      );
    });
  });

  group('resolveStyle', () {
    const defaults = WidgetStyle(
      padding: EdgeInsets.all(8),
      opacity: 0.5,
      dropShadow: [BoxShadow(blurRadius: 4)],
    );

    testWidgets('returns the defaults when the instance '
        'style is null', (tester) async {
      const probe = _StatelessProbe();
      final style = await _readInBuild(
        tester,
        (context) => probe.resolveStyle(context, defaults, probe.customStyle),
      );

      expect(style, same(defaults));
    });

    testWidgets('applies each non-null field of the instance '
        'style the component passes in over the defaults', (tester) async {
      const probe = _StatelessProbe(customStyle: WidgetStyle(opacity: 1));
      final style = await _readInBuild(
        tester,
        (context) => probe.resolveStyle(context, defaults, probe.customStyle),
      );

      expect(style.opacity, 1);
      expect(style.padding, const EdgeInsets.all(8));
      expect(style.dropShadow, defaults.dropShadow);
    });

    testWidgets('an empty shadow list in the instance style '
        'clears the default shadows', (tester) async {
      const probe = _StatelessProbe(customStyle: WidgetStyle(dropShadow: []));
      final style = await _readInBuild(
        tester,
        (context) => probe.resolveStyle(context, defaults, probe.customStyle),
      );

      expect(style.dropShadow, isEmpty);
    });
  });

  group('resolveTheme', () {
    testWidgets('returns the app theme when themeMode is null', (tester) async {
      final theme = await _readInBuild(
        tester,
        const _StatelessProbe().resolveTheme,
        wrap: _themed,
      );

      expect(theme, same(_light));
    });

    testWidgets('follows a dark app theme mode when themeMode is null', (
      tester,
    ) async {
      final theme = await _readInBuild(
        tester,
        const _StatelessProbe().resolveTheme,
        wrap: (child) => _themed(child, themeMode: ThemeMode.dark),
      );

      expect(theme, same(_dark));
    });

    testWidgets('themeMode overrides the app theme mode', (tester) async {
      final theme = await _readInBuild(
        tester,
        const _StatelessProbe(themeMode: ThemeMode.dark).resolveTheme,
        wrap: _themed,
      );

      expect(theme, same(_dark));
    });

    testWidgets('a null themeMode takes the mode a component above gives', (
      tester,
    ) async {
      final theme = await _readInBuild(
        tester,
        const _StatelessProbe().resolveTheme,
        wrap: (child) =>
            _themed(_ModeHolder(themeMode: ThemeMode.dark, child: child)),
      );

      expect(theme, same(_dark));
    });

    testWidgets('a light mode given above beats a dark app theme mode', (
      tester,
    ) async {
      final theme = await _readInBuild(
        tester,
        const _StatelessProbe().resolveTheme,
        wrap: (child) => _themed(
          _ModeHolder(themeMode: ThemeMode.light, child: child),
          themeMode: ThemeMode.dark,
        ),
      );

      expect(theme, same(_light));
    });

    testWidgets('ThemeMode.system follows a dark platform brightness', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      final theme = await _readInBuild(
        tester,
        const _StatelessProbe(themeMode: ThemeMode.system).resolveTheme,
        wrap: _themed,
      );

      expect(theme, same(_dark));
    });

    testWidgets('ThemeMode.system follows a light platform brightness', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      final theme = await _readInBuild(
        tester,
        const _StatelessProbe(themeMode: ThemeMode.system).resolveTheme,
        wrap: (child) => _themed(child, themeMode: ThemeMode.dark),
      );

      expect(theme, same(_light));
    });

    testWidgets('throws a FlutterError without a StratumThemeApplication', (
      tester,
    ) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            const _StatelessProbe().resolveTheme(context);
            return const SizedBox();
          },
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          contains('StratumThemeApplication.of() called'),
        ),
      );
    });
  });

  group('resolveColor', () {
    testWidgets('a null color gives the fallback and reads '
        'no theme', (tester) async {
      final color = await _readInBuild(
        tester,
        (context) =>
            const _StatelessProbe().resolveColor(context, _icon, _fallback),
      );

      expect(color, _fallback);
    });

    testWidgets('StratumStatefulWidget with a null color '
        'gives the fallback and reads no theme', (tester) async {
      final color = await _readInBuild(
        tester,
        (context) =>
            const _StatefulProbe().resolveColor(context, _icon, _fallback),
      );

      expect(color, _fallback);
    });

    testWidgets('blue in the icon group gives the '
        "theme's icon.color.blue", (tester) async {
      final color = await _readInBuild(
        tester,
        (context) =>
            const _StatelessProbe(color: ColorEnum.blue)
                .resolveColor(context, _icon, _fallback),
        wrap: _themed,
      );

      expect(color, _light.color.icon.color.blue);
    });

    testWidgets('a name the group lacks gives the '
        'fallback', (tester) async {
      final color = await _readInBuild(
        tester,
        (context) =>
            const _StatelessProbe(color: ColorEnum.blue)
                .resolveColor(context, (_) => const _NegativeOnly(), _fallback),
        wrap: _themed,
      );

      expect(color, _fallback);
    });

    testWidgets("a red named color draws the group's negative token", (
      tester,
    ) async {
      final color = await _readInBuild(
        tester,
        (context) =>
            const _StatelessProbe(color: ColorEnum.red)
                .resolveColor(context, _icon, _fallback),
        wrap: _themed,
      );

      expect(color, _light.color.icon.color.negative);
    });

    testWidgets('a group that gains a name resolves it with '
        'no change to the resolver', (tester) async {
      final color = await _readInBuild(
        tester,
        (context) =>
            const _StatelessProbe(color: ColorEnum.red)
                .resolveColor(context, (_) => const _NegativeOnly(), _fallback),
        wrap: _themed,
      );

      expect(color, _NegativeOnly.negative);
    });

    testWidgets('each group answers from its own tokens: gray in '
        'background, border, and icon, the fallback in text', (tester) async {
      final groups =
          <
            String,
            (StratumColorEnumTokens Function(StratumColorTokens), Color)
          >{
            'background': (
              (c) => c.background.color,
              _light.color.background.color.gray,
            ),
            'border': ((c) => c.border.color, _light.color.border.color.gray),
            'icon': (_icon, _light.color.icon.color.gray),
            'text': ((c) => c.text.color, _fallback),
          };

      for (final MapEntry(key: name, value: (group, expected))
          in groups.entries) {
        final color = await _readInBuild(
          tester,
          (context) =>
              const _StatelessProbe(color: ColorEnum.gray)
                  .resolveColor(context, group, _fallback),
          wrap: _themed,
        );

        expect(color, expected, reason: name);
      }
    });

    testWidgets("the component's themeMode picks the dark "
        'token', (tester) async {
      final color = await _readInBuild(
        tester,
        (context) => const _StatelessProbe(
          color: ColorEnum.blue,
          themeMode: ThemeMode.dark,
        ).resolveColor(context, _icon, _fallback),
        wrap: (child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child,
        ),
      );

      final dark = defaultThemeSet.dark!.color.icon.color.blue;
      expect(dark, isNot(defaultThemeSet.light.color.icon.color.blue));
      expect(color, dark);
    });

    testWidgets('StratumStatefulWidget resolves the same token', (
      tester,
    ) async {
      final color = await _readInBuild(
        tester,
        (context) =>
            const _StatefulProbe(color: ColorEnum.blue)
                .resolveColor(context, _icon, _fallback),
        wrap: _themed,
      );

      expect(color, _light.color.icon.color.blue);
    });
  });

  group('StratumStatefulWidget', () {
    test('has the same defaults as StratumStatelessWidget', () {
      expect(_props(const _StatefulProbe()), _props(const _StatelessProbe()));
    });

    testWidgets('resolveDefaultSize returns the given size', (tester) async {
      final size = await _readInBuild(
        tester,
        const _StatefulProbe(size: WidgetSize.extraHuge).resolveDefaultSize,
      );

      expect(size, WidgetSize.extraHuge);
    });

    testWidgets(
      'resolveDefaultSize falls back to the theme defaultWidgetSize',
      (tester) async {
        final size = await _readInBuild(
          tester,
          const _StatefulProbe().resolveDefaultSize,
          wrap: _themed,
        );

        expect(size, WidgetSize.small);
      },
    );

    testWidgets('a subclass that overrides resolveTheme sets '
        'the default size', (tester) async {
      final override = fakeTheme.copyWith(
        defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.extraHuge),
      );
      final probe = _StatefulThemeOverrideProbe(overrideTheme: override);

      final size = await _readInBuild(
        tester,
        probe.resolveDefaultSize,
        wrap: _themed,
      );

      expect(size, WidgetSize.extraHuge);
    });
  });
}
