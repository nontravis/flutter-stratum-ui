import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/box_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/components/common/model/ink_well/stratum_ink_well_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/rendered_pixels.dart';

const _content = SizedBox(width: 40, height: 20);

/// Smaller than every platform's minimum tap target.
const _small = SizedBox(width: 20, height: 20);

void _noop() {}

/// Runs [body] with [defaultTargetPlatform] overridden to [platform],
/// restored before this returns so the test framework's invariant check,
/// which runs ahead of a widget test's own `addTearDown` queue, never sees
/// it still set.
Future<void> _withTargetPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// The smallest [BoxLayout]: its content is a fixed box.
class _Layout extends BoxLayout {
  const new({
    super.style,
    super.ratio,
    super.rotate,
    super.transform,
    super.transformAlignment,
    super.keepAlive,
    super.repaintBoundary,
    super.semantics,
    super.onEndAnimate,
    super.interaction,
    super.scroll,
    this.axis = Axis.vertical,
  });

  final Axis axis;

  @override
  Axis get scrollDirection => axis;

  @override
  Widget buildContent(BuildContext context) => _content;
}

Finder _inLayout(Finder matching) {
  return find.descendant(of: find.byType(_Layout), matching: matching);
}

/// Sizes the test view to [size], reset after the test; a mid-test resize
/// sets `tester.view.physicalSize` again and pumps, so `WindowSizeScope`
/// reads the new size.
void _view(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A [BoxLayout] that counts its [buildContent] calls.
class _CountingLayout extends BoxLayout {
  const new({super.style, required this.builds});

  final _Builds builds;

  @override
  Widget buildContent(BuildContext context) {
    builds.count++;
    return _content;
  }
}

class _Builds {
  int count = 0;
}

/// A component probe: a default style of 16 px padding and a fill with a
/// desktop override of 32 px padding, and an instance custom style layered
/// over it, as a Stratum component builds its box.
class _ProbeButton extends StratumStatelessWidget {
  const new({this.customStyle});

  static final WidgetStyle defaultStyle = const WidgetStyle(
    padding: EdgeInsets.all(16),
    backgroundColor: Color(0xFF0000FF),
  ).at(desktop: const WidgetStyle(padding: EdgeInsets.all(32)));

  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    return ContainerLayout(
      style: defaultStyle.merge(customStyle),
      child: _content,
    );
  }
}

const _red = Color(0xFFFF0000);
const _white = Color(0xFFFFFFFF);
const _rowKey = Key('row');
const _boundaryKey = Key('boundary');
const _r8 = Radius.circular(8);

/// [body] in a modal layout with 40 px corners whose white surface pads its
/// slots by [padding], inside a repaint boundary for pixel reads.
Widget _inModal(
  Widget body, {
  double padding = 12,
  BorderRadiusGeometry corners = const BorderRadius.all(Radius.circular(40)),
  TextDirection textDirection = TextDirection.ltr,
  double? surfaceHeight,
}) {
  return RepaintBoundary(
    key: _boundaryKey,
    child: themedHost(
      textDirection: textDirection,
      ModalLayout(
        style: ModalLayoutStyle.modal,
        showClose: false,
        scrollBody: false,
        borderRadius: corners,
        customStyle: ModalLayoutCustomStyle(
          surface: WidgetStyle(
            height: surfaceHeight,
            padding: EdgeInsets.all(padding),
            backgroundColor: _white,
          ),
        ),
        body: body,
      ),
    ),
  );
}

/// Pumps [modal] and the one frame after it, which paints what its first
/// layout settled.
Future<void> _pumpModal(WidgetTester tester, Widget modal) async {
  await tester.pumpWidget(modal);
  await tester.pump();
}

/// A red row [width] wide with an 8 px radius, a border, and its own clip,
/// at the start of its slot.
Widget _row({
  Key key = _rowKey,
  double width = 100,
  double height = 64,
  double? rotate,
  Matrix4? transform,
  Widget? child,
}) {
  return Align(
    alignment: AlignmentDirectional.topStart,
    child: ContainerLayout(
      key: key,
      rotate: rotate,
      transform: transform,
      style: WidgetStyle(
        width: width,
        height: child == null ? height : null,
        backgroundColor: _red,
        borderRadius: const BorderRadius.all(_r8),
        border: Border.all(color: const Color(0xFF000000), width: 2),
        clipBehavior: Clip.antiAlias,
      ),
      child: child,
    ),
  );
}

/// The painted rect of the modal surface.
Rect _surfaceRect(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find
            .descendant(
              of: find.byType(ModalLayout),
              matching: find.byType(AnimatedStyledBox),
            )
            .first,
        matching: find.byType(DecoratedBox),
      )
      .first,
);

/// Every rounded rect [box] paints, in paint order: fills, the outer edge of
/// borders, and clips.
List<RRect> _paintedRRects(WidgetTester tester, Finder box) {
  final found = <RRect>[];
  expect(
    tester.renderObject(box),
    paints..everything((method, arguments) {
      if (method == #drawRRect ||
          method == #drawDRRect ||
          method == #clipRRect) {
        found.add(arguments[0] as RRect);
      }
      return true;
    }),
  );
  return found;
}

/// [size] rounded by [topLeft] and [topRight] at the top and 8 px at the
/// bottom.
RRect _bent(Size size, {Radius topLeft = _r8, Radius topRight = _r8}) =>
    RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: topLeft,
      topRight: topRight,
      bottomLeft: _r8,
      bottomRight: _r8,
    );

/// The color of the pixel at [at] in the modal's repaint boundary, as the
/// last frame painted it.
Future<Color> _pixelAt(WidgetTester tester, Offset at) async {
  final pixels = await pixelsOf(tester, find.byKey(_boundaryKey));
  final i = (at.dy.floor() * pixels.width + at.dx.floor()) * 4;
  return Color.fromARGB(
    pixels.rgba[i + 3],
    pixels.rgba[i],
    pixels.rgba[i + 1],
    pixels.rgba[i + 2],
  );
}

void main() {
  group('BoxLayout bare tier', () {
    testWidgets('builds no AnimatedStyledBox and no StatefulElement', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(const _Layout()));

      expect(find.byType(AnimatedStyledBox), findsNothing);
      expect(
        _inLayout(find.byElementPredicate((e) => e is StatefulElement)),
        findsNothing,
      );
      expect(tester.getSize(find.byType(_Layout)), const Size(40, 20));
    });

    testWidgets('semantics, repaintBoundary, and keepAlive stay bare', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const _Layout(
            semantics: SemanticsProperties(label: 'box'),
            repaintBoundary: true,
            keepAlive: true,
          ),
        ),
      );

      expect(find.byType(AnimatedStyledBox), findsNothing);
      expect(_inLayout(find.byType(RepaintBoundary)), findsOneWidget);
      expect(find.bySemanticsLabel('box'), findsOneWidget);
    });
  });

  group('BoxLayout box tier', () {
    final rules = <String, _Layout>{
      'style': const _Layout(style: WidgetStyle()),
      'ratio': const _Layout(ratio: 2),
      'rotate': const _Layout(rotate: 0),
      'transform': _Layout(transform: Matrix4.identity()),
      'interaction': const _Layout(interaction: Interaction()),
      'scroll': const _Layout(scroll: Scroll()),
    };
    for (final MapEntry(key: name, value: layout) in rules.entries) {
      testWidgets('$name alone builds the box', (tester) async {
        await tester.pumpWidget(themedHost(layout));

        expect(find.byType(AnimatedStyledBox), findsOneWidget);
      });
    }

    testWidgets('ratio, transform, and transformAlignment reach the box', (
      tester,
    ) async {
      final matrix = Matrix4.identity()..scaleByDouble(2.0, 2.0, 2.0, 1.0);
      await tester.pumpWidget(
        themedHost(
          _Layout(
            style: const WidgetStyle(),
            ratio: 2,
            transform: matrix,
            transformAlignment: Alignment.topLeft,
          ),
        ),
      );

      final box = tester.widget<AnimatedStyledBox>(
        find.byType(AnimatedStyledBox),
      );
      expect(box.ratio, 2);
      expect(box.transform, matrix);
      expect(box.transformAlignment, Alignment.topLeft);
    });

    testWidgets('a ratio of 0 reaches the box as null', (tester) async {
      await tester.pumpWidget(
        themedHost(const _Layout(style: WidgetStyle(), ratio: 0)),
      );

      expect(
        tester.widget<AnimatedStyledBox>(find.byType(AnimatedStyledBox)).ratio,
        isNull,
      );
    });

    testWidgets('wraps from outside in: keepAlive, repaint, rotate', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(),
            rotate: 90,
            repaintBoundary: true,
            keepAlive: true,
          ),
        ),
      );

      final box = find.byType(AnimatedStyledBox);
      final rotate = find.ancestor(of: box, matching: find.byType(Transform));
      final repaint = _inLayout(find.byType(RepaintBoundary));
      expect(rotate, findsOneWidget);
      expect(repaint, findsOneWidget);
      expect(find.ancestor(of: rotate, matching: repaint), findsOneWidget);
    });

    testWidgets('the semantic rect equals the box '
        'and excludes the margin', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(
              width: 40,
              height: 20,
              margin: EdgeInsets.all(8),
            ),
            semantics: SemanticsProperties(label: 'box'),
          ),
        ),
      );

      expect(tester.getSize(find.byType(_Layout)), const Size(56, 36));
      final node = tester.getSemantics(find.bySemanticsLabel('box'));
      expect(node.rect.size, const Size(40, 20));
      handle.dispose();
    });

    testWidgets('the semantic rect rotates with the box', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(width: 40, height: 20),
            rotate: 90,
            semantics: SemanticsProperties(label: 'box'),
          ),
        ),
      );

      final node = tester.getSemantics(find.bySemanticsLabel('box'));
      final rotated = MatrixUtils.transformRect(node.transform!, node.rect);
      // A 90-degree rotation swaps width and height; the ambient view scale
      // cancels out of the ratio, so this holds whatever that scale is.
      expect(rotated.width / rotated.height, closeTo(20 / 40, 1e-9));
      handle.dispose();
    });

    testWidgets('an interaction without callbacks adds no tap surface', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const _Layout(interaction: Interaction())),
      );

      expect(find.byType(StratumInkWell), findsNothing);
    });

    final surfaces = <String, Interaction>{
      'onTap': const Interaction(onTap: _noop),
      'onDoubleTap': const Interaction(onDoubleTap: _noop),
      'onLongPress': const Interaction(onLongPress: _noop),
      'onSecondaryTap': const Interaction(onSecondaryTap: _noop),
      'onHover': Interaction(onHover: (_) {}),
      'onHighlightChanged': Interaction(onHighlightChanged: (_) {}),
      'onFocusChange': Interaction(onFocusChange: (_) {}),
      'shortcuts': const Interaction(
        shortcuts: {SingleActivator(LogicalKeyboardKey.keyA): _noop},
      ),
    };
    for (final MapEntry(key: name, value: interaction) in surfaces.entries) {
      testWidgets('$name builds the tap surface', (tester) async {
        await tester.pumpWidget(themedHost(_Layout(interaction: interaction)));

        expect(find.byType(StratumInkWell), findsOneWidget);
      });
    }

    testWidgets('hands every interaction field to the tap surface', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      void hover(bool value) {}
      void highlight(bool value) {}
      void focus(bool value) {}
      void doubleTap() {}
      void longPress() {}
      void secondaryTap() {}
      const label = SemanticsProperties(label: 'box');
      // Wrapped so freezed's generated getter (`_shortcuts is
      // EqualUnmodifiableMapView`) hands this exact view back unchanged,
      // keeping the `same()` pin below true.
      final shortcuts = EqualUnmodifiableMapView({
        const SingleActivator(LogicalKeyboardKey.keyA): _noop,
      });
      await tester.pumpWidget(
        themedHost(
          _Layout(
            style: const WidgetStyle(
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
            semantics: label,
            interaction: Interaction(
              onTap: _noop,
              onDoubleTap: doubleTap,
              onLongPress: longPress,
              onSecondaryTap: secondaryTap,
              onHover: hover,
              onHighlightChanged: highlight,
              mouseCursor: SystemMouseCursors.grab,
              enableFeedback: false,
              tapTargetSize: TapTargetSize.shrinkWrap,
              disabledPressAnimation: true,
              focusNode: node,
              focusType: FocusType.focused,
              showFocusOnPrimary: false,
              canRequestFocus: false,
              autofocus: true,
              onFocusChange: focus,
              disabled: true,
              statesController: states,
              excludeFromSemantics: true,
              secondaryTapSemanticsLabel: 'Options',
              shortcuts: shortcuts,
            ),
          ),
        ),
      );

      final ink = tester.widget<StratumInkWell>(find.byType(StratumInkWell));
      expect(ink.onTap, _noop);
      expect(ink.onDoubleTap, doubleTap);
      expect(ink.onLongPress, longPress);
      expect(ink.onSecondaryTap, secondaryTap);
      expect(ink.onHover, hover);
      expect(ink.onHighlightChanged, highlight);
      expect(ink.mouseCursor, SystemMouseCursors.grab);
      expect(ink.enableFeedback, isFalse);
      expect(ink.tapTargetSize, TapTargetSize.shrinkWrap);
      expect(ink.disabledPressAnimation, isTrue);
      expect(ink.focusNode, same(node));
      expect(ink.focusType, FocusType.focused);
      expect(ink.showFocusOnPrimary, isFalse);
      expect(ink.canRequestFocus, isFalse);
      expect(ink.autofocus, isTrue);
      expect(ink.onFocusChange, focus);
      expect(ink.disabled, isTrue);
      expect(ink.statesController, same(states));
      expect(ink.excludeFromSemantics, isTrue);
      expect(ink.secondaryTapSemanticsLabel, 'Options');
      expect(ink.shortcuts, same(shortcuts));
      expect(ink.semantics, same(label));
      expect(ink.borderRadius, const BorderRadius.all(Radius.circular(6)));
    });

    testWidgets(
      'target size: tapTargetSize forwards to the tap surface, growing the '
      'footprint by default and keeping it with shrinkWrap',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          await tester.pumpWidget(
            themedHost(
              const ContainerLayout(
                interaction: Interaction(onTap: _noop),
                child: _small,
              ),
            ),
          );

          expect(
            tester.getSize(find.byType(StratumInkWell)),
            const Size(48, 48),
          );

          await tester.pumpWidget(
            themedHost(
              const ContainerLayout(
                interaction: Interaction(
                  onTap: _noop,
                  tapTargetSize: TapTargetSize.shrinkWrap,
                ),
                child: _small,
              ),
            ),
          );

          expect(
            tester.getSize(find.byType(StratumInkWell)),
            const Size(20, 20),
          );
        });
      },
    );

    testWidgets('interaction.customStyle forwards to the '
        'tap surface', (tester) async {
      const style = StratumInkWellStyle(
        focus: StratumFocusBorderStyle(width: WidgetStatePropertyAll(4)),
      );
      await tester.pumpWidget(
        themedHost(
          const ContainerLayout(
            interaction: Interaction(onTap: _noop, customStyle: style),
            child: SizedBox(width: 40, height: 20),
          ),
        ),
      );

      expect(
        tester.widget<StratumInkWell>(find.byType(StratumInkWell)).customStyle,
        style,
      );
    });

    testWidgets("an interaction animates a style over the theme's "
        'fast level by default', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(width: 40),
            interaction: Interaction(),
          ),
          theme: motionTheme(),
        ),
      );

      final style = tester
          .widget<AnimatedStyledBox>(find.byType(AnimatedStyledBox))
          .style
          ?.animationStyle;
      expect(style?.duration, const Duration(milliseconds: 77));
      expect(style?.reverseDuration, const Duration(microseconds: 49280));
      expect(style?.curve, Curves.easeInOutSine);
    });

    testWidgets('with no theme above it takes the package '
        "default's fast level", (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: _Layout(
            style: WidgetStyle(width: 40),
            interaction: Interaction(),
          ),
        ),
      );

      expect(
        tester
            .widget<AnimatedStyledBox>(find.byType(AnimatedStyledBox))
            .style
            ?.animationStyle,
        StratumAnimation.packageDefault.fast,
      );
    });

    testWidgets('under reduced motion the default timing still comes '
        'from the theme', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(width: 40),
            interaction: Interaction(),
          ),
          theme: motionTheme(),
        ),
      );

      expect(
        tester
            .widget<AnimatedStyledBox>(find.byType(AnimatedStyledBox))
            .style
            ?.animationStyle
            ?.duration,
        const Duration(milliseconds: 77),
      );
    });

    testWidgets("an interaction keeps the style's own animation", (
      tester,
    ) async {
      const own = AnimationStyle(duration: Duration(milliseconds: 300));
      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(animationStyle: own),
            interaction: Interaction(),
          ),
        ),
      );

      final box = tester.widget<AnimatedStyledBox>(
        find.byType(AnimatedStyledBox),
      );
      expect(box.style?.animationStyle, own);
    });

    testWidgets('onEndAnimate fires once under the fast default', (
      tester,
    ) async {
      var ends = 0;
      Widget build(Color color) => themedHost(
        _Layout(
          style: WidgetStyle(backgroundColor: color),
          interaction: const Interaction(),
          onEndAnimate: () => ends++,
        ),
      );

      await tester.pumpWidget(build(const Color(0xFFFF0000)));
      await tester.pumpWidget(build(const Color(0xFF0000FF)));
      await tester.pumpAndSettle();

      expect(ends, 1);
    });

    testWidgets('onEndAnimate reaches only an animated style', (tester) async {
      await tester.pumpWidget(
        themedHost(const _Layout(style: WidgetStyle(), onEndAnimate: _noop)),
      );
      expect(
        tester.widget<AnimatedStyledBox>(find.byType(AnimatedStyledBox)).onEnd,
        isNull,
      );

      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(
              animationStyle: AnimationStyle(
                duration: Duration(milliseconds: 100),
              ),
            ),
            onEndAnimate: _noop,
          ),
        ),
      );
      expect(
        tester.widget<AnimatedStyledBox>(find.byType(AnimatedStyledBox)).onEnd,
        _noop,
      );
    });

    testWidgets('16 px padding with a desktop '
        'override of 32 px places the child 32 px from the box edge on '
        'desktop', (tester) async {
      _view(tester, const Size(1300, 800));

      await tester.pumpWidget(
        themedHost(
          _Layout(
            style: const WidgetStyle(padding: EdgeInsets.all(16))
                .at(desktop: const WidgetStyle(padding: EdgeInsets.all(32))),
          ),
        ),
      );

      expect(
        tester.getTopLeft(_inLayout(find.byType(SizedBox)).first),
        tester.getTopLeft(find.byType(_Layout)) + const Offset(32, 32),
      );
    });

    testWidgets('only a desktop override, on mobile, shows the '
        'base', (tester) async {
      _view(tester, const Size(400, 800));

      await tester.pumpWidget(
        themedHost(
          _Layout(
            style: const WidgetStyle(padding: EdgeInsets.all(16))
                .at(desktop: const WidgetStyle(padding: EdgeInsets.all(32))),
          ),
        ),
      );

      final box = tester.widget<AnimatedStyledBox>(
        find.byType(AnimatedStyledBox),
      );
      expect(box.style?.padding, const EdgeInsets.all(16));
      expect(box.style?.hasWindowOverrides, isFalse);
    });

    testWidgets('widening a desktop window '
        'from 1300 to 1500 px does not rebuild the box', (tester) async {
      _view(tester, const Size(1300, 800));
      final builds = _Builds();

      await tester.pumpWidget(
        WindowSizeScope(
          child: themedHost(
            _CountingLayout(
              style: const WidgetStyle(padding: EdgeInsets.all(16))
                  .at(desktop: const WidgetStyle(padding: EdgeInsets.all(32))),
              builds: builds,
            ),
          ),
        ),
      );
      expect(builds.count, 1);

      tester.view.physicalSize = const Size(1500, 800);
      await tester.pump();

      expect(builds.count, 1);
    });

    testWidgets('a style with no overrides '
        'builds with no WindowSizeScope above', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: _Layout(style: WidgetStyle(padding: EdgeInsets.all(16))),
        ),
      );

      expect(find.byType(AnimatedStyledBox), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a style with overrides '
        'and no WindowSizeScope above throws the scope error, which '
        'names how to wrap the app', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: _Layout(
            style: const WidgetStyle(padding: EdgeInsets.all(16))
                .at(desktop: const WidgetStyle(padding: EdgeInsets.all(32))),
          ),
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          allOf(contains('No WindowSizeScope found'), contains('Wrap the app')),
        ),
      );
    });

    testWidgets('an instance customStyle that sets only a new '
        'fill, over a component default of 16 px padding, a fill, and a '
        'desktop override of 32 px padding, shows the new fill with 32 px '
        'padding on desktop', (tester) async {
      _view(tester, const Size(1300, 800));

      await tester.pumpWidget(
        themedHost(
          const _ProbeButton(
            customStyle: WidgetStyle(backgroundColor: Color(0xFF00FF00)),
          ),
        ),
      );

      final box = tester.widget<AnimatedStyledBox>(
        find.byType(AnimatedStyledBox),
      );
      expect(box.style?.backgroundColor, const Color(0xFF00FF00));
      expect(box.style?.padding, const EdgeInsets.all(32));
      expect(box.style?.hasWindowOverrides, isFalse);
    });

    testWidgets('reduced motion: crossing to a smaller window size jumps '
        'the padding under reduced motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      _view(tester, const Size(1300, 800));

      await tester.pumpWidget(
        themedHost(
          _Layout(
            style: const WidgetStyle(padding: EdgeInsets.all(16))
                .at(desktop: const WidgetStyle(padding: EdgeInsets.all(32))),
          ),
        ),
      );
      expect(
        tester.getTopLeft(_inLayout(find.byType(SizedBox)).first),
        tester.getTopLeft(find.byType(_Layout)) + const Offset(32, 32),
      );

      tester.view.physicalSize = const Size(800, 600);
      await tester.pump();

      expect(
        tester.getTopLeft(_inLayout(find.byType(SizedBox)).first),
        tester.getTopLeft(find.byType(_Layout)) + const Offset(16, 16),
      );
    });
  });

  group('BoxLayout scroll', () {
    testWidgets('scrolls inside the box along '
        'scrollDirection', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const _Layout(
            style: WidgetStyle(backgroundColor: Color(0xFFFFFFFF)),
            scroll: Scroll(),
            axis: Axis.horizontal,
          ),
        ),
      );

      final scroll = find.byType(SingleChildScrollView);
      expect(
        find.ancestor(of: scroll, matching: find.byType(AnimatedStyledBox)),
        findsOneWidget,
      );
      expect(
        tester.widget<SingleChildScrollView>(scroll).scrollDirection,
        Axis.horizontal,
      );
      expect(
        find.ancestor(of: scroll, matching: find.byType(ScrollConfiguration)),
        findsWidgets,
      );
    });

    testWidgets('a null scroll builds no scroll view', (tester) async {
      await tester.pumpWidget(themedHost(const _Layout(style: WidgetStyle())));

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byType(ScrollFrame), findsNothing);
    });

    testWidgets('every Scroll field reaches the scroll view', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      const physics = BouncingScrollPhysics();
      await tester.pumpWidget(
        themedHost(
          _Layout(
            scroll: Scroll(
              direction: Axis.horizontal,
              reverse: true,
              controller: controller,
              primary: false,
              physics: physics,
              showScrollbar: false,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              restorationId: 'box',
            ),
          ),
        ),
      );

      final view = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(view.scrollDirection, Axis.horizontal);
      expect(view.reverse, isTrue);
      expect(view.controller, same(controller));
      expect(view.primary, isFalse);
      expect(view.physics, same(physics));
      expect(
        view.keyboardDismissBehavior,
        ScrollViewKeyboardDismissBehavior.onDrag,
      );
      expect(view.restorationId, 'box');
      expect(
        tester.widget<ScrollFrame>(find.byType(ScrollFrame)).showScrollbar,
        isFalse,
      );
    });

    testWidgets('scroll.physics applies on top of the theme', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 100,
            height: 100,
            child: ColumnLayout(
              scroll: Scroll(physics: BouncingScrollPhysics()),
              children: [SizedBox(height: 500)],
            ),
          ),
        ),
      );

      final types = <Type>[];
      for (
        ScrollPhysics? physics = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .physics;
        physics != null;
        physics = physics.parent
      ) {
        types.add(physics.runtimeType);
      }
      expect(
        types,
        containsAll([BouncingScrollPhysics, ClampingScrollPhysics]),
      );
    });

    final horizontal = <String, Widget>{
      'ContainerLayout': const ContainerLayout(
        scroll: Scroll(direction: Axis.horizontal),
        child: SizedBox(width: 500, height: 20),
      ),
      'StackLayout': const StackLayout(
        scroll: Scroll(direction: Axis.horizontal),
        children: [SizedBox(width: 500, height: 20)],
      ),
    };
    for (final MapEntry(key: name, value: layout) in horizontal.entries) {
      testWidgets('direction: Axis.horizontal scrolls a $name sideways', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(SizedBox(width: 100, height: 50, child: layout)),
        );

        expect(
          tester
              .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
              .scrollDirection,
          Axis.horizontal,
        );
        expect(
          tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position
              .maxScrollExtent,
          400,
        );
      });
    }

    final dialogs = <String, Widget>{
      'StackLayout': const StackLayout(
        scroll: Scroll(),
        children: [SizedBox(width: 200, height: 40)],
      ),
      'WrapLayout': const WrapLayout(
        scroll: Scroll(),
        children: [SizedBox(width: 200, height: 40)],
      ),
      'ColumnLayout': const ColumnLayout(
        scroll: Scroll(),
        children: [SizedBox(width: 200, height: 40)],
      ),
    };
    for (final MapEntry(key: name, value: layout) in dialogs.entries) {
      testWidgets('a scrolling $name lays out inside AlertDialog content', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(home: AlertDialog(content: layout)),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(SingleChildScrollView), findsOneWidget);
      });
    }

    testWidgets('ratio with scroll shapes the frame and scrolls the '
        'content', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 320,
            child: ColumnLayout(
              ratio: 16 / 9,
              style: WidgetStyle(backgroundColor: Color(0xFFFFFFFF)),
              scroll: Scroll(),
              children: [SizedBox(height: 600)],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ColumnLayout)), const Size(320, 180));
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .maxScrollExtent,
        420,
      );
    });

    // The tap-surface focus rule: not disabled,
    // canRequestFocus, a focus type other than none, and an activation
    // callback or a shortcut. The box gives up its own Tab stop exactly when
    // it holds.
    const shortcut = {SingleActivator(LogicalKeyboardKey.keyA): _noop};
    for (final (name, surfaceStop, interaction)
        in <(String, bool, Interaction Function(FocusNode))>[
          ('onTap', true, (n) => Interaction(onTap: _noop, focusNode: n)),
          (
            'onDoubleTap',
            true,
            (n) => Interaction(onDoubleTap: _noop, focusNode: n),
          ),
          (
            'onLongPress',
            true,
            (n) => Interaction(onLongPress: _noop, focusNode: n),
          ),
          (
            'onSecondaryTap',
            true,
            (n) => Interaction(onSecondaryTap: _noop, focusNode: n),
          ),
          (
            'shortcuts only',
            true,
            (n) => Interaction(shortcuts: shortcut, focusNode: n),
          ),
          (
            'onHover only',
            false,
            (n) => Interaction(onHover: (_) {}, focusNode: n),
          ),
          (
            'disabled',
            false,
            (n) => Interaction(onTap: _noop, disabled: true, focusNode: n),
          ),
          (
            'disabled shortcuts',
            false,
            (n) =>
                Interaction(shortcuts: shortcut, disabled: true, focusNode: n),
          ),
          (
            'canRequestFocus false',
            false,
            (n) =>
                Interaction(onTap: _noop, canRequestFocus: false, focusNode: n),
          ),
          (
            'FocusType.none',
            false,
            (n) => Interaction(
              onTap: _noop,
              focusType: FocusType.none,
              focusNode: n,
            ),
          ),
        ]) {
      testWidgets('(pin) a scrolling box with $name has one Tab stop, the '
          '${surfaceStop ? 'tap surface' : 'box itself'}', (tester) async {
        final surface = FocusNode(debugLabel: 'surface');
        addTearDown(surface.dispose);
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              height: 10,
              child: _Layout(
                style: const WidgetStyle(),
                scroll: const Scroll(),
                interaction: interaction(surface),
              ),
            ),
          ),
        );

        final stops = [
          for (final node
              in FocusManager.instance.rootScope.traversalDescendants)
            if (node is! FocusScopeNode) node,
        ];
        expect(stops, hasLength(1));
        expect(
          stops.single.debugLabel,
          surfaceStop ? 'surface' : 'ScrollFocus',
        );
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }

    testWidgets('a box that fits takes focus from its tap surface when the '
        'tap is disabled', (tester) async {
      final surface = FocusNode(debugLabel: 'surface');
      addTearDown(surface.dispose);
      Widget build(VoidCallback? onTap) => themedHost(
        _Layout(
          style: const WidgetStyle(),
          scroll: const Scroll(),
          interaction: Interaction(onTap: onTap, focusNode: surface),
        ),
      );
      await tester.pumpWidget(build(_noop));
      surface.requestFocus();
      await tester.pump();

      await tester.pumpWidget(build(null));
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'ScrollFocus');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('changing reverse or showScrollbar keeps the scroll offset', (
      tester,
    ) async {
      Widget build({bool reverse = false, bool? showScrollbar}) {
        return themedHost(
          SizedBox(
            width: 100,
            height: 100,
            child: ColumnLayout(
              style: const WidgetStyle(),
              scroll: Scroll(reverse: reverse, showScrollbar: showScrollbar),
              children: const [SizedBox(height: 500)],
            ),
          ),
        );
      }

      double pixels() => tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .pixels;

      await tester.pumpWidget(build());
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(100);
      await tester.pump();

      await tester.pumpWidget(build(showScrollbar: false));
      expect(pixels(), 100);

      await tester.pumpWidget(build(showScrollbar: false, reverse: true));
      expect(pixels(), 100);
    });
  });

  group('BoxLayout in a modal layout', () {
    testWidgets('a row 12 px from both edges of a 40 px modal corner bends '
        'its fill, border, and own clip there to 28 px and keeps 8 px '
        'elsewhere', (tester) async {
      await _pumpModal(tester, _inModal(_row()));
      final row = tester.getRect(find.byKey(_rowKey));
      expect(row.topLeft - _surfaceRect(tester).topLeft, const Offset(12, 12));
      // The bend settles: no frame keeps repainting it.
      expect(tester.binding.hasScheduledFrame, isFalse);

      final expected = _bent(row.size, topLeft: const Radius.circular(28));
      expect(_paintedRRects(tester, find.byKey(_rowKey)), [
        expected,
        expected,
        expected,
      ]);
    });

    testWidgets('a styled box resolves its corners through one proxy inside '
        'a modal layout and through none outside', (tester) async {
      await _pumpModal(tester, _inModal(_row()));
      expect(
        find.descendant(
          of: find.byKey(_rowKey),
          matching: find.byType(BentRadius),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(themedHost(_row()));
      expect(find.byType(BentRadius), findsNothing);
    });

    for (final (name, rotate, transform) in [
      ('a rotation', 2.0, null),
      ('a transform', null, Matrix4.identity()),
    ]) {
      testWidgets('a row with $name in a modal corner keeps its own radius '
          'and the modal trims what lies past the curve', (tester) async {
        await _pumpModal(
          tester,
          _inModal(_row(rotate: rotate, transform: transform), padding: 0),
        );
        final surface = _surfaceRect(tester);
        final rrects = _paintedRRects(tester, find.byKey(_rowKey));

        expect(rrects, isNotEmpty);
        for (final rrect in rrects) {
          expect(rrect.tlRadius, _r8);
        }
        expect(
          await _pixelAt(tester, surface.topLeft + const Offset(5, 5)),
          isNot(_red),
        );
      });
    }

    testWidgets('a bare layout in a modal corner builds no box and bends '
        'nothing', (tester) async {
      await _pumpModal(
        tester,
        _inModal(
          const Align(
            alignment: AlignmentDirectional.topStart,
            child: ColumnLayout(
              key: _rowKey,
              children: [
                SizedBox(
                  width: 100,
                  height: 64,
                  child: ColoredBox(color: _red),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(_rowKey),
          matching: find.byType(AnimatedStyledBox),
        ),
        findsNothing,
      );
      expect(
        await _pixelAt(
          tester,
          _surfaceRect(tester).topLeft + const Offset(13, 13),
        ),
        _red,
      );
    });

    testWidgets('a row scrolled one frame into a modal corner bends in that '
        'frame, and flattens in the frame it scrolls out', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await _pumpModal(
        tester,
        _inModal(
          SizedBox(
            height: 300,
            child: ListViewLayout.builder(
              controller: controller,
              itemCount: 20,
              itemBuilder: (context, index) => _row(key: ValueKey(index)),
            ),
          ),
        ),
      );
      final surface = _surfaceRect(tester);
      // Inside an 8 px corner 12 px in from both edges, outside a 28 px one.
      final nearCorner = surface.topLeft + const Offset(15, 15);
      expect(await _pixelAt(tester, nearCorner), _white);

      controller.jumpTo(64);
      await tester.pump();
      expect(
        tester.getRect(find.byKey(const ValueKey(1))).top,
        surface.top + 12,
      );
      expect(await _pixelAt(tester, nearCorner), _white);

      controller.jumpTo(0);
      await tester.pump();
      final row = tester.getRect(find.byKey(const ValueKey(1)));
      expect(
        await _pixelAt(tester, row.topLeft + const Offset(3, 3)),
        isNot(_white),
      );
    });

    group('a row behind a repaint boundary shows its corner after one '
        'frame when', () {
      /// Twenty rows [rows] of a default list view in the modal, which
      /// draws a repaint boundary around each row.
      Widget list(List<int> rows, {ScrollController? controller}) => SizedBox(
        height: 300,
        child: ListViewLayout.builder(
          controller: controller,
          itemCount: rows.length,
          itemBuilder: (context, index) => _row(key: ValueKey(rows[index])),
        ),
      );

      /// The color 3 px in from the top-left of the row keyed [row]: white
      /// when it bends to 28 px, else its border or fill.
      Future<Color> nearCorner(WidgetTester tester, int row) => _pixelAt(
        tester,
        tester.getRect(find.byKey(ValueKey(row))).topLeft + const Offset(3, 3),
      );

      final all = [for (var i = 0; i < 20; i++) i];

      testWidgets('a row above it is removed with no scroll, which moves it '
          'with layout alone', (tester) async {
        await _pumpModal(tester, _inModal(list(all)));
        expect(await nearCorner(tester, 1), isNot(_white));

        await tester.pumpWidget(_inModal(list(all.sublist(1))));

        expect(await nearCorner(tester, 1), _white);
      });

      testWidgets('a row is inserted above it', (tester) async {
        await _pumpModal(tester, _inModal(list(all.sublist(1))));
        expect(await nearCorner(tester, 1), _white);

        await tester.pumpWidget(_inModal(list(all)));

        expect(await nearCorner(tester, 1), isNot(_white));
      });

      testWidgets('it scrolls', (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await _pumpModal(tester, _inModal(list(all, controller: controller)));

        controller.jumpTo(64);
        await tester.pump();

        expect(await nearCorner(tester, 1), _white);
      });

      testWidgets('the modal corners shrink below its radius', (tester) async {
        await _pumpModal(tester, _inModal(list(all)));
        expect(await nearCorner(tester, 0), _white);

        await tester.pumpWidget(
          _inModal(
            list(all),
            corners: const BorderRadius.all(Radius.circular(4)),
          ),
        );

        expect(await nearCorner(tester, 0), isNot(_white));
      });

      testWidgets('the surface shrinks so a bottom corner reaches it', (
        tester,
      ) async {
        // The row sits 12 px from the bottom of an 88 px surface.
        Widget sheet(double height) => _inModal(
          ColumnLayout(children: [RepaintBoundary(child: _row())]),
          surfaceHeight: height,
        );
        Offset bottomLeft() =>
            tester.getRect(find.byKey(_rowKey)).bottomLeft +
            const Offset(3, -3);
        await _pumpModal(tester, sheet(300));
        expect(await _pixelAt(tester, bottomLeft()), isNot(_white));

        await tester.pumpWidget(sheet(88));

        expect(
          _surfaceRect(tester).bottom -
              tester.getRect(find.byKey(_rowKey)).bottom,
          12,
        );
        expect(await _pixelAt(tester, bottomLeft()), _white);
      });

      testWidgets('its modal is built inside a LayoutBuilder', (tester) async {
        Widget host(List<int> rows) => LayoutBuilder(
          builder: (context, constraints) => _inModal(list(rows)),
        );
        await _pumpModal(tester, host(all));

        await tester.pumpWidget(host(all.sublist(1)));

        expect(await nearCorner(tester, 1), _white);
      });
    });

    testWidgets('a taller row at a large text scale bends with its larger '
        'half-side cap', (tester) async {
      Future<RRect> fillAt(double scale) async {
        await _pumpModal(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: _inModal(
                _row(child: const Text('Row', style: TextStyle(fontSize: 12))),
              ),
            ),
          ),
        );
        return _paintedRRects(tester, find.byKey(_rowKey)).first;
      }

      final small = await fillAt(1);
      final large = await fillAt(2);

      expect(small.tlRadius.x, small.height / 2);
      expect(large.tlRadius.x, large.height / 2);
      expect(large.tlRadius.x, greaterThan(small.tlRadius.x));
    });

    testWidgets('a right-to-left modal bends the corner at the start side', (
      tester,
    ) async {
      await _pumpModal(
        tester,
        _inModal(
          _row(),
          corners: const BorderRadiusDirectional.only(
            topStart: Radius.circular(40),
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      final row = tester.getRect(find.byKey(_rowKey));
      expect(
        _surfaceRect(tester).topRight - row.topRight,
        const Offset(12, -12),
      );

      final expected = _bent(row.size, topRight: const Radius.circular(28));
      expect(_paintedRRects(tester, find.byKey(_rowKey)), [
        expected,
        expected,
        expected,
      ]);
    });
  });

  group('BoxLayout plain box', () {
    testWidgets('a styled box with no modal layout above paints its '
        'fill, border, shadow, and blur unchanged', (tester) async {
      const boundary = Key('boundary');
      await _pumpModal(
        tester,
        RepaintBoundary(
          key: boundary,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ColoredBox(
              color: const Color(0xFF3366CC),
              child: Center(
                child: ContainerLayout(
                  style: WidgetStyle(
                    width: 120,
                    height: 80,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    backgroundColor: const Color(0x80FFFFFF),
                    border: Border.all(
                      color: const Color(0xFF112233),
                      width: 2,
                    ),
                    dropShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        offset: Offset(0, 4),
                        blurRadius: 8,
                      ),
                    ],
                    backgroundBlur: const ImageBlurFilter(sigmaX: 6, sigmaY: 6),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await expectLater(
        find.byKey(boundary),
        matchesGoldenFile('goldens/box_layout_plain_box.png'),
      );
    });
  });
}
