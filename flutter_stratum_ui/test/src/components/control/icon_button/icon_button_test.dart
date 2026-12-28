import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/inner_shadow.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/media_ground_pictures.dart';

const _label = 'Delete comment';

Finder get _subject => find.byType(StratumIconButton);
Finder get _glyph => find.byIcon(PhosphorIconsRegular.trash);

Widget _widget({
  StratumButtonStyle style = StratumButtonStyle.filledBrand,
  WidgetSize? size,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  String? loadingLabel,
  String semanticLabel = _label,
  double? progress,
  VoidCallback? onPressed,
  String? tooltip,
  StratumIconButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumIconButtonMetrics? metrics,
  StratumSpinnerMetrics? spinnerMetrics,
  StratumProgressBarMetrics? progressBarMetrics,
  MouseCursor? mouseCursor,
}) => StratumIconButton(
  icon: PhosphorIconsRegular.trash,
  semanticLabel: semanticLabel,
  style: style,
  size: size,
  customSize: customSize,
  state: state,
  disabled: disabled,
  loading: loading,
  loadingLabel: loadingLabel,
  progress: progress,
  onPressed: onPressed ?? () {},
  mouseCursor: mouseCursor,
  tooltip: tooltip,
  customStyle: customStyle,
  themeMode: themeMode,
  metrics: metrics,
  spinnerMetrics: spinnerMetrics,
  progressBarMetrics: progressBarMetrics,
);

/// The package default theme data of [mode].
StratumThemeData _themeOf(ThemeMode mode) =>
    mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

/// [child] on the page background of [theme], else [fakeTheme]: contrast
/// reads against the surface an app paints behind the widget.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// Runs [body] with [defaultTargetPlatform] overridden to [platform],
/// restored before this returns.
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

Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    );

/// The fills the button paints behind its glyph, outermost first.
List<Color> _fills(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final color?)) color,
];

/// The color of the border the button paints, or null with no border.
Color? _borderColor(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.decoration case BoxDecoration(:final border?)) {
      return (border as Border).top.color;
    }
  }
  return null;
}

/// The hover or press overlay over the button, or null while none shows.
Color? _overlay(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.position != DecorationPosition.foreground) continue;
    if (box.decoration case BoxDecoration(border: null, :final color?)) {
      return color;
    }
  }
  return null;
}

/// The style the button hands its box.
WidgetStyle _boxStyle(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find.descendant(of: _subject, matching: find.byType(ContainerLayout)),
    )
    .style!;

/// The filters of the backdrop blurs the button paints behind itself.
List<ui.ImageFilter?> _backdropFilters(WidgetTester tester) => [
  for (final blur in tester.widgetList<BackdropFilter>(
    find.descendant(of: _subject, matching: find.byType(BackdropFilter)),
  ))
    blur.filter,
];

Finder get _spinner => find.byType(StratumSpinnerIndeterminate);

Finder get _bar => find.descendant(
  of: _subject,
  matching: find.byType(LinearProgressIndicator),
);

/// The stroke width of the arc the busy spinner draws now.
double _arcStroke(WidgetTester tester) {
  late double width;
  expect(
    find.descendant(
      of: _subject,
      matching: find.byType(CircularProgressIndicator),
    ),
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

String _loadingLabel(WidgetTester tester) =>
    builtInLabelsOf(tester.element(_subject)).loadingLabel;

/// Every node of the semantics tree, parents first.
List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

Iterable<SemanticsNode> _buttonNodes(WidgetTester tester) =>
    _semanticsNodes(tester)
        .where((node) => node.getSemanticsData().flagsCollection.isButton);

Iterable<SemanticsNode> _busyNodes(WidgetTester tester) => _semanticsNodes(
  tester,
).where((node) => node.getSemanticsData().role == SemanticsRole.loadingSpinner);

Color _glyphColor(WidgetTester tester) => tester.widget<Icon>(_glyph).color!;

/// The color of the ring the button's tap surface paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// The look [style] has in [theme]: fill, border, and glyph colors of the
/// idle button.
({Color? fill, Color? border, Color glyph}) _contract(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final color = theme.color;
  return switch (style) {
    StratumButtonStyle.filledBrand => (
      fill: color.button.primary.normal,
      border: color.border.control.solid,
      glyph: color.icon.defaults.primaryOnColor,
    ),
    StratumButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      glyph: color.icon.defaults.primary,
    ),
    StratumButtonStyle.ghost => (
      fill: null,
      border: null,
      glyph: color.icon.defaults.primary,
    ),
    StratumButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      glyph: color.icon.defaults.primary,
    ),
    StratumButtonStyle.filled => (
      fill: color.button.filled.normal,
      border: color.border.control.solid,
      glyph: color.icon.defaults.primaryInverse,
    ),
    StratumButtonStyle.destructive => (
      fill: color.button.destructive.normal,
      border: color.border.control.destructive,
      glyph: color.icon.color.negativeOnColor,
    ),
  };
}

/// What [style] shows hovered and pressed in [theme]: the tiers laid over its
/// idle fill, whether the button paints them itself (else its tap surface's
/// overlay does), and the hover bevel level.
({Color hover, Color press, bool paintsOwn, List<BoxShadow> bevel}) _tiers(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final state = theme.color.state;
  final shadow = theme.shadow;
  return switch (style) {
    StratumButtonStyle.filledBrand => (
      hover: state.hover,
      press: state.press,
      paintsOwn: false,
      bevel: shadow.hover,
    ),
    StratumButtonStyle.outline => (
      hover: state.hoverLight,
      press: state.pressLight,
      paintsOwn: true,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.ghost => (
      hover: state.hoverLight,
      press: state.pressLight,
      paintsOwn: true,
      bevel: const [],
    ),
    StratumButtonStyle.shaded => (
      hover: state.hoverLight,
      press: state.pressLight,
      paintsOwn: true,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.filled => (
      hover: state.hoverReverse,
      press: state.pressReverse,
      paintsOwn: true,
      bevel: shadow.hover,
    ),
    StratumButtonStyle.destructive => (
      hover: state.hoverDestructive,
      press: state.pressDestructive,
      paintsOwn: true,
      bevel: shadow.hoverDestructive,
    ),
  };
}

/// [tier] laid over [idle], or alone over no fill.
Color _laid(Color tier, Color? idle) =>
    idle == null ? tier : Color.alphaBlend(tier, idle);

/// The drop layers the box paints, empty with none.
List<BoxShadow> _bevel(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final dropShadow?)) ...dropShadow,
];

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_subject));
  return gesture;
}

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

/// The box the button draws, inside the tap target it grows.
Finder get _drawnBox =>
    find.descendant(of: _subject, matching: find.byType(DecoratedBox)).first;

/// The tooltip bubble's [text] drawn, else nothing.
Finder _bubbleText(String text) =>
    find.descendant(of: _tooltipBubble, matching: find.text(text));

/// [child] centered under the fake theme in an app that owns the overlay a
/// tooltip opens in, with the app's default Tab and activation keys.
Widget _overlayHost(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: child),
    ),
  ),
);

/// Every node of the semantics tree that reads a name or a tooltip.
List<SemanticsData> _readings(WidgetTester tester) => [
  for (final node in _semanticsNodes(tester))
    if (node.getSemanticsData() case final data
        when data.label.isNotEmpty || data.tooltip.isNotEmpty)
      data,
];

/// Rests a mouse on the button until its tooltip has had time to open.
Future<void> _restOnButton(WidgetTester tester) async {
  await _hover(tester);
  await tester.pump(tooltipHoverDelay + const Duration(milliseconds: 1));
  await tester.pumpAndSettle();
}

class _SurfaceEscapeIntent extends Intent {
  const new();
}

/// A Thai label long enough to wrap at twice the text size.
const _longThaiLabel =
    'กำลังบันทึกข้อมูลการตั้งค่าทั้งหมด'
    'ของบัญชีผู้ใช้งานอย่างปลอดภัยโปรดรอสักครู่';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// The pictures a button on a ground is checked over, each with the colors it
/// holds under the button.
final _pictures = <String, (Widget Function(), List<Color>)>{
  'white': (() => solidPicture(_white), [_white]),
  'black': (() => solidPicture(_black), [_black]),
  'half white, half black': (
    () => splitPicture(top: _white, bottom: _black),
    [_white, _black],
  ),
};

/// Shows [button] in the middle of a ground on [picture], and gives the look
/// of its own spot once the picture is read.
Future<MediaGroundLook Function()> _showOnPicture(
  WidgetTester tester,
  Widget button, {
  required Widget picture,
  StratumThemeData? theme,
  bool reducedMotion = false,
}) async {
  late MediaGroundLook spot;
  await tester.pumpWidget(
    themedHost(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: SizedBox.square(
                dimension: 240,
                child: MediaGround(
                  media: picture,
                  child: Center(
                    child: Builder(
                      builder: (context) {
                        spot = MediaGround.maybeOf(context)!;
                        return button;
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      theme: theme ?? defaultThemeSet.light,
    ),
  );
  await settleMediaGround(tester);
  return () => spot;
}

/// The lowest contrast [glyph] has over [fill] laid on any of [under].
double _worstContrast(Color glyph, Color fill, List<Color> under) => [
  for (final color in under)
    contrastRatio(glyph, Color.alphaBlend(fill, color)),
].reduce((a, b) => a < b ? a : b);

void main() {
  group('StratumIconButton', () {
    for (final style in StratumButtonStyle.values) {
      testWidgets('${style.name} draws its fill, border, and glyph colors', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pumpAndSettle();
        final look = _contract(style, fakeTheme);
        expect(_fills(tester), [
          if (look.fill != null) isSameColorAs(look.fill!),
        ]);
        expect(
          _borderColor(tester),
          look.border == null ? isNull : isSameColorAs(look.border!),
        );
        expect(_glyphColor(tester), isSameColorAs(look.glyph));
      });
    }

    for (final (label, state, disabled, loading, progress, blurs) in [
      ('normal', FullWidgetState.normal, false, false, null, false),
      ('hovered', FullWidgetState.hovered, false, false, null, true),
      ('pressed', FullWidgetState.pressed, false, false, null, true),
      ('disabled', FullWidgetState.normal, true, false, null, false),
      ('loading', FullWidgetState.normal, false, true, null, false),
      ('progress', FullWidgetState.normal, false, true, 0.5, false),
    ]) {
      testWidgets('a ghost button blurs what sits behind it with the theme '
          'blur level 2 only while it paints a fill: $label', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              style: StratumButtonStyle.ghost,
              state: state,
              disabled: disabled,
              loading: loading,
              progress: progress,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          _backdropFilters(tester),
          blurs ? [fakeTheme.blur.level2.blur] : isEmpty,
        );
      });
    }

    testWidgets('a ghost button with a custom background still blurs what '
        'sits behind it with the theme blur level 2', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            style: StratumButtonStyle.ghost,
            customStyle: const StratumIconButtonCustomStyle(
              background: Color(0xFF123456),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(_backdropFilters(tester), [fakeTheme.blur.level2.blur]);
    });

    for (final style in StratumButtonStyle.values.where(
      (style) => style != StratumButtonStyle.ghost,
    )) {
      testWidgets('${style.name} draws no blur behind it', (tester) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pump();
        expect(_backdropFilters(tester), isEmpty);
      });
    }

    for (final (size, side, glyph) in [
      (WidgetSize.extraTiny, 24.0, 16.0),
      (WidgetSize.tiny, 24.0, 16.0),
      (WidgetSize.small, 32.0, 16.0),
      (WidgetSize.medium, 40.0, 20.0),
      (WidgetSize.large, 48.0, 24.0),
      (WidgetSize.huge, 56.0, 28.0),
      (WidgetSize.extraHuge, 56.0, 28.0),
    ]) {
      testWidgets(
        'the ${size.name} size draws a $side px button with a $glyph px glyph',
        (tester) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            await tester.pumpWidget(themedHost(_widget(size: size)));
            expect(tester.getSize(_subject), Size.square(side));
            expect(tester.getSize(_glyph), Size.square(glyph));
          });
        },
      );
    }

    testWidgets('a button with no size under a huge default widget size draws '
        'the 56 px step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.huge),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        expect(tester.getSize(_subject), const Size.square(56));
        expect(tester.getSize(_glyph), const Size.square(28));
      });
    });

    testWidgets('an unset size draws the theme default size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        expect(tester.getSize(_subject), const Size.square(40));
      });
    });

    for (final style in StratumButtonStyle.values) {
      testWidgets('${style.name} shows the hovered and pressed fills of its '
          'Figma frames', (tester) async {
        final tiers = _tiers(style, fakeTheme);
        final idle = _contract(style, fakeTheme).fill;
        Future<void> show(FullWidgetState state) async {
          await tester.pumpWidget(
            themedHost(_widget(style: style, state: state)),
          );
          await tester.pumpAndSettle();
        }

        await show(FullWidgetState.normal);
        expect(_overlay(tester), isNull);
        expect(_fills(tester).length, idle == null ? 0 : 1);
        for (final (state, tier) in [
          (FullWidgetState.hovered, tiers.hover),
          (FullWidgetState.pressed, tiers.press),
        ]) {
          await show(state);
          if (tiers.paintsOwn) {
            expect(_overlay(tester), isNull);
            expect(_fills(tester), [isSameColorAs(_laid(tier, idle))]);
          } else {
            expect(_overlay(tester), isSameColorAs(tier));
          }
        }
      });
    }

    for (final style in StratumButtonStyle.values) {
      for (final forced in [false, true]) {
        testWidgets(
          '${style.name} draws its hover fill and the bevel of its Figma '
          'hovered frame under ${forced ? 'a forced state' : 'a pointer'}',
          (tester) async {
            final tiers = _tiers(style, fakeTheme);
            final idle = _contract(style, fakeTheme).fill;
            await tester.pumpWidget(
              themedHost(
                _widget(
                  style: style,
                  state: forced
                      ? FullWidgetState.hovered
                      : FullWidgetState.normal,
                ),
              ),
            );
            if (!forced) {
              expect(_bevel(tester), isEmpty);
              await _hover(tester);
            }
            await tester.pumpAndSettle();
            expect(_bevel(tester), tiers.bevel);
            if (tiers.paintsOwn) {
              expect(_fills(tester), [isSameColorAs(_laid(tiers.hover, idle))]);
            } else {
              expect(_overlay(tester), isSameColorAs(tiers.hover));
            }
          },
        );
      }
    }

    testWidgets('the bevel stays off under a press', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final gesture = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_bevel(tester), fakeTheme.shadow.hover);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump();
      expect(_boxStyle(tester).dropShadow, isEmpty);
      await tester.pumpAndSettle();
      expect(_bevel(tester), isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_bevel(tester), fakeTheme.shadow.hover);
    });

    for (final (label, disabled, loading) in [
      ('disabled', true, false),
      ('loading', false, true),
    ]) {
      testWidgets('the bevel stays off while $label', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              state: FullWidgetState.hovered,
              disabled: disabled,
              loading: loading,
            ),
          ),
        );
        await _hover(tester);
        await tester.pump();
        expect(_boxStyle(tester).dropShadow, isEmpty);
        expect(_bevel(tester), isEmpty);
        await tester.pump(const Duration(seconds: 1));
        expect(_bevel(tester), isEmpty);
      });
    }

    testWidgets('a theme that sets a drop layer on the hover level hands it '
        'to the box as a plain outside layer', (tester) async {
      const layer = BoxShadow(
        blurRadius: 5,
        offset: Offset(0, 3),
        color: Color(0x33000000),
      );
      final shadow = fakeTheme.shadow;
      final theme = fakeTheme.copyWith(
        shadow: StratumShadowTokens.fromMap({
          '1': shadow.level1,
          '2': shadow.level2,
          '3': shadow.level3,
          '4': shadow.level4,
          '5': shadow.level5,
          '6': shadow.level6,
          'text': shadow.text,
          'hover': const [layer],
          'hover-light': shadow.hoverLight,
          'hover-destructive': shadow.hoverDestructive,
        }),
      );
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.hovered), theme: theme),
      );
      await tester.pumpAndSettle();
      expect(_bevel(tester), [layer]);
      expect(_bevel(tester).single, isNot(isA<StratumInnerShadow>()));
      final box = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is StyleDecoration &&
            (widget.decoration as StyleDecoration).dropShadow != null,
      );
      final height = tester.getSize(box).height;
      expect(
        box,
        paints..something((method, arguments) {
          if (method != #drawRRect) return false;
          final paint = arguments[1] as Paint;
          return paint.color.toARGB32() == layer.color.toARGB32() &&
              (arguments[0] as RRect).bottom > height;
        }),
      );
    });

    for (final style in StratumButtonStyle.values) {
      testWidgets('${style.name} with no onPressed shows no hover fill and '
          'no bevel under a pointer', (tester) async {
        final idle = _contract(style, fakeTheme).fill;
        await tester.pumpWidget(
          themedHost(
            StratumIconButton(
              icon: PhosphorIconsRegular.trash,
              semanticLabel: _label,
              style: style,
            ),
          ),
        );
        await _hover(tester);
        await tester.pump();
        expect(_boxStyle(tester).dropShadow, isEmpty);
        await tester.pumpAndSettle();
        expect(_bevel(tester), isEmpty);
        expect(_overlay(tester), isNull);
        expect(_fills(tester), [if (idle != null) isSameColorAs(idle)]);
      });
    }

    testWidgets('the hover change runs on the theme fast level with the sine '
        'curve', (tester) async {
      final theme = motionTheme(standard: const StratumNamedCurve('easeIn'));
      expect(theme.animation.fast.curve, Curves.easeIn);
      await tester.pumpWidget(themedHost(_widget(), theme: theme));
      final animation = _boxStyle(tester).animationStyle!;
      expect(animation.duration, theme.animation.fast.duration);
      expect(animation.curve, Curves.easeInOutSine);
      expect(animation.reverseCurve, Curves.easeInOutSine);
    });

    testWidgets('reduced motion: the bevel and fill jump with motion '
        'reduced', (tester) async {
      Widget host(FullWidgetState state) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themedHost(
          _widget(style: StratumButtonStyle.outline, state: state),
        ),
      );
      await tester.pumpWidget(host(FullWidgetState.normal));
      expect(_boxStyle(tester).animationStyle, AnimationStyle.noAnimation);
      await tester.pumpWidget(host(FullWidgetState.hovered));
      await tester.pump();
      expect(_bevel(tester), fakeTheme.shadow.hoverLight);
      expect(_fills(tester), [
        isSameColorAs(
          _laid(
            fakeTheme.color.state.hoverLight,
            fakeTheme.color.background.control.input,
          ),
        ),
      ]);
    });

    testWidgets('a resting pointer shows the hovered look and the name as the '
        'tooltip', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      await _hover(tester);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(_overlay(tester), isSameColorAs(fakeTheme.color.state.hover));
      expect(_bubbleText(_label), findsOneWidget);
    });

    testWidgets('a ghost button fills on a pointer hover and press and shows '
        'no overlay', (tester) async {
      final colors = fakeTheme.color.state;
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost)),
      );
      final gesture = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(colors.hoverLight)]);
      expect(_overlay(tester), isNull);
      await gesture.down(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(colors.pressLight)]);
      expect(_overlay(tester), isNull);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(colors.hoverLight)]);
      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_fills(tester), isEmpty);
    });

    testWidgets('a ghost button with a custom background keeps its fill and '
        'shows the hover and press overlay', (tester) async {
      const background = Color(0xFF123456);
      final colors = fakeTheme.color.state;
      await tester.pumpWidget(
        themedHost(
          _widget(
            style: StratumButtonStyle.ghost,
            customStyle: const StratumIconButtonCustomStyle(
              background: background,
            ),
          ),
        ),
      );
      final gesture = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(background)]);
      expect(_overlay(tester), isSameColorAs(colors.hover));
      await gesture.down(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(background)]);
      expect(_overlay(tester), isSameColorAs(colors.press));
    });

    testWidgets('a forced state turning off keeps a real pointer hover', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.pressed)),
      );
      await _hover(tester);
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();
      expect(_overlay(tester), isSameColorAs(fakeTheme.color.state.hover));
    });

    for (final (size, radius, padding) in [
      (WidgetSize.small, 8.0, 8.0),
      (WidgetSize.medium, 10.0, 10.0),
      (WidgetSize.large, 10.0, 12.0),
      (WidgetSize.huge, 10.0, 14.0),
      (WidgetSize.extraHuge, 10.0, 14.0),
    ]) {
      testWidgets('the ${size.name} size draws a $radius px radius and '
          '$padding px padding', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final style = _boxStyle(tester);
        expect(style.borderRadius, BorderRadius.circular(radius));
        expect(style.padding, EdgeInsets.all(padding));
      });
    }

    testWidgets('the tiny size draws its own radius and padding tokens', (
      tester,
    ) async {
      for (final size in [WidgetSize.tiny, WidgetSize.extraTiny]) {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final style = _boxStyle(tester);
        expect(style.borderRadius, BorderRadius.circular(6));
        expect(style.padding, const EdgeInsets.all(4));
      }
    });

    testWidgets('the tiny size draws the busy spinner and bar at the glyph '
        'side', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.tiny, loading: true)),
        );
        expect(tester.getSize(_spinner), const Size.square(16));
        await tester.pumpWidget(
          themedHost(
            _widget(size: WidgetSize.tiny, loading: true, progress: 0.5),
          ),
        );
        expect(tester.getSize(_bar).width, 16);
        expect(tester.getSize(_subject), const Size.square(24));
      });
    });

    testWidgets('a custom padding and radius replace the themed ones', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            customStyle: const StratumIconButtonCustomStyle(
              padding: EdgeInsets.all(3),
              borderRadius: BorderRadius.zero,
            ),
          ),
        ),
      );
      final style = _boxStyle(tester);
      expect(style.padding, const EdgeInsets.all(3));
      expect(style.borderRadius, BorderRadius.zero);
    });

    testWidgets('a disabled button dims and runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        themedHost(_widget(disabled: true, onPressed: () => presses++)),
      );
      await tester.pumpAndSettle();
      await tester.tap(_subject, warnIfMissed: false);
      expect(presses, 0);
      final dimming = find
          .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
          .first;
      expect(
        tester.widget<AnimatedOpacity>(dimming).opacity,
        fakeTheme.opacity.disabled,
      );
    });

    testWidgets('a tap runs onPressed once', (tester) async {
      var presses = 0;
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.tap(_subject);
      expect(presses, 1);
    });

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on the focused button runs onPressed', (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(_widget(onPressed: () => presses++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(presses, 1);
      });
    }
  });

  group('StratumIconButton accessibility gate', () {
    testWidgets(
      'an internal cursor replaces the tap cursor while enabled, and loading '
      'keeps the basic cursor and disabled the forbidden cursor',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<SystemMouseCursor> cursor({
            bool disabled = false,
            bool loading = false,
          }) async {
            await tester.pumpWidget(
              themedHost(
                withCursorSentinel(
                  _widget(
                    disabled: disabled,
                    loading: loading,
                    mouseCursor: SystemMouseCursors.grab,
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(seconds: 1));
            return cursorAt(tester, tester.getCenter(_subject));
          }

          expect(await cursor(), SystemMouseCursors.grab);
          expect(await cursor(loading: true), SystemMouseCursors.basic);
          expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
        });
      },
    );

    testWidgets(
      'mouse cursor: a mouse on the button shows the enabled tap cursor, '
      'the arrow while loading, and the forbidden cursor while '
      'disabled',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<SystemMouseCursor> cursor({
            bool disabled = false,
            bool loading = false,
          }) async {
            await tester.pumpWidget(
              themedHost(
                withCursorSentinel(
                  _widget(disabled: disabled, loading: loading),
                ),
              ),
            );
            await tester.pump(const Duration(seconds: 1));
            return cursorAt(tester, tester.getCenter(_subject));
          }

          expect(await cursor(), enabledTapCursor);
          expect(await cursor(loading: true), SystemMouseCursors.basic);
          expect(
            tester
                .widget<InkWell>(
                  find.descendant(of: _subject, matching: find.byType(InkWell)),
                )
                .mouseCursor,
            SystemMouseCursors.basic,
          );
          expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
        });
      },
    );

    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab reaches the button and shows the ring',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        final idle = _ringColor(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        expect(_ringColor(tester), isSameColorAs(fakeTheme.focus.outsideColor));
      },
    );

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets(
        'reduced motion: with $source reduced motion one frame after the '
        'pointer arrives the hovered look '
        "${reduced ? 'shows' : 'is still fading in'}",
        (tester) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(disableAnimations: app),
              child: themedHost(_widget()),
            ),
          );
          await _hover(tester);
          await tester.pump();
          final hover = fakeTheme.color.state.hover;
          expect(_overlay(tester), reduced ? isSameColorAs(hover) : isNull);
        },
      );
    }

    testWidgets('reduced motion: the ghost fill jumps with motion reduced', (
      tester,
    ) async {
      Widget host(FullWidgetState state) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themedHost(
          _widget(style: StratumButtonStyle.ghost, state: state),
        ),
      );
      await tester.pumpWidget(host(FullWidgetState.normal));
      await tester.pumpWidget(host(FullWidgetState.hovered));
      await tester.pump();
      expect(_fills(tester), [isSameColorAs(fakeTheme.color.state.hoverLight)]);
    });

    testWidgets('text scale: the glyph keeps its side at twice the text size', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget()),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_glyph), const Size.square(20));
        expect(tester.getSize(_subject), const Size.square(40));
      });
    });

    testWidgets('text scale: a long Thai loading label keeps the size at '
        'twice the text size', (tester) async {
      final handle = tester.ensureSemantics();
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              _widget(loading: true, loadingLabel: _longThaiLabel),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_busyNodes(tester).single.label, _longThaiLabel);
        expect(tester.getSize(_subject), const Size.square(40));
      });
      handle.dispose();
    });

    testWidgets('target size: the target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'screen reader: one button node reads the label with its enabled state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget()));
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(
            label: _label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('screen reader: the focused button reads focused', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the disabled button reads disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await tester.pumpWidget(_pageHost(_widget(), theme: theme));
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          // The guideline samples no glyph, and a button with no badge has no
          // text.
          final page = theme.color.background.defaults.normal;
          final fill = Color.alphaBlend(_fills(tester).single, page);
          expect(
            contrastRatio(Color.alphaBlend(_glyphColor(tester), fill), fill),
            greaterThanOrEqualTo(3),
          );
        }
        handle.dispose();
      },
    );

    testWidgets(
      'color-only meaning: the destructive button shows its glyph and name '
      'under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _highContrastHost(_widget(style: StratumButtonStyle.destructive)),
        );
        expect(_glyph, findsOneWidget);
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('pointer and drag: a tap and Enter run the same action', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);
    });

    testWidgets(
      'theme look: the fill differs between the light and dark themes',
      (tester) async {
        Future<Color> fill(ThemeMode mode) async {
          await tester.pumpWidget(
            _pageHost(
              _widget(style: StratumButtonStyle.filled),
              theme: _themeOf(mode),
            ),
          );
          await tester.pumpAndSettle();
          return _fills(tester).single;
        }

        final light = await fill(ThemeMode.light);
        expect(await fill(ThemeMode.dark), isNot(isSameColorAs(light)));
      },
    );

    testWidgets(
      'custom style: one set field shows and the others keep the theme default',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumIconButtonCustomStyle(side: 64),
              ),
            ),
          );
          expect(tester.getSize(_subject), const Size.square(64));
          expect(tester.getSize(_glyph), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumIconButtonCustomStyle(glyphSide: 12),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(_glyph), const Size.square(12));
          expect(tester.getSize(_subject), const Size.square(40));
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumIconButtonCustomStyle(
                  background: Color(0xFF123456),
                  foreground: Color(0xFF654321),
                  borderColor: Color(0xFF111111),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_fills(tester), [isSameColorAs(const Color(0xFF123456))]);
          expect(_glyphColor(tester), isSameColorAs(const Color(0xFF654321)));
          expect(_borderColor(tester), isSameColorAs(const Color(0xFF111111)));
        });
      },
    );
  });

  group('StratumIconButton busy and progress', () {
    for (final style in StratumButtonStyle.values) {
      testWidgets('the busy ${style.name} spinner draws the Figma arc color', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true)),
        );
        final indicator = tester.widget<CircularProgressIndicator>(
          find.descendant(
            of: _spinner,
            matching: find.byType(CircularProgressIndicator),
          ),
        );
        final icon = fakeTheme.color.icon;
        final expected = style == StratumButtonStyle.destructive
            ? icon.color.negativeOnColor.withValues(alpha: 0.5)
            : icon.defaults.tertiary;
        expect(indicator.valueColor!.value, isSameColorAs(expected));
      });
    }
    testWidgets('a busy button runs nothing on a tap, Enter, or Space and '
        'shows no press overlay', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(loading: true, onPressed: () => presses++)),
      );
      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 0);
      final gesture = await _hover(tester);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_overlay(tester), isNull);
      await gesture.up();
    });

    testWidgets('a busy ghost button shows no hover or press fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost, loading: true)),
      );
      final gesture = await _hover(tester);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_fills(tester), isEmpty);
      await gesture.up();
    });

    testWidgets('a busy button keeps its size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        final idle = tester.getSize(_subject);
        await tester.pumpWidget(themedHost(_widget(loading: true)));
        expect(tester.getSize(_subject), idle);
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: 0.4)),
        );
        expect(tester.getSize(_subject), idle);
      });
    });

    testWidgets('a button turned busy while focused keeps its focus, button '
        'role, and enabled flag, and Tab still stops on it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pumpWidget(_keyboardHost(_widget(loading: true)));
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.pumpWidget(_keyboardHost(_widget(loading: true)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a busy button draws the spinner centered in place of the '
        'glyph', (tester) async {
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      expect(_spinner, findsOneWidget);
      expect(_glyph, findsNothing);
      expect(_bar, findsNothing);
      expect(tester.getCenter(_spinner), tester.getCenter(_subject));
      expect(
        tester.getSize(_spinner).longestSide,
        lessThanOrEqualTo(tester.getSize(_subject).shortestSide),
      );
    });

    for (final (style, token) in [
      (StratumButtonStyle.filledBrand, 'gray'),
      (StratumButtonStyle.outline, 'input'),
      (StratumButtonStyle.shaded, 'gray'),
      (StratumButtonStyle.filled, 'gray'),
      (StratumButtonStyle.destructive, 'negative'),
    ]) {
      testWidgets('a busy ${style.name} button swaps its fill for the busy '
          'fill', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true)),
        );
        final background = fakeTheme.color.background;
        final fill = switch (token) {
          'gray' => background.subtle.gray,
          'negative' => background.subtle.negative,
          _ => background.control.input,
        };
        expect(_fills(tester), [isSameColorAs(fill)]);
      });
    }

    testWidgets('a progress value draws the bar at that fraction in place of '
        'the spinner', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(loading: true, progress: 0.4)),
      );
      expect(_bar, findsOneWidget);
      expect(_spinner, findsNothing);
      expect(_glyph, findsNothing);
      expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.4);
      expect(tester.getCenter(_bar).dx, tester.getCenter(_subject).dx);
      expect(tester.getCenter(_bar).dy, tester.getCenter(_subject).dy);
      expect(tester.getSize(_bar).height, 2);
    });

    for (final style in StratumButtonStyle.values) {
      testWidgets('a progress bar on a busy ${style.name} button draws the '
          'Figma fill on the default border track', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true, progress: 0.4)),
        );
        final bar = tester.widget<LinearProgressIndicator>(_bar);
        final color = fakeTheme.color;
        final fill = style == StratumButtonStyle.destructive
            ? color.icon.color.negativeOnColor.withValues(alpha: 0.5)
            : color.background.defaults.normalInverse;
        expect(bar.color, isSameColorAs(fill));
        expect(
          bar.backgroundColor,
          isSameColorAs(color.border.defaults.normal),
        );
      });
    }

    testWidgets('a progress value draws nothing while the button is idle', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(progress: 0.4)));
      expect(_bar, findsNothing);
      expect(_spinner, findsNothing);
      expect(_glyph, findsOneWidget);
    });

    for (final (progress, bar, percent) in [
      (-0.5, 0.0, '0%'),
      (1.7, 1.0, '100%'),
      (double.infinity, 1.0, '100%'),
      (double.nan, null, null),
    ]) {
      testWidgets('a progress of $progress draws '
          '${bar == null ? 'the spinner with no bar' : 'a bar at $bar'} and '
          'reads ${percent ?? 'the loading label'}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: progress)),
        );
        expect(tester.takeException(), isNull);
        if (bar == null) {
          expect(_bar, findsNothing);
          expect(_spinner, findsOneWidget);
          expect(tester.getCenter(_spinner), tester.getCenter(_subject));
          expect(_busyNodes(tester).single.label, _loadingLabel(tester));
        } else {
          expect(tester.widget<LinearProgressIndicator>(_bar).value, bar);
          expect(_spinner, findsNothing);
          expect(_busyNodes(tester).single.value, percent);
        }
        handle.dispose();
      });
    }

    testWidgets('screen reader: the name, then the loading label, in one '
        'button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      expect(_buttonNodes(tester), hasLength(1));
      final button = _buttonNodes(tester).single;
      expect(button.label, contains(_label));
      final busy = _busyNodes(tester).single;
      expect(busy.label, _loadingLabel(tester));
      expect(busy.getSemanticsData().flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('screen reader: the busy node reads the name, then the loading '
        'label, under the one button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      final button = _buttonNodes(tester).single;
      final busy = _busyNodes(tester).single;
      var ancestor = busy.parent;
      while (ancestor != null && ancestor.id != button.id) {
        ancestor = ancestor.parent;
      }
      expect(ancestor, isNotNull);
      final reads = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.getSemanticsData().label)
          .where((label) => label.isNotEmpty)
          .toList();
      expect(reads.indexWhere((read) => read.contains(_label)), isNonNegative);
      expect(
        reads.indexWhere((read) => read.contains(_label)),
        lessThan(reads.indexOf(_loadingLabel(tester))),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the name, then the percent while progress '
        'shows, in one button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(loading: true, progress: 0.4)),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, contains(_label));
      final busy = _busyNodes(tester).single;
      expect(busy.value, '40%');
      expect(busy.label, isNot(contains(_loadingLabel(tester))));
      handle.dispose();
    });

    testWidgets('screen reader: the name, then a given loading label, in one '
        'button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(loading: true, loadingLabel: 'Saving')),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, contains(_label));
      final busy = _busyNodes(tester).single;
      expect(busy.label, 'Saving');
      expect(busy.label, isNot(_loadingLabel(tester)));
      handle.dispose();
    });

    testWidgets('screen reader: the percent reads and the loading label does '
        'not while progress shows', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(loading: true, loadingLabel: 'Saving', progress: 0.4),
        ),
      );
      final busy = _busyNodes(tester).single;
      expect(busy.value, '40%');
      expect(busy.label, isNot(contains('Saving')));
      handle.dispose();
    });

    for (final (name, build) in <(String, Widget Function())>[
      ('semanticLabel', () => _widget(semanticLabel: '')),
      ('loadingLabel', () => _widget(loadingLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('StratumIconButton.$name'));
      });
    }

    testWidgets('screen reader: an idle button holds no busy node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_busyNodes(tester), isEmpty);
      handle.dispose();
    });

    testWidgets('color-only meaning: the spinner shape and the bar length '
        'show under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget(loading: true)));
      expect(_spinner, findsOneWidget);
      await tester.pumpWidget(
        _highContrastHost(_widget(loading: true, progress: 0.25)),
      );
      expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.25);
    });

    testWidgets('reduced motion: the spinner stops on a still frame', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_widget(loading: true)),
        ),
      );
      final indicator = tester.widget<CircularProgressIndicator>(
        find.descendant(
          of: _spinner,
          matching: find.byType(CircularProgressIndicator),
        ),
      );
      expect(indicator.value, isNotNull);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('turning loading off restores the idle look and the input', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        themedHost(_widget(loading: true, onPressed: () => presses++)),
      );
      await tester.tap(_subject);
      expect(presses, 0);
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.pumpAndSettle();
      expect(_spinner, findsNothing);
      expect(_glyph, findsOneWidget);
      expect(_fills(tester), [
        isSameColorAs(
          _contract(StratumButtonStyle.filledBrand, fakeTheme).fill!,
        ),
      ]);
      await tester.tap(_subject);
      expect(presses, 1);
    });

    testWidgets('a ghost hover flag set before a custom background does not '
        'outlive it', (tester) async {
      const custom = StratumIconButtonCustomStyle(
        background: Color(0xFF123456),
      );
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost)),
      );
      final gesture = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(fakeTheme.color.state.hoverLight)]);
      await tester.pumpWidget(
        themedHost(
          _widget(style: StratumButtonStyle.ghost, customStyle: custom),
        ),
      );
      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost)),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), isEmpty);
    });

    testWidgets('a hover under a still pointer survives a custom background '
        'coming and going', (tester) async {
      const custom = StratumIconButtonCustomStyle(
        background: Color(0xFF123456),
      );
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost)),
      );
      await _hover(tester);
      await tester.pumpWidget(
        themedHost(
          _widget(style: StratumButtonStyle.ghost, customStyle: custom),
        ),
      );
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost)),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(fakeTheme.color.state.hoverLight)]);
    });

    testWidgets('a busy button with no onPressed stays inert and out of the '
        'Tab order', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumIconButton(
            icon: PhosphorIconsRegular.trash,
            semanticLabel: _label,
            loading: true,
          ),
        ),
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel(_label))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isButton, isFalse);
      expect(data.flagsCollection.isEnabled.name, 'none');
      handle.dispose();
    });

    testWidgets('a busy and disabled button reads disabled, shows the busy '
        'look, and runs nothing', (tester) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          _widget(loading: true, disabled: true, onPressed: () => presses++),
        ),
      );
      await tester.tap(_subject, warnIfMissed: false);
      expect(presses, 0);
      expect(_spinner, findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('the bar spans the glyph box at any progress', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final progress in [0.0, 0.4, 1.0]) {
          await tester.pumpWidget(
            themedHost(_widget(loading: true, progress: progress)),
          );
          expect(tester.getSize(_bar).width, 20, reason: '$progress');
        }
      });
    });

    testWidgets('a zero glyph side busy button draws no spinner and does not '
        'throw', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            loading: true,
            customStyle: const StratumIconButtonCustomStyle(glyphSide: 0),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_spinner, findsNothing);
    });

    testWidgets('the busy arc and bar follow the ambient theme', (
      tester,
    ) async {
      Future<(Color, Color)> colors(ThemeMode mode) async {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(child: _widget(loading: true)),
            ),
          ),
        );
        final arc = tester
            .widget<CircularProgressIndicator>(
              find.descendant(
                of: _spinner,
                matching: find.byType(CircularProgressIndicator),
              ),
            )
            .valueColor!
            .value!;
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(child: _widget(loading: true, progress: 0.4)),
            ),
          ),
        );
        return (arc, tester.widget<LinearProgressIndicator>(_bar).color!);
      }

      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        final theme = _themeOf(mode);
        final (arc, bar) = await colors(mode);
        expect(arc, isSameColorAs(theme.color.icon.defaults.tertiary));
        expect(
          bar,
          isSameColorAs(theme.color.background.defaults.normalInverse),
        );
      }
    });

    testWidgets('a forced theme mode drives the fill, the glyph, the spinner, '
        'and the bar over the ambient mode', (tester) async {
      Future<void> pumpIn(ThemeMode ambient, Widget button) =>
          tester.pumpWidget(
            StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ambient,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Center(child: button),
              ),
            ),
          );
      final dark = _themeOf(ThemeMode.dark);
      final light = _themeOf(ThemeMode.light);

      await pumpIn(
        ThemeMode.light,
        _widget(style: StratumButtonStyle.filled, themeMode: ThemeMode.dark),
      );
      expect(
        _fills(tester).single,
        isSameColorAs(dark.color.button.filled.normal),
      );
      expect(
        tester.widget<Icon>(_glyph).color,
        isSameColorAs(dark.color.icon.defaults.primaryInverse),
      );
      expect(
        dark.color.button.filled.normal,
        isNot(isSameColorAs(light.color.button.filled.normal)),
      );

      await pumpIn(
        ThemeMode.light,
        _widget(loading: true, themeMode: ThemeMode.dark),
      );
      final arc = tester
          .widget<CircularProgressIndicator>(
            find.descendant(
              of: _spinner,
              matching: find.byType(CircularProgressIndicator),
            ),
          )
          .valueColor!
          .value!;
      expect(arc, isSameColorAs(dark.color.icon.defaults.tertiary));

      await pumpIn(
        ThemeMode.light,
        _widget(loading: true, progress: 0.4, themeMode: ThemeMode.dark),
      );
      expect(
        tester.widget<LinearProgressIndicator>(_bar).color,
        isSameColorAs(dark.color.background.defaults.normalInverse),
      );
    });

    testWidgets('a forced theme mode drives the hover overlay over the '
        'ambient mode', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: _widget(
                state: FullWidgetState.hovered,
                themeMode: ThemeMode.dark,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dark = _themeOf(ThemeMode.dark);
      expect(_overlay(tester), isSameColorAs(dark.color.state.hover));
      expect(
        dark.color.state.hover,
        isNot(isSameColorAs(_themeOf(ThemeMode.light).color.state.hover)),
      );
    });

    testWidgets('a tap on a busy button plays no feedback and shows the basic '
        'cursor', (tester) async {
      final sounds = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemSound.play') {
            sounds.add('${call.arguments}');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(themedHost(_widget()));
        await tester.tap(_subject);
        await tester.pump();
        expect(sounds, isNotEmpty);
        sounds.clear();
        await tester.pumpWidget(themedHost(_widget(loading: true)));
        await tester.tap(_subject);
        await tester.pump();
        expect(sounds, isEmpty);
      });
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      await _hover(tester);
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.basic,
      );
    });

    testWidgets('spinnerMetrics draws the arc in a box of the glyph side at '
        'its stroke, while a sibling with none keeps the step arc', (
      tester,
    ) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.medium)
          .copyWith(side: 40, stroke: 4);
      await tester.pumpWidget(
        themedHost(_widget(loading: true, spinnerMetrics: metrics)),
      );
      expect(tester.getSize(_spinner), const Size.square(20));
      expect(_arcStroke(tester), 4);
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      expect(tester.getSize(_spinner), const Size.square(20));
      expect(_arcStroke(tester), 2);
    });

    testWidgets('progressBarMetrics draws the bar at its thickness across '
        'the glyph box, while a sibling with none keeps the small step', (
      tester,
    ) async {
      final metrics = StratumProgressBarMetrics.of(WidgetSize.small)
          .copyWith(thickness: 6);
      await tester.pumpWidget(
        themedHost(
          _widget(loading: true, progress: 0.4, progressBarMetrics: metrics),
        ),
      );
      expect(tester.widget<LinearProgressIndicator>(_bar).minHeight, 6);
      expect(tester.getSize(_bar).width, 20);
      await tester.pumpWidget(
        themedHost(_widget(loading: true, progress: 0.4)),
      );
      expect(tester.widget<LinearProgressIndicator>(_bar).minHeight, 2);
      expect(tester.getSize(_bar).width, 20);
    });
  });

  group('StratumIconButton metrics', () {
    testWidgets('metrics with another glyph side draws it, while a sibling '
        'with none keeps the step glyph', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final metrics = StratumIconButtonMetrics.of(WidgetSize.medium)
            .copyWith(glyphSide: 16);
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.medium, metrics: metrics)),
        );
        expect(tester.getSize(_glyph), const Size.square(16));
        expect(tester.getSize(_subject), const Size.square(40));
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.medium)));
        expect(tester.getSize(_glyph), const Size.square(20));
      });
    });

    testWidgets('metrics with another side draws it, while a custom size '
        'still wins over it', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final metrics = StratumIconButtonMetrics.of(WidgetSize.medium)
            .copyWith(side: 52);
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.medium, metrics: metrics)),
        );
        expect(tester.getSize(_subject), const Size.square(52));
        await tester.pumpWidget(
          themedHost(
            _widget(size: WidgetSize.medium, metrics: metrics, customSize: 44),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(_subject), const Size.square(44));
      });
    });

    testWidgets('a custom style side and glyph side win over metrics', (
      tester,
    ) async {
      final metrics = StratumIconButtonMetrics.of(WidgetSize.medium)
          .copyWith(side: 52, glyphSide: 24);
      await tester.pumpWidget(
        themedHost(
          _widget(
            size: WidgetSize.medium,
            metrics: metrics,
            customStyle: const StratumIconButtonCustomStyle(
              side: 60,
              glyphSide: 30,
            ),
          ),
        ),
      );
      expect(tester.getSize(_subject), const Size.square(60));
      expect(tester.getSize(_glyph), const Size.square(30));
    });

    testWidgets('metrics padding sets the padding of every step', (
      tester,
    ) async {
      final metrics = StratumIconButtonMetrics.of(WidgetSize.small)
          .copyWith(padding: 5);
      await tester.pumpWidget(
        themedHost(_widget(size: WidgetSize.small, metrics: metrics)),
      );
      expect(_boxStyle(tester).padding, const EdgeInsets.all(5));
    });

    for (final MapEntry(key: size, value: padding) in {
      WidgetSize.small: 8.0,
      WidgetSize.medium: 10.0,
      WidgetSize.large: 12.0,
      WidgetSize.huge: 14.0,
      WidgetSize.extraHuge: 14.0,
    }.entries) {
      testWidgets('the ${size.name} step draws its Figma padding', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        expect(_boxStyle(tester).padding, EdgeInsets.all(padding));
      });
    }

    for (final MapEntry(key: size, value: token) in {
      WidgetSize.small: '2xs',
      WidgetSize.medium: 'xs',
      WidgetSize.large: 'sm',
    }.entries) {
      testWidgets("the ${size.name} padding takes the theme's space.$token "
          'token', (tester) async {
        final themed = fakeTheme.copyWith(
          space: {
            ...fakeTheme.space,
            token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
          },
        );
        await tester.pumpWidget(themedHost(_widget(size: size), theme: themed));
        expect(_boxStyle(tester).padding, const EdgeInsets.all(3));
      });
    }

    testWidgets('the huge step draws 14 px of padding, and a metrics '
        'padding of 0 draws none', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.huge)));
        expect(_boxStyle(tester).padding, const EdgeInsets.all(14));
        final metrics = StratumIconButtonMetrics.of(WidgetSize.huge)
            .copyWith(padding: 0);
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.huge, metrics: metrics)),
        );
        expect(_boxStyle(tester).padding, EdgeInsets.zero);
        expect(tester.getSize(_glyph), const Size.square(28));
      });
    });

    testWidgets('a metrics override with no padding at the huge size keeps '
        "the huge step's 14 px padding", (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              size: WidgetSize.huge,
              metrics: const StratumIconButtonMetrics(side: 56, glyphSide: 28),
            ),
          ),
        );
        expect(_boxStyle(tester).padding, const EdgeInsets.all(14));
      });
    });

    testWidgets('a custom size keeps the padding of its step whatever side '
        'the metrics name', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.medium, customSize: 44)),
        );
        final plain = _boxStyle(tester).padding;
        final metrics = StratumIconButtonMetrics.of(WidgetSize.medium)
            .copyWith(side: 52);
        await tester.pumpWidget(
          themedHost(
            _widget(size: WidgetSize.medium, customSize: 44, metrics: metrics),
          ),
        );
        expect(_boxStyle(tester).padding, plain);
        expect(plain, const EdgeInsets.all(10));
      });
    });

    for (final MapEntry(key: size, value: token) in {
      WidgetSize.small: 'sm',
      WidgetSize.medium: 'md',
      WidgetSize.large: 'md',
      WidgetSize.huge: 'md',
      WidgetSize.extraHuge: 'md',
    }.entries) {
      testWidgets("the ${size.name} corner radius takes the theme's "
          'radius.$token token', (tester) async {
        final themed = fakeTheme.copyWith(
          radius: {
            ...fakeTheme.radius,
            token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
          },
        );
        await tester.pumpWidget(themedHost(_widget(size: size), theme: themed));
        expect(_boxStyle(tester).borderRadius, BorderRadius.circular(3));
      });
    }
  });

  group('StratumIconButton custom size', () {
    testWidgets('a custom size draws that square side with the glyph of the '
        'largest step that fits', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 44)));
        expect(tester.getSize(_subject), const Size.square(44));
        expect(tester.getSize(_glyph), const Size.square(20));
      });
    });

    testWidgets("a custom size of 56 takes the huge step's glyph and padding", (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 56)));
        expect(tester.getSize(_glyph), const Size.square(28));
        expect(_boxStyle(tester).padding, const EdgeInsets.all(14));
      });
    });

    testWidgets('a custom size above the largest step takes the largest '
        'step glyph', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 80)));
        expect(tester.getSize(_subject), const Size.square(80));
        expect(tester.getSize(_glyph), const Size.square(28));
      });
    });

    testWidgets('a custom size of 20 below the smallest step keeps the '
        'step glyph and busy spinner', (tester) async {
      final tiny = StratumIconButtonMetrics.of(WidgetSize.tiny).glyphSide;
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 20)));
        expect(_boxStyle(tester).width, 20);
        expect(tester.getSize(_glyph), Size.square(tiny));
        await tester.pumpWidget(
          themedHost(_widget(customSize: 20, loading: true)),
        );
        expect(_boxStyle(tester).width, 20);
        expect(tester.getSize(_spinner), Size.square(tiny));
      });
    });

    testWidgets('a custom size of 28 takes the tiny step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 28)));
        final style = _boxStyle(tester);
        expect(style.width, 28);
        expect(tester.getSize(_glyph), const Size.square(16));
        expect(style.borderRadius, BorderRadius.circular(6));
        expect(style.padding, const EdgeInsets.all(4));
      });
    });

    testWidgets('a custom size below the step glyph grows the box to the '
        'glyph so the glyph and busy spinner are never clipped', (
      tester,
    ) async {
      final small = StratumIconButtonMetrics.of(WidgetSize.small).glyphSide;
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 10)));
        expect(_boxStyle(tester).width, small);
        expect(tester.getSize(_glyph), Size.square(small));
        await tester.pumpWidget(
          themedHost(_widget(customSize: 10, loading: true)),
        );
        expect(_boxStyle(tester).width, small);
        expect(tester.getSize(_spinner), Size.square(small));
      });
    });

    testWidgets('the instance style side wins over a custom size', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              customSize: 44,
              customStyle: const StratumIconButtonCustomStyle(side: 60),
            ),
          ),
        );
        expect(tester.getSize(_subject), const Size.square(60));
      });
    });

    testWidgets('a custom size wins over the size step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.large, customSize: 44)),
        );
        expect(tester.getSize(_subject), const Size.square(44));
        expect(tester.getSize(_glyph), const Size.square(20));
      });
    });

    for (final platform in [
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    ]) {
      for (final size in [WidgetSize.tiny, WidgetSize.extraTiny]) {
        testWidgets(
          "target size: a ${size.name} button's target is its 24 px box on "
          '${platform.name}',
          (tester) async {
            final handle = tester.ensureSemantics();
            await _withTargetPlatform(platform, () async {
              await tester.pumpWidget(themedHost(_widget(size: size)));
              await expectLater(
                tester,
                meetsGuideline(
                  const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
                ),
              );
              final node = tester.getSemantics(find.bySemanticsLabel(_label));
              expect(node.rect.size, const Size.square(24));
            });
            handle.dispose();
          },
        );
      }
    }

    testWidgets('target size: a tiny size with a custom size keeps the '
        'platform tap target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(size: WidgetSize.tiny, customSize: 20)),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets(
        'target size: a tiny size whose box is drawn under 24 px keeps a '
        'tap target of at least 24 px on ${platform.name}',
        (tester) async {
          final handle = tester.ensureSemantics();
          await _withTargetPlatform(platform, () async {
            final subjects = <Widget>[
              _widget(
                size: WidgetSize.tiny,
                customStyle: const StratumIconButtonCustomStyle(
                  side: 16,
                  glyphSide: 12,
                ),
              ),
              _widget(
                size: WidgetSize.tiny,
                metrics: const StratumIconButtonMetrics(
                  side: 16,
                  glyphSide: 12,
                ),
              ),
            ];
            for (final subject in subjects) {
              await tester.pumpWidget(themedHost(subject));
              await expectLater(
                tester,
                meetsGuideline(
                  const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
                ),
              );
            }
          });
          handle.dispose();
        },
      );
    }

    testWidgets('target size: a host that sizes its own platform target '
        'keeps it at the tiny size', (tester) async {
      final handle = tester.ensureSemantics();
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(
            StratumIconButton(
              icon: PhosphorIconsRegular.trash,
              semanticLabel: _label,
              size: WidgetSize.tiny,
              tapTargetSize: TapTargetSize.platform,
              onPressed: () {},
            ),
          ),
        );
        final node = tester.getSemantics(find.bySemanticsLabel(_label));
        expect(node.rect.size, const Size.square(48));
      });
      handle.dispose();
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets(
        'target size: a tiny theme default with no size draws a 24 px '
        'target on ${platform.name}',
        (tester) async {
          final handle = tester.ensureSemantics();
          await _withTargetPlatform(platform, () async {
            final themed = fakeTheme.copyWith(
              defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.tiny),
            );
            await tester.pumpWidget(themedHost(_widget(), theme: themed));
            final node = tester.getSemantics(find.bySemanticsLabel(_label));
            expect(node.rect.size, const Size.square(24));
          });
          handle.dispose();
        },
      );
    }

    // Boundaries of the custom size's step switch: radius and padding pick
    // the step the size lands on, and a custom size keeps the platform target.
    for (final (size, radius, padding) in [
      (23.9, 6.0, 0.0),
      (24.0, 6.0, 4.0),
      (31.9, 6.0, 4.0),
      (32.0, 8.0, 8.0),
    ]) {
      testWidgets('a custom size of $size lands on the '
          '${radius == 6 ? 'tiny' : 'small'} step with the platform '
          'tap target', (tester) async {
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(TargetPlatform.android, () async {
          await tester.pumpWidget(themedHost(_widget(customSize: size)));
          final style = _boxStyle(tester);
          expect(style.width, size);
          expect(style.borderRadius, BorderRadius.circular(radius));
          expect(style.padding, EdgeInsets.all(padding));
          final node = tester.getSemantics(find.bySemanticsLabel(_label));
          expect(node.rect.size, const Size.square(48));
        });
        handle.dispose();
      });
    }

    testWidgets('target size: a custom size of 20 keeps the platform tap '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(customSize: 20)));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('a loading button at a custom size keeps its box and draws '
        'the spinner at the step glyph side', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(customSize: 44, loading: true)),
        );
        expect(tester.getSize(_subject), const Size.square(44));
        expect(tester.getSize(_spinner), const Size.square(20));
      });
    });
  });

  group('StratumIconButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    testWidgets('a pointer resting on the button shows its name as the '
        'tooltip with no change by the caller', (tester) async {
      await tester.pumpWidget(_overlayHost(_widget()));
      expect(_tooltipBubble, findsNothing);

      await _restOnButton(tester);

      expect(_tooltipBubble, findsOneWidget);
      expect(_bubbleText(_label), findsOneWidget);
    });

    testWidgets('a tooltip text replaces the name in the bubble and reads '
        'after the name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _overlayHost(_widget(tooltip: 'Remove this comment')),
      );

      await _restOnButton(tester);

      expect(_bubbleText('Remove this comment'), findsOneWidget);
      expect(_bubbleText(_label), findsNothing);
      final readings = _readings(tester);
      expect(readings, hasLength(1));
      expect(readings.single.label, _label);
      expect(readings.single.tooltip, 'Remove this comment');
      handle.dispose();
    });

    testWidgets('an empty tooltip shows none and the name still reads', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_overlayHost(_widget(tooltip: '')));

      await _restOnButton(tester);

      expect(tester.takeException(), isNull);
      expect(_tooltipBubble, findsNothing);
      final readings = _readings(tester);
      expect(readings, hasLength(1));
      expect(readings.single.label, _label);
      expect(readings.single.tooltip, isEmpty);
      handle.dispose();
    });

    testWidgets('screen reader: one button node reads the name once while '
        'the tooltip shows', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_overlayHost(_widget()));

      await _restOnButton(tester);

      expect(_tooltipBubble, findsOneWidget);
      expect(_buttonNodes(tester), hasLength(1));
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      final readings = _readings(tester);
      expect(readings, hasLength(1));
      expect(readings.single.label, _label);
      expect(readings.single.tooltip, isEmpty);
      handle.dispose();
    });

    testWidgets('keyboard and focus: a loading button keeps focus and opens '
        'its tooltip on focus', (tester) async {
      await tester.pumpWidget(_overlayHost(_widget(loading: true)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        find.descendant(
          of: find.descendant(
            of: _subject,
            matching: find.byType(StratumInkWell),
          ),
          matching: find.byElementPredicate(
            (element) => identical(element, focused),
          ),
        ),
        findsOneWidget,
      );
      expect(_tooltipBubble, findsOneWidget);
      expect(_bubbleText(_label), findsOneWidget);
    });

    for (final (platform, customSize, atTop) in [
      (TargetPlatform.android, null, false),
      (TargetPlatform.iOS, null, false),
      (TargetPlatform.macOS, 20.0, false),
      (TargetPlatform.android, null, true),
    ]) {
      final where = atTop ? 'below' : 'above';
      testWidgets('the tail tip sits 3 px from the drawn button, not '
          'from its grown tap target, $where it on ${platform.name}', (
        tester,
      ) async {
        await _withTargetPlatform(platform, () async {
          final button = _widget(customSize: customSize);
          await tester.pumpWidget(
            _overlayHost(
              atTop
                  ? Align(alignment: Alignment.topCenter, child: button)
                  : button,
            ),
          );
          await _restOnButton(tester);

          final drawn = tester.getRect(_drawnBox);
          final bubble = tester.getRect(_tooltipBubble);
          expect(drawn.size, isNot(tester.getSize(_subject)));
          expect(
            atTop ? bubble.top - drawn.bottom : drawn.top - bubble.bottom,
            moreOrLessEquals(3),
          );
        });
      });
    }

    testWidgets('a hover and a long press on the grown tap target past the '
        'drawn button open the tooltip', (tester) async {
      await tester.pumpWidget(_overlayHost(_widget()));
      final outside = tester.getRect(_subject).topLeft + const Offset(1, 1);
      expect(tester.getRect(_drawnBox).contains(outside), isFalse);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(outside);
      await tester.pump(tooltipHoverDelay + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(_bubbleText(_label), findsOneWidget);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_tooltipBubble, findsNothing);

      final finger = await tester.startGesture(outside);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(_bubbleText(_label), findsOneWidget);
      await finger.up();
    });

    testWidgets('a disabled button shows its tooltip on hover', (tester) async {
      await tester.pumpWidget(_overlayHost(_widget(disabled: true)));

      await _restOnButton(tester);

      expect(_bubbleText(_label), findsOneWidget);
    });

    testWidgets('a disabled button shows its tooltip on a long press and '
        'runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _overlayHost(_widget(disabled: true, onPressed: () => presses++)),
      );

      final finger = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(_bubbleText(_label), findsOneWidget);

      await finger.up();
      await tester.pump();
      expect(presses, 0);
    });

    testWidgets('keyboard and focus: Escape closes only the tooltip and the '
        'next Escape reaches the surface', (tester) async {
      var surfaceEscapes = 0;
      await tester.pumpWidget(
        _overlayHost(
          Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.escape):
                  _SurfaceEscapeIntent(),
            },
            child: Actions(
              actions: {
                _SurfaceEscapeIntent: CallbackAction<_SurfaceEscapeIntent>(
                  onInvoke: (_) => surfaceEscapes++,
                ),
              },
              child: _widget(),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_tooltipBubble, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_tooltipBubble, findsNothing);
      expect(surfaceEscapes, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(surfaceEscapes, 1);
    });

    testWidgets('a button keeps the platform tap area unless a scope above '
        'shrink-wraps it', (tester) async {
      await tester.pumpWidget(
        themedHost(Center(child: _widget(size: WidgetSize.small))),
      );
      final padded = tester.getSize(_subject);
      await tester.pumpWidget(
        themedHost(
          Center(
            child: ButtonBarScope(
              tapTargetSize: TapTargetSize.shrinkWrap,
              child: _widget(size: WidgetSize.small),
            ),
          ),
        ),
      );
      expect(padded.shortestSide, greaterThanOrEqualTo(48));
      expect(
        tester.getSize(_subject).shortestSide,
        lessThan(padded.shortestSide),
      );
    });

    testWidgets('mouse cursor: the enabled tap cursor, the '
        'forbidden cursor while disabled, unchanged by the tooltip', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(_overlayHost(withCursorSentinel(_widget())));
        expect(
          await cursorAt(tester, tester.getCenter(_subject)),
          enabledTapCursor,
        );
        await tester.pumpWidget(
          _overlayHost(withCursorSentinel(_widget(disabled: true))),
        );
        await tester.pumpAndSettle();
        expect(
          await cursorAt(tester, tester.getCenter(_subject)),
          SystemMouseCursors.forbidden,
        );
      });
    });
  });

  group('StratumIconButton on a picture', () {
    testWidgets('each style with no opaque fill draws the look of its spot, '
        'and an opaque one keeps its own', (tester) async {
      final theme = defaultThemeSet.light;
      for (final style in StratumButtonStyle.values) {
        final spot = await _showOnPicture(
          tester,
          _widget(style: style),
          picture: solidPicture(_black),
        );
        await tester.pumpAndSettle();
        final own = _contract(style, theme);
        final takesLook =
            style == StratumButtonStyle.shaded || (own.fill?.a ?? 0) < 1;
        final fill = takesLook ? spot().fill : own.fill!;
        final glyph = takesLook ? spot().content : own.glyph;

        expect(_fills(tester), [isSameColorAs(fill)], reason: style.name);
        expect(_glyphColor(tester), isSameColorAs(glyph), reason: style.name);
        await tester.pumpWidget(const SizedBox());
      }
    });

    for (final style in [StratumButtonStyle.shaded, StratumButtonStyle.ghost]) {
      testWidgets('the fill darkens on a hover and again on a press, with no '
          'overlay on top: ${style.name}', (tester) async {
        final spot = await _showOnPicture(
          tester,
          _widget(style: style),
          picture: solidPicture(_white),
        );
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(spot().fill)]);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(_subject));
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(spot().hoverFill)]);
        expect(_overlay(tester), isNull);

        await mouse.down(tester.getCenter(_subject));
        await tester.pump(kPressTimeout);
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(spot().pressFill)]);
        expect(_overlay(tester), isNull);
        await mouse.up();
      });
    }

    testWidgets(
      'a translucent custom background, and a custom foreground, each '
      'win over the look',
      (tester) async {
        const own = Color(0x80FF0000);
        var spot = await _showOnPicture(
          tester,
          _widget(
            style: StratumButtonStyle.ghost,
            customStyle: const StratumIconButtonCustomStyle(background: own),
          ),
          picture: solidPicture(_black),
        );
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(own)]);
        expect(_glyphColor(tester), isSameColorAs(spot().content));

        await tester.pumpWidget(const SizedBox());
        spot = await _showOnPicture(
          tester,
          _widget(
            style: StratumButtonStyle.ghost,
            customStyle: const StratumIconButtonCustomStyle(foreground: own),
          ),
          picture: solidPicture(_black),
        );
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(spot().fill)]);
        expect(_glyphColor(tester), isSameColorAs(own));
      },
    );

    testWidgets('the glyph color of a button bar above gives way to the look', (
      tester,
    ) async {
      final spot = await _showOnPicture(
        tester,
        ButtonBarScope(
          tapTargetSize: TapTargetSize.platform,
          iconForeground: const Color(0xFFFF0000),
          child: _widget(style: StratumButtonStyle.ghost),
        ),
        picture: solidPicture(_black),
      );
      await tester.pumpAndSettle();

      expect(_glyphColor(tester), isSameColorAs(spot().content));
    });

    testWidgets('contrast in every theme: over a white, a black, and a half '
        'white, half black picture the glyph holds 4.5:1 at rest, hovered, '
        'and pressed', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark!,
        defaultThemeSet.highContrastLight!,
        defaultThemeSet.highContrastDark!,
      ];
      for (final theme in themes) {
        for (final style in [
          StratumButtonStyle.shaded,
          StratumButtonStyle.ghost,
        ]) {
          for (final MapEntry(key: name, value: (picture, colors))
              in _pictures.entries) {
            await _showOnPicture(
              tester,
              _widget(style: style),
              picture: picture(),
              theme: theme,
            );
            await tester.pumpAndSettle();
            void expectReadable(String state) => expect(
              _worstContrast(
                _glyphColor(tester),
                _fills(tester).single,
                colors,
              ),
              greaterThanOrEqualTo(4.5),
              reason: '${themes.indexOf(theme)} ${style.name} $name $state',
            );

            expectReadable('at rest');
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            await mouse.addPointer(location: Offset.zero);
            await mouse.moveTo(tester.getCenter(_subject));
            await tester.pumpAndSettle();
            expectReadable('hovered');
            await mouse.down(tester.getCenter(_subject));
            await tester.pump(kPressTimeout);
            await tester.pumpAndSettle();
            expectReadable('pressed');
            await mouse.up();
            await mouse.removePointer();
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
    });

    testWidgets('keyboard and focus: on a picture the focused button shows two '
        'ring lines', (tester) async {
      await _showOnPicture(
        tester,
        _widget(style: StratumButtonStyle.ghost),
        picture: solidPicture(_white),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final lines = <Color>[];

      expect(
        tester.renderObject(
          find.descendant(
            of: _subject,
            matching: find.byType(StratumFocusBorder),
          ),
        ),
        paints..everything((method, arguments) {
          if (method == #drawDRRect) {
            lines.add(arguments.whereType<Paint>().single.color);
          }
          return true;
        }),
      );
      expect(
        lines,
        unorderedEquals([isSameColorAs(_white), isSameColorAs(_black)]),
      );
    });

    testWidgets('reduced motion: on a picture the change of look jumps', (
      tester,
    ) async {
      final button = _widget(style: StratumButtonStyle.ghost);
      await _showOnPicture(
        tester,
        button,
        picture: solidPicture(_black),
        reducedMotion: true,
      );
      await outlastLastReading(tester);
      final spot = await _showOnPicture(
        tester,
        button,
        picture: solidPicture(_white),
        reducedMotion: true,
      );

      expect(_fills(tester), [isSameColorAs(spot().fill)]);
      expect(_glyphColor(tester), isSameColorAs(_black));
    });

    testWidgets('a disabled button on a picture dims the same look', (
      tester,
    ) async {
      final spot = await _showOnPicture(
        tester,
        _widget(style: StratumButtonStyle.ghost, disabled: true),
        picture: solidPicture(_white),
      );
      await tester.pumpAndSettle();
      final dimming = find
          .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
          .first;

      expect(_fills(tester), [isSameColorAs(spot().fill)]);
      expect(_glyphColor(tester), isSameColorAs(spot().content));
      expect(
        tester.widget<AnimatedOpacity>(dimming).opacity,
        defaultThemeSet.light.opacity.disabled,
      );
    });
  });
}
