import 'package:flutter_stratum_ui/src/animations/page_transition.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/behavior/scroll_behavior.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/config/window_size_yaml_name.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'default_theme_yaml.g.dart';

/// Hover overlay color of [fakeTheme].
const fakeHover = Color(0x11000000);

/// Press overlay color of [fakeTheme].
const fakeActive = Color(0x22000000);

/// The `border.color.brand` color of [fakeTheme].
const fakeRing = Color(0xFF0000FF);

/// The text color a [fakeStratumTheme] gives each [FontColor]; the three
/// brand roles share `text.color.brand`.
const fakeTextColors = <FontColor, Color>{
  FontColor.brandPrimary: Color(0xFF0000A1),
  FontColor.brandSecondary: Color(0xFF0000A1),
  FontColor.brandTertiary: Color(0xFF0000A1),
  FontColor.primary: Color(0xFF000001),
  FontColor.primaryInverse: Color(0xFF000002),
  FontColor.primaryOnColor: Color(0xFF000003),
  FontColor.secondary: Color(0xFF000004),
  FontColor.secondaryInverse: Color(0xFF000005),
  FontColor.tertiary: Color(0xFF000006),
  FontColor.tertiaryInverse: Color(0xFF000007),
};

/// The package default `theme.yaml`, from the generated copy
/// [defaultThemeYaml]; the `@TestOn('vm')` guard in
/// `default_theme_yaml_test.dart` pins the copy equal to the file.
const String defaultThemeSource = defaultThemeYaml;

/// The package default theme, parsed once per test file.
final StratumThemeConfig defaultThemeConfig = StratumThemeConfig.parse(
  base: const StratumThemeSource(
    id: 'stratum-default',
    folder: 'packages/flutter_stratum_ui/assets/themes/default',
    yaml: defaultThemeSource,
  ),
);

/// The four theme data of [defaultThemeConfig].
final StratumThemeSet defaultThemeSet = StratumThemeSet.fromConfig(
  defaultThemeConfig,
);

/// The package default's light data with the overlay, ring, and text
/// colors the tests check laid over its color set.
StratumThemeData fakeStratumTheme({
  Color hover = fakeHover,
  Color active = fakeActive,
  ScrollBehavior scrollBehavior = const StratumScrollBehavior(),
  ScrollPhysics physics = const ClampingScrollPhysics(),
  StratumTypography? typography,
}) {
  final base = defaultThemeSet.light.copyWith(
    color: StratumColorTokens.fromMap({
      ...defaultThemeConfig.color.light,
      'state.hover': hover,
      'state.press': active,
      'border.color.brand': fakeRing,
      'text.color.brand': fakeTextColors[FontColor.brandPrimary]!,
      'text.default.primary': fakeTextColors[FontColor.primary]!,
      'text.default.primary-inverse': fakeTextColors[FontColor.primaryInverse]!,
      'text.default.primary-on-color':
          fakeTextColors[FontColor.primaryOnColor]!,
      'text.default.secondary': fakeTextColors[FontColor.secondary]!,
      'text.default.secondary-inverse':
          fakeTextColors[FontColor.secondaryInverse]!,
      'text.default.tertiary': fakeTextColors[FontColor.tertiary]!,
      'text.default.tertiary-inverse':
          fakeTextColors[FontColor.tertiaryInverse]!,
    }),
    scrollBehavior: scrollBehavior,
    physics: physics,
  );
  return typography == null ? base : base.copyWith(typography: typography);
}

/// The default theme of [themedHost].
final StratumThemeData fakeTheme = fakeStratumTheme();

/// The `animation.transition` config that names [type] for every window
/// size, and [sizes]' type for the window sizes it names.
Map<String, String> transitionsOf(
  ScreenTransitionType type, {
  Map<WindowSize, ScreenTransitionType> sizes = const {},
}) => {
  for (final size in WindowSize.values)
    size.yamlName: (sizes[size] ?? type).name,
};

/// [theme], else [fakeTheme], with its `fast` level at [fast], its `slow`
/// level at [slow], its `normal` level at [normal] when given, [standard] as
/// its standard curve, [transitions] as its `animation.transition` config,
/// else the package default's, and [transitionLevel] as the level its page
/// transitions take, else the package default's, and [curves] over its named
/// curves; every other animation value is the package default's.
StratumThemeData motionTheme({
  Duration fast = const Duration(milliseconds: 77),
  Duration slow = const Duration(milliseconds: 333),
  Duration? normal,
  StratumCurve standard = const StratumNamedCurve('easeInOutSine'),
  StratumThemeData? theme,
  Map<String, String>? transitions,
  String? transitionLevel,
  Map<String, StratumCurve> curves = const {},
}) {
  final config = defaultThemeConfig.animation;
  return (theme ?? fakeTheme).copyWith(
    animation: StratumAnimation.fromConfig(
      StratumAnimationConfig(
        durations: {
          ...config.durations,
          'fast': fast,
          'slow': slow,
          'normal': ?normal,
        },
        defaultLevel: config.defaultLevel,
        transitionLevel: transitionLevel ?? config.transitionLevel,
        reverseRatio: config.reverseRatio,
        curves: {...config.curves, 'standard': standard, ...curves},
        transitions: transitions ?? config.transitions,
      ),
    ),
  );
}

/// Places [child] in a [Center] under a [StratumThemeApplication] of
/// [theme], else [fakeTheme], a [Directionality], and an [Overlay], where a
/// tooltip or another overlay of [child] opens.
Widget themedHost(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) {
  return StratumThemeApplication(
    themes: StratumThemeSet(light: theme ?? fakeTheme),
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: textDirection,
      child: _OverlayHost(child: Center(child: child)),
    ),
  );
}

/// An [Overlay] whose one entry shows the latest [child], so a second
/// `pumpWidget` updates what it holds in place, keeping its State.
class _OverlayHost extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_OverlayHost> createState() => _OverlayHostState();
}

class _OverlayHostState extends State<_OverlayHost> {
  late final OverlayEntry _entry = OverlayEntry(builder: (_) => widget.child);

  @override
  void didUpdateWidget(_OverlayHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry.markNeedsBuild();
  }

  @override
  void dispose() {
    _entry
      ..remove()
      ..dispose();
    super.dispose();
  }

  // No clip, so a test that counts clip layers sees only its subject's.
  @override
  Widget build(BuildContext context) =>
      Overlay(clipBehavior: Clip.none, initialEntries: [_entry]);
}
