import 'package:flutter/rendering.dart'
    show
        ColorFilterLayer,
        Layer,
        OpacityLayer,
        RenderAnimatedOpacity,
        RenderRepaintBoundary;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

/// The most a painted channel may differ from the Figma sample.
const _channelTolerance = 2;

/// The channel value Figma paints for the blue text token at the disabled
/// opacity in luminosity blend over white, sampled by hand.
const _figmaSample = 172;

const _boundaryKey = ValueKey<String>('boundary');

/// A white page with [child] in a boundary the pixel tests read back.
Widget _page(Widget child, {StratumThemeData? theme}) => themedHost(
  RepaintBoundary(
    key: _boundaryKey,
    child: ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: SizedBox(width: 40, height: 20, child: child),
    ),
  ),
  theme: theme,
);

/// [fakeTheme] with its disabled grayscale flag at [value].
StratumThemeData _themeGray({required bool value}) =>
    fakeTheme.copyWith(disabledGrayscale: value);

Widget _blueBox({
  bool disabled = true,
  bool dims = true,
  bool? grayscale,
  double? opacity,
  StratumThemeData? theme,
}) => _page(
  theme: theme,
  StratumDisabled(
    disabled: disabled,
    dims: dims,
    grayscale: grayscale,
    opacity: opacity,
    child: ColoredBox(
      color: fakeTheme.color.text.color.blue,
      child: const SizedBox(width: 40, height: 20),
    ),
  ),
);

/// The channels of the pixel at the middle of the boundary.
Future<List<int>> _centerPixel(WidgetTester tester) async {
  late List<int> channels;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundaryKey),
    );
    final image = await boundary.toImage();
    final data = (await image.toByteData())!;
    final index = (image.height ~/ 2 * image.width + image.width ~/ 2) * 4;
    channels = [for (var i = 0; i < 3; i++) data.getUint8(index + i)];
  });
  return channels;
}

int _count<T extends Layer>(WidgetTester tester) =>
    tester.layers.whereType<T>().length;

List<Type> _layerTypes(WidgetTester tester) => [
  for (final layer in tester.layers) layer.runtimeType,
];

RenderGrayLook _look(WidgetTester tester) =>
    tester.allRenderObjects.whereType<RenderGrayLook>().first;

/// The fade the subtree shows now: the product of every animated opacity.
double _fadeNow(WidgetTester tester) => tester.allRenderObjects
    .whereType<RenderAnimatedOpacity>()
    .toSet()
    .fold(1.0, (product, render) => product * render.opacity.value);

Duration _fadeDuration(WidgetTester tester) => durationOf(
  StratumThemeApplication.of(tester.element(find.byType(StratumDisabled)))
      .animation
      .defaultStyle,
);

class _Counting extends StatefulWidget {
  const new();

  @override
  State<_Counting> createState() => _CountingState();
}

class _CountingState extends State<_Counting> {
  static int inits = 0;

  @override
  void initState() {
    super.initState();
    inits++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

class _Button extends StratumStatelessWidget {
  const new({super.disabled});

  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 20);
}

class _StatefulButton extends StratumStatefulWidget {
  const new({super.disabled});

  @override
  State<_StatefulButton> createState() => _StatefulButtonState();
}

class _StatefulButtonState extends State<_StatefulButton> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 20);
}

void main() {
  group('StratumDisabled grayscale', () {
    testWidgets('a disabled grayscale subtree paints the luminance gray at '
        'the disabled opacity in one color filter layer', (tester) async {
      await tester.pumpWidget(_blueBox(grayscale: true));
      final blue = fakeTheme.color.text.color.blue;
      final luminance =
          0.3 * (blue.r * 255) + 0.59 * (blue.g * 255) + 0.11 * (blue.b * 255);
      final dim = fakeTheme.opacity.disabled;
      final expected = (luminance * dim + 255 * (1 - dim)).round();

      final pixel = await _centerPixel(tester);

      for (final channel in pixel) {
        expect(channel, closeTo(expected, _channelTolerance));
        expect(channel, closeTo(_figmaSample, _channelTolerance));
      }
      expect(_count<ColorFilterLayer>(tester), 1);
    });

    testWidgets('the color filter layer sits inside the layer that carries '
        'the fade', (tester) async {
      await tester.pumpWidget(_blueBox(grayscale: true));

      final filter = tester.layers.whereType<ColorFilterLayer>().single;
      Layer? parent = filter.parent;
      while (parent != null && parent is! OpacityLayer) {
        parent = parent.parent;
      }
      expect(parent, isA<OpacityLayer>());
    });

    testWidgets('an enabled subtree pushes no color filter layer and the '
        'layers of a wrapper with grayscale off', (tester) async {
      await tester.pumpWidget(_blueBox(disabled: false, grayscale: false));
      final plain = _layerTypes(tester);
      await tester.pumpWidget(_blueBox(disabled: false, grayscale: true));

      expect(_count<ColorFilterLayer>(tester), 0);
      expect(_layerTypes(tester), plain);
    });

    testWidgets('dims false pushes no color filter layer and the layers of a '
        'wrapper with grayscale off', (tester) async {
      await tester.pumpWidget(_blueBox(dims: false, grayscale: false));
      final plain = _layerTypes(tester);
      await tester.pumpWidget(_blueBox(dims: false, grayscale: true));

      expect(_count<ColorFilterLayer>(tester), 0);
      expect(_layerTypes(tester), plain);
    });

    testWidgets('grayscale false pushes no color filter layer', (tester) async {
      await tester.pumpWidget(_blueBox(grayscale: false));

      expect(_count<ColorFilterLayer>(tester), 0);
      expect(_count<OpacityLayer>(tester), 1);
    });

    testWidgets('grayscale null follows the theme flag', (tester) async {
      await tester.pumpWidget(_blueBox(theme: _themeGray(value: true)));
      await tester.pumpAndSettle();
      expect(_count<ColorFilterLayer>(tester), 1);

      await tester.pumpWidget(_blueBox(theme: _themeGray(value: false)));
      await tester.pumpAndSettle();
      expect(_count<ColorFilterLayer>(tester), 0);
    });

    testWidgets('a disabled wrapper with an opacity and no theme above builds '
        'with no gray', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: StratumDisabled(
            disabled: true,
            opacity: 0.4,
            child: SizedBox(width: 40, height: 20),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_count<ColorFilterLayer>(tester), 0);
    });

    testWidgets('grayscale false wins over a theme flag true, and grayscale '
        'true over a theme flag false', (tester) async {
      await tester.pumpWidget(
        _blueBox(grayscale: false, theme: _themeGray(value: true)),
      );
      await tester.pumpAndSettle();
      expect(_count<ColorFilterLayer>(tester), 0);

      await tester.pumpWidget(
        _blueBox(grayscale: true, theme: _themeGray(value: false)),
      );
      await tester.pumpAndSettle();
      expect(_count<ColorFilterLayer>(tester), 1);
    });

    testWidgets('a theme flag true grays a disabled wrapper with no grayscale '
        'of its own, and flipping the flag while disabled moves the gray', (
      tester,
    ) async {
      await tester.pumpWidget(_blueBox(theme: _themeGray(value: false)));
      await tester.pumpAndSettle();
      expect(_look(tester).gray, 0);

      await tester.pumpWidget(_blueBox(theme: _themeGray(value: true)));
      await tester.pump(_fadeDuration(tester) ~/ 2);
      expect(_look(tester).gray, inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(_look(tester).gray, 1);
      expect(_count<ColorFilterLayer>(tester), 1);

      await tester.pumpWidget(_blueBox(theme: _themeGray(value: false)));
      await tester.pump(_fadeDuration(tester) ~/ 2);
      expect(_look(tester).gray, inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(_look(tester).gray, 0);
    });

    testWidgets('an enabled wrapper with a theme flag true pushes no color '
        'filter layer', (tester) async {
      await tester.pumpWidget(
        _blueBox(disabled: false, theme: _themeGray(value: true)),
      );

      expect(_count<ColorFilterLayer>(tester), 0);
    });

    testWidgets('a component on either base, disabled, shows the theme '
        'flag gray through its base wrapper', (tester) async {
      final theme = _themeGray(value: true);
      await tester.pumpWidget(
        themedHost(const _Button(disabled: true), theme: theme),
      );
      expect(_count<ColorFilterLayer>(tester), 1);

      await tester.pumpWidget(
        themedHost(const _StatefulButton(disabled: true), theme: theme),
      );
      expect(_count<ColorFilterLayer>(tester), 1);
    });

    testWidgets('a disabled component on either base shows no gray through '
        'its base wrapper', (tester) async {
      await tester.pumpWidget(themedHost(const _Button(disabled: true)));
      expect(_count<ColorFilterLayer>(tester), 0);

      await tester.pumpWidget(
        themedHost(const _StatefulButton(disabled: true)),
      );
      expect(_count<ColorFilterLayer>(tester), 0);
    });

    testWidgets('a toggle moves gray and opacity together over the default '
        'duration, and a first build shows the end value', (tester) async {
      await tester.pumpWidget(_blueBox(disabled: false, grayscale: true));
      expect(_look(tester).gray, 0);
      await tester.pumpWidget(_blueBox(grayscale: true));
      await tester.pump(_fadeDuration(tester) ~/ 2);

      final dim = fakeTheme.opacity.disabled;
      expect(_look(tester).gray, inExclusiveRange(0, 1));
      expect(_fadeNow(tester), inExclusiveRange(dim, 1));

      await tester.pumpAndSettle();
      expect(_look(tester).gray, 1);
      expect(_fadeNow(tester), dim);

      await tester.pumpWidget(_blueBox(grayscale: true, opacity: 0.2));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _blueBox(disabled: false, grayscale: true, opacity: 0.2),
      );
      await tester.pumpAndSettle();
      expect(_look(tester).gray, 0);
      expect(_fadeNow(tester), 1);
    });

    testWidgets('an enabled wrapper holds no color filter layer after a '
        'disabled round trip and after a mid-fade reversal', (tester) async {
      await tester.pumpWidget(_blueBox(grayscale: true));
      await tester.pumpAndSettle();
      expect(_count<ColorFilterLayer>(tester), 1);
      await tester.pumpWidget(_blueBox(disabled: false, grayscale: true));
      await tester.pumpAndSettle();
      expect(_count<ColorFilterLayer>(tester), 0);

      await tester.pumpWidget(_blueBox(grayscale: true));
      await tester.pump(_fadeDuration(tester) ~/ 2);
      expect(_look(tester).gray, inExclusiveRange(0, 1));
      await tester.pumpWidget(_blueBox(disabled: false, grayscale: true));
      await tester.pumpAndSettle();
      expect(_look(tester).gray, 0);
      expect(_count<ColorFilterLayer>(tester), 0);
    });

    testWidgets('grayscale with opacity 1 draws gray with no fade, and a '
        'disabled gray child nested in it adds no second gray', (tester) async {
      await tester.pumpWidget(_blueBox(grayscale: true, opacity: 1));
      expect(_look(tester).gray, 1);
      expect(_fadeNow(tester), 1);
      expect(_count<ColorFilterLayer>(tester), 1);

      await tester.pumpWidget(
        _page(
          const StratumDisabled(
            disabled: true,
            grayscale: true,
            opacity: 1,
            child: StratumDisabled(
              disabled: true,
              grayscale: true,
              child: SizedBox(width: 40, height: 20),
            ),
          ),
        ),
      );
      final grayLooks = tester.allRenderObjects
          .whereType<RenderGrayLook>()
          .toSet()
          .where((look) => look.gray > 0);
      expect(grayLooks, hasLength(1));
      expect(_count<ColorFilterLayer>(tester), 1);
    });

    testWidgets('flipping grayscale while disabled keeps the fade at the '
        'disabled opacity and moves only the gray', (tester) async {
      await tester.pumpWidget(_blueBox(grayscale: false));
      await tester.pumpAndSettle();
      final dim = fakeTheme.opacity.disabled;
      expect(_fadeNow(tester), dim);

      await tester.pumpWidget(_blueBox(grayscale: true));
      await tester.pump(_fadeDuration(tester) ~/ 2);
      expect(_look(tester).gray, inExclusiveRange(0, 1));
      expect(_fadeNow(tester), closeTo(dim, 0.0001));

      await tester.pumpAndSettle();
      await tester.pumpWidget(_blueBox(grayscale: false));
      await tester.pump(_fadeDuration(tester) ~/ 2);
      expect(_look(tester).gray, inExclusiveRange(0, 1));
      expect(_fadeNow(tester), closeTo(dim, 0.0001));
    });

    testWidgets('a first build shows the end value with no animation', (
      tester,
    ) async {
      await tester.pumpWidget(_blueBox(grayscale: true));

      expect(_look(tester).gray, 1);
      expect(_fadeNow(tester), fakeTheme.opacity.disabled);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: the gray still moves with the opacity', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(_blueBox(disabled: false, grayscale: true));
      await tester.pumpWidget(_blueBox(grayscale: true));
      await tester.pump(_fadeDuration(tester) ~/ 2);

      expect(_look(tester).gray, inExclusiveRange(0, 1));
      expect(_fadeNow(tester), inExclusiveRange(fakeTheme.opacity.disabled, 1));
    });

    testWidgets('reduced motion: an app that disables animations still moves '
        'the gray', (tester) async {
      Widget host({required bool disabled}) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _blueBox(disabled: disabled, grayscale: true),
      );
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpWidget(host(disabled: true));
      await tester.pump(_fadeDuration(tester) ~/ 2);

      expect(_look(tester).gray, inExclusiveRange(0, 1));
      expect(_fadeNow(tester), inExclusiveRange(fakeTheme.opacity.disabled, 1));
    });

    testWidgets('a stateful child keeps its State across disabled toggles '
        'with grayscale on', (tester) async {
      _CountingState.inits = 0;
      Widget host({required bool disabled}) => _page(
        StratumDisabled(
          disabled: disabled,
          grayscale: true,
          child: const _Counting(),
        ),
      );
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpWidget(host(disabled: true));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpAndSettle();

      expect(_CountingState.inits, 1);
    });
  });
}
