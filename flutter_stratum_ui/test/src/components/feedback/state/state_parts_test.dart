import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderParagraph, RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_logo_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_wrap.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../message_look_helpers.dart';
import 'painted_art_helpers.dart';

const _title = 'Nothing found';
const _description = 'Try another word or clear the filter.';

const _retry = 'Retry';
const _dismiss = 'Dismiss';
const _back = 'Go back';

enum _Accent { light, medium, strong }

/// How one state widget is built from the parts both state widgets share.
typedef _Build = Widget Function({
  _Accent accent,
  Widget? icon,
  WidgetSize? size,
  StratumStateKind kind,
  Color? color,
  Widget? brandMark,
  StratumStateActions? actions,
  ThemeMode? themeMode,
  bool center,
});

Widget _empty({
  _Accent accent = _Accent.strong,
  Widget? icon,
  WidgetSize? size,
  StratumStateKind kind = StratumStateKind.positive,
  Color? color,
  Widget? brandMark,
  StratumStateActions? actions,
  ThemeMode? themeMode,
  bool center = false,
}) => StratumEmptyStateSection(
  title: _title,
  description: _description,
  icon: icon,
  accent: switch (accent) {
    _Accent.light => StratumEmptyStateSectionAccent.light,
    _Accent.medium => StratumEmptyStateSectionAccent.medium,
    _Accent.strong => StratumEmptyStateSectionAccent.strong,
  },
  size: size,
  stateKind: kind,
  stateIconColor: color,
  brandMark: brandMark,
  actions: actions,
  themeMode: themeMode,
  center: center,
);

Widget _state({
  _Accent accent = _Accent.strong,
  Widget? icon,
  WidgetSize? size,
  StratumStateKind kind = StratumStateKind.positive,
  Color? color,
  Widget? brandMark,
  StratumStateActions? actions,
  ThemeMode? themeMode,
  bool center = false,
}) => StratumStateSection(
  title: _title,
  description: _description,
  type: StratumStateSectionType.icon,
  icon: icon,
  accent: switch (accent) {
    _Accent.light => StratumStateSectionAccent.light,
    _Accent.medium => StratumStateSectionAccent.medium,
    _Accent.strong => StratumStateSectionAccent.strong,
  },
  size: size,
  stateKind: kind,
  stateIconColor: color,
  brandMark: brandMark,
  actions: actions,
  themeMode: themeMode,
  center: center,
);

/// The state widgets, each through its public constructor.
final Map<String, _Build> _sections = {
  'StratumEmptyStateSection': _empty,
  'StratumStateSection': _state,
};

/// The state widgets built with no center value set.
final Map<String, Widget Function(StratumStateActions)> _withoutCenter = {
  'StratumEmptyStateSection': (actions) => StratumEmptyStateSection(
    title: _title,
    description: _description,
    actions: actions,
  ),
  'StratumStateSection': (actions) => StratumStateSection(
    title: _title,
    description: _description,
    type: StratumStateSectionType.icon,
    actions: actions,
  ),
};

/// Each position with whether it draws tertiary first (the reversed order).
const List<(StratumBottomActionsPosition, bool)> _positionOrders = [
  (StratumBottomActionsPosition.start, false),
  (StratumBottomActionsPosition.end, true),
  (StratumBottomActionsPosition.center, true),
  (StratumBottomActionsPosition.horizontal, true),
  (StratumBottomActionsPosition.horizontalResponsive, true),
  (StratumBottomActionsPosition.vertical, false),
];

const List<WidgetSize> _steps = [
  WidgetSize.large,
  WidgetSize.medium,
  WidgetSize.small,
];

Finder get _stateIcon => find.byType(StateIcon);

/// The square's fill and the ring's color, read from the decorations because
/// the recording paint context cannot record the tinted placeholder logo.
({Color fill, Color ring}) _squareColors(WidgetTester tester) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.descendant(of: _stateIcon, matching: find.byType(DecoratedBox)),
  );
  final fill = boxes.firstWhere(
    (box) => box.position == DecorationPosition.background,
  );
  final ring = boxes.firstWhere(
    (box) => box.position == DecorationPosition.foreground,
  );
  return (
    fill: (fill.decoration as StyleDecoration).color!,
    ring: ((ring.decoration as BoxDecoration).border! as Border).top.color,
  );
}

Finder get _actionRow => find.byType(StateActionRow);
Finder get _logo => find.byWidgetPredicate(
  (widget) =>
      widget is StratumArtworkImage &&
      widget.artwork == StratumLogoMarks.stratumLogo,
);

/// The state widget named [name].
Finder _section(String name) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == name);

Finder _button(String label) => find.widgetWithText(StratumButton, label);

void _noop() {}

StratumFeedbackAction _action(String label, [VoidCallback? onPressed]) =>
    StratumFeedbackAction(label: label, onPressed: onPressed ?? _noop);

StratumStateActions _buttons({
  StratumBottomActionsPosition? position,
  bool primary = true,
  bool secondary = true,
  bool tertiary = true,
}) {
  final first = primary ? _action(_retry) : null;
  final second = secondary ? _action(_dismiss) : null;
  final third = tertiary ? _action(_back) : null;
  return position == null
      ? StratumStateActions.buttons(
          primary: first,
          secondary: second,
          tertiary: third,
        )
      : StratumStateActions.buttons(
          primary: first,
          secondary: second,
          tertiary: third,
          position: position,
        );
}

/// [fakeTheme] whose `logo` slot holds an svg file.
final StratumThemeData _themeWithLogo = fakeTheme.copyWith(
  assets: StratumAssetTokens.fromMap({
    'logo': const StratumThemeAsset(
      kind: StratumAssetKind.svg,
      path: 'themes/app/logo.svg',
    ),
  }),
);

const _brandMark = SizedBox.square(key: ValueKey('brand-mark'), dimension: 24);

const _lightLogoPath = 'themes/app/logo-light.svg';
const _darkLogoPath = 'themes/app/logo-dark.svg';

StratumAssetTokens _logoSlot(String path) => StratumAssetTokens.fromMap({
  'logo': StratumThemeAsset(kind: StratumAssetKind.svg, path: path),
});

/// [child] in a light app whose light data holds [light] and whose dark data
/// holds [dark] in the `logo` slot; a null side leaves its slot empty.
Widget _lightAppHost(Widget child, {String? light, String? dark}) =>
    _lightAppHostOf(
      child,
      StratumThemeSet(
        light: light == null
            ? fakeTheme
            : fakeTheme.copyWith(assets: _logoSlot(light)),
        dark: dark == null
            ? defaultThemeSet.dark!
            : defaultThemeSet.dark!.copyWith(assets: _logoSlot(dark)),
      ),
    );

Widget _lightAppHostOf(
  Widget child,
  StratumThemeSet themes, {
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
}) => StratumThemeApplication(
  themes: themes,
  themeMode: ThemeMode.light,
  highContrast: highContrast,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// The svg the `logo` slot draws from [path].
Finder _svgAt(String path) => find.byWidgetPredicate((widget) {
  if (widget is! SvgPicture) return false;
  final loader = widget.bytesLoader;
  return loader is SvgAssetLoader && loader.assetName == path;
});

/// A layer, at the schema that takes a pair in an asset slot, whose `logo`
/// slot holds a light and a dark file.
const _logoPairLayer = r'''
$schema: stratum-theme/v2.8.0
assets:
  logo: { light: logo-light.svg, dark: logo-dark.svg }
''';

StratumThemeSet _logoPairSet() => StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: const StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeSource,
    ),
    layers: const [
      StratumThemeSource(
        id: 'brand',
        folder: 'themes/brand',
        yaml: _logoPairLayer,
      ),
    ],
  ),
);

/// The mark, ring, fill, and glyph color [kind] draws in [fakeTheme].
({IconData? glyph, Color ring, Color fill, Color glyphColor}) _look(
  StratumStateKind kind,
) {
  final c = fakeTheme.color;
  final inverse = c.icon.defaults.primaryInverse;
  final surface = c.background.defaults.surface;
  return switch (kind) {
    StratumStateKind.positive => (
      glyph: PhosphorIconsFill.checkFat,
      ring: c.background.subtle.positive,
      fill: c.icon.color.positive,
      glyphColor: inverse,
    ),
    StratumStateKind.info => (
      glyph: PhosphorIconsFill.info,
      ring: c.background.subtle.blue,
      fill: c.icon.color.blue,
      glyphColor: inverse,
    ),
    StratumStateKind.warning => (
      glyph: PhosphorIconsFill.warningDiamond,
      ring: c.background.subtle.warning,
      fill: c.icon.color.warning,
      glyphColor: inverse,
    ),
    StratumStateKind.negative => (
      glyph: PhosphorIconsFill.warning,
      ring: c.background.subtle.negative,
      fill: c.icon.color.negative,
      glyphColor: inverse,
    ),
    StratumStateKind.search => (
      glyph: PhosphorIconsRegular.magnifyingGlass,
      ring: c.transparent.p4Inverse,
      fill: c.transparent.p4Inverse,
      glyphColor: c.icon.defaults.primary,
    ),
    StratumStateKind.brand => (
      glyph: null,
      ring: surface,
      fill: surface,
      glyphColor: surface,
    ),
  };
}

Finder _glyphOf(IconData glyph) =>
    find.descendant(of: _stateIcon, matching: find.byIcon(glyph));

/// The least gap between the text and the row for [accent] at [size].
double _contentGap(_Accent accent, WidgetSize size) => switch (size) {
  WidgetSize.large => 24,
  WidgetSize.medium => accent == _Accent.strong ? 12 : 16,
  _ => 8,
};

/// The look each slot draws for [accent].
({
  StratumButtonStyle primary,
  StratumButtonStyle secondary,
  StratumButtonStyle tertiary,
})
_looks(_Accent accent) => accent == _Accent.strong
    ? (
        primary: StratumButtonStyle.filledBrand,
        secondary: StratumButtonStyle.outline,
        tertiary: StratumButtonStyle.ghost,
      )
    : (
        primary: StratumButtonStyle.outline,
        secondary: StratumButtonStyle.ghost,
        tertiary: StratumButtonStyle.ghost,
      );

const ValueKey<String> _wrapKey = ValueKey('wrap');
const ValueKey<String> _graphicKey = ValueKey('graphic');
const ValueKey<String> _contentKey = ValueKey('content');
const double _graphicSide = 40;
const double _contentHeight = 50;

/// A [StateWrap] of a 40 px square graphic and a 50 px tall content, in a
/// parent [width] wide.
Widget _wrap({
  required double width,
  double gap = 24,
  double contentMinWidth = 280,
  double graphicMinWidth = 0,
  bool center = false,
  TextDirection textDirection = TextDirection.ltr,
}) => Directionality(
  textDirection: textDirection,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: StateWrap(
        key: _wrapKey,
        gap: gap,
        contentMinWidth: contentMinWidth,
        graphicMinWidth: graphicMinWidth,
        center: center,
        graphic: const SizedBox.square(
          key: _graphicKey,
          dimension: _graphicSide,
        ),
        content: const SizedBox(key: _contentKey, height: _contentHeight),
      ),
    ),
  ),
);

/// A [StateWrap] of a 40 px square graphic and [content], in a parent
/// [width] wide.
Widget _wrapAround({required double width, required Widget content}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: StateWrap(
            key: _wrapKey,
            gap: 24,
            contentMinWidth: 280,
            graphic: const SizedBox.square(
              key: _graphicKey,
              dimension: _graphicSide,
            ),
            content: content,
          ),
        ),
      ),
    );

/// Calls [onLayout] each time its render object lays out.
class _CountingLayout extends SingleChildRenderObjectWidget {
  const new({required this.onLayout, required super.child});

  final VoidCallback onLayout;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCountingLayout(onLayout);
}

class _RenderCountingLayout extends RenderProxyBox {
  new(this.onLayout);

  final VoidCallback onLayout;

  @override
  void performLayout() {
    onLayout();
    super.performLayout();
  }
}

Rect _rectOf(WidgetTester tester, Key key) {
  final origin = tester.getTopLeft(find.byKey(_wrapKey));
  return tester.getRect(find.byKey(key)).shift(-origin);
}

/// The glyph [icon] paints: its color and size.
({Color color, double size}) _paintedGlyph(WidgetTester tester, IconData icon) {
  final text = tester.widget<RichText>(
    find.descendant(of: find.byIcon(icon), matching: find.byType(RichText)),
  );
  final style = text.text.style!;
  return (color: style.color!, size: style.fontSize!);
}

const _passed = Icon(PhosphorIconsRegular.bell, semanticLabel: 'Bell');

void main() {
  testWidgets('draws the passed glyph color and shadows, else its own', (
    tester,
  ) async {
    Icon glyph() =>
        tester.widget<Icon>(find.byIcon(PhosphorIconsFill.checkFat));

    await tester.pumpWidget(themedHost(const StateIcon()));
    expect(glyph().color, fakeTheme.color.icon.defaults.primaryInverse);
    expect(glyph().shadows, isNull);

    const color = Color(0xFF123456);
    const shadows = [Shadow(blurRadius: 2)];
    await tester.pumpWidget(
      themedHost(const StateIcon(glyphColor: color, glyphShadows: shadows)),
    );
    expect(glyph().color, color);
    expect(glyph().shadows, shadows);
  });

  for (final MapEntry(key: name, value: build) in _sections.entries) {
    group(name, () {
      for (final kind in StratumStateKind.values) {
        testWidgets('shows the mark and colors of each state kind: '
            '${kind.name}', (tester) async {
          await tester.pumpWidget(themedHost(build(kind: kind)));

          final look = _look(kind);
          final colors = _squareColors(tester);
          expect(colors.fill, isSameColorAs(look.fill));
          expect(colors.ring, isSameColorAs(look.ring));
          final glyph = look.glyph;
          if (glyph == null) {
            expect(_logo, findsOneWidget);
          } else {
            expect(_glyphOf(glyph), findsOneWidget);
            expect(
              tester.widget<Icon>(_glyphOf(glyph)).color,
              isSameColorAs(look.glyphColor),
            );
            expect(_logo, findsNothing);
          }
        });
      }

      for (final kind in StratumStateKind.values) {
        testWidgets('draws the ring as an 8 px outside stroke around an '
            'inner corner of 16: ${kind.name}', (tester) async {
          await tester.pumpWidget(themedHost(build(kind: kind)));

          final boxes = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: _stateIcon,
                  matching: find.byType(DecoratedBox),
                ),
              )
              .toList();
          final foreground = boxes.firstWhere(
            (box) => box.position == DecorationPosition.foreground,
          );
          final decoration = foreground.decoration as BoxDecoration;
          final border = decoration.border! as Border;
          for (final side in [
            border.top,
            border.right,
            border.bottom,
            border.left,
          ]) {
            expect(side.width, 8);
            expect(side.strokeAlign, BorderSide.strokeAlignOutside);
            expect(side.color, isSameColorAs(_look(kind).ring));
          }
          expect(decoration.borderRadius, BorderRadius.circular(16));
          for (final box in boxes.where(
            (box) => box.position == DecorationPosition.background,
          )) {
            final shadows = switch (box.decoration) {
              final BoxDecoration d => d.boxShadow,
              _ => null,
            };
            expect(shadows ?? const [], isEmpty);
          }
          expect(tester.getSize(_stateIcon), const Size(40, 40));
        });
      }

      testWidgets('draws a custom ring color at alpha 0.2 as an outside '
          'stroke', (tester) async {
        const custom = Color(0xFF123456);
        await tester.pumpWidget(themedHost(build(color: custom)));

        final foreground = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: _stateIcon,
                matching: find.byType(DecoratedBox),
              ),
            )
            .firstWhere((box) => box.position == DecorationPosition.foreground);
        final border =
            (foreground.decoration as BoxDecoration).border! as Border;
        expect(border.top.color, isSameColorAs(custom.withValues(alpha: 0.2)));
        expect(border.top.strokeAlign, BorderSide.strokeAlignOutside);
      });

      testWidgets("shows the theme's logo for the brand kind, and a passed "
          'mark wins', (tester) async {
        const brand = StratumStateKind.brand;
        await tester.pumpWidget(themedHost(build(kind: brand)));
        expect(_logo, findsOneWidget);

        await tester.pumpWidget(
          themedHost(build(kind: brand), theme: _themeWithLogo),
        );
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(
          find.descendant(
            of: _stateIcon,
            matching: find.byType(StratumThemeAssetView),
          ),
          findsOneWidget,
        );

        await tester.pumpWidget(
          themedHost(
            build(kind: brand, brandMark: _brandMark),
            theme: _themeWithLogo,
          ),
        );
        expect(find.byKey(const ValueKey('brand-mark')), findsOneWidget);
        expect(find.byType(StratumThemeAssetView), findsNothing);
        expect(_logo, findsNothing);
      });

      testWidgets('draws the placeholder brand mark in the full brand color', (
        tester,
      ) async {
        final pixels = await pixelsOnPage(
          tester,
          themedHost(build(kind: StratumStateKind.brand)),
        );

        final square = fakeTheme.color.background.defaults.surface;
        expect(
          pixels.strongestIn(tester.getRect(_logo), backdrop: square),
          isPaintedAs(fakeTheme.color.icon.color.brand, backdrop: square),
        );
      });

      testWidgets('draws the placeholder brand mark in the inverse icon color '
          'under a custom color', (tester) async {
        const custom = Color(0xFF123456);
        final pixels = await pixelsOnPage(
          tester,
          themedHost(build(kind: StratumStateKind.brand, color: custom)),
        );

        expect(
          pixels.strongestIn(tester.getRect(_logo), backdrop: custom),
          isPaintedAs(
            fakeTheme.color.icon.defaults.primaryInverse,
            backdrop: custom,
          ),
        );
      });

      testWidgets("keeps a passed brand mark and the theme's logo in their "
          'own colors', (tester) async {
        const brand = StratumStateKind.brand;
        await tester.pumpWidget(
          themedHost(build(kind: brand), theme: _themeWithLogo),
        );
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byType(SvgPicture),
            matching: find.byType(ColorFiltered),
          ),
          findsNothing,
        );

        await tester.pumpWidget(
          themedHost(
            build(kind: brand, brandMark: _brandMark),
            theme: _themeWithLogo,
          ),
        );
        expect(find.byKey(const ValueKey('brand-mark')), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byKey(const ValueKey('brand-mark')),
            matching: find.byType(ColorFiltered),
          ),
          findsNothing,
        );
      });

      for (final kind in [
        StratumStateKind.negative,
        StratumStateKind.search,
        StratumStateKind.brand,
      ]) {
        testWidgets("a custom color wins over the kind's colors and keeps "
            'its mark: ${kind.name}', (tester) async {
          const custom = Color(0xFF123456);
          await tester.pumpWidget(themedHost(build(kind: kind, color: custom)));

          final colors = _squareColors(tester);
          expect(colors.fill, isSameColorAs(custom));
          expect(colors.ring, isSameColorAs(custom.withValues(alpha: 0.2)));
          final glyph = _look(kind).glyph;
          if (glyph == null) {
            expect(_logo, findsOneWidget);
          } else {
            expect(_glyphOf(glyph), findsOneWidget);
            expect(
              tester.widget<Icon>(_glyphOf(glyph)).color,
              isSameColorAs(fakeTheme.color.icon.defaults.primaryInverse),
            );
          }
        });
      }

      group('actions', () {
        for (final accent in _Accent.values) {
          for (final size in _steps) {
            testWidgets('shows the three buttons in their drawn looks: '
                '${accent.name} ${size.name}', (tester) async {
              await tester.pumpWidget(
                themedHost(
                  build(accent: accent, size: size, actions: _buttons()),
                ),
              );

              final looks = _looks(accent);
              for (final (label, style) in [
                (_retry, looks.primary),
                (_dismiss, looks.secondary),
                (_back, looks.tertiary),
              ]) {
                final button = tester.widget<StratumButton>(_button(label));
                expect(button.style, style, reason: label);
                expect(button.size, size, reason: label);
              }
            });
          }
        }

        for (final (name, actions, labels) in [
          ('primary', _buttons(secondary: false, tertiary: false), [_retry]),
          ('secondary', _buttons(primary: false, tertiary: false), [_dismiss]),
          ('tertiary', _buttons(primary: false, secondary: false), [_back]),
          ('primary and tertiary', _buttons(secondary: false), [_retry, _back]),
        ]) {
          testWidgets('shows only the buttons that are passed: $name', (
            tester,
          ) async {
            await tester.pumpWidget(themedHost(build(actions: actions)));

            expect(find.byType(StratumButton), findsNWidgets(labels.length));
            for (final label in labels) {
              expect(_button(label), findsOneWidget);
            }
          });
        }

        testWidgets('themeMode: draws the buttons in the look of the '
            "widget's own mode", (tester) async {
          final actions = _buttons(primary: false, tertiary: false);
          Future<Color> labelColor({
            required ThemeMode appMode,
            ThemeMode? widgetMode,
          }) async {
            await tester.pumpWidget(
              defaultSetHost(
                build(
                  accent: _Accent.medium,
                  actions: actions,
                  themeMode: widgetMode,
                ),
                themeMode: appMode,
              ),
            );
            await tester.pumpAndSettle();
            return textStyleOf(tester, _dismiss).color!;
          }

          final light = await labelColor(appMode: ThemeMode.light);
          final widgetDark = await labelColor(
            appMode: ThemeMode.light,
            widgetMode: ThemeMode.dark,
          );
          final appDark = await labelColor(appMode: ThemeMode.dark);

          expect(widgetDark, isNot(isSameColorAs(light)));
          expect(widgetDark, isSameColorAs(appDark));
        });

        testWidgets('shows no action row without actions', (tester) async {
          for (final actions in [null, const StratumStateActions.buttons()]) {
            await tester.pumpWidget(themedHost(build(actions: actions)));

            expect(_actionRow, findsNothing);
            expect(find.byType(StratumButton), findsNothing);
            expect(
              tester.getRect(_section(name)).bottom,
              tester.getRect(find.text(_description)).bottom,
            );
          }
        });

        for (final accent in _Accent.values) {
          for (final size in _steps) {
            testWidgets('with one action, the row sits below the text by the '
                'content gap: ${accent.name} ${size.name}', (tester) async {
              await tester.pumpWidget(
                themedHost(
                  build(
                    accent: accent,
                    size: size,
                    actions: _buttons(secondary: false, tertiary: false),
                  ),
                ),
              );

              expect(
                tester.getRect(_actionRow).top -
                    tester.getRect(find.text(_description)).bottom,
                _contentGap(accent, size),
              );
            });
          }
        }

        testWidgets("shows the Developer's widget in place of the buttons", (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(
              build(
                actions: const StratumStateActions.slot(
                  SizedBox(key: ValueKey('slot'), height: 20),
                ),
              ),
            ),
          );

          expect(find.byKey(const ValueKey('slot')), findsOneWidget);
          expect(find.byType(StratumButton), findsNothing);
        });

        group('positions', () {
          testWidgets('puts the row in the text column: beside the icon, or '
              'below it when centered', (tester) async {
            final actions = _buttons();
            await tester.pumpWidget(themedHost(build(actions: actions)));
            expect(
              tester.getRect(_actionRow).left,
              greaterThanOrEqualTo(tester.getRect(_stateIcon).right),
            );

            await tester.pumpWidget(
              themedHost(build(actions: actions, center: true)),
            );
            expect(
              tester.getRect(_actionRow).top,
              greaterThanOrEqualTo(tester.getRect(_stateIcon).bottom),
            );
            expect(
              tester.getRect(_actionRow).width,
              tester.getRect(_section(name)).width,
            );
          });

          testWidgets('centers the section when no center value is set', (
            tester,
          ) async {
            await tester.pumpWidget(
              themedHost(_withoutCenter[name]!(_buttons())),
            );

            expect(
              tester.getRect(_actionRow).top,
              greaterThanOrEqualTo(tester.getRect(_stateIcon).bottom),
            );
            expect(
              tester.getRect(find.text(_title)).center.dx,
              tester.getRect(_section(name)).center.dx,
            );
          });

          for (final (size, between, rowSpace) in [
            (WidgetSize.large, 16.0, 12.0),
            (WidgetSize.medium, 12.0, 8.0),
            (WidgetSize.small, 12.0, 8.0),
          ]) {
            for (final position in [
              StratumBottomActionsPosition.start,
              StratumBottomActionsPosition.horizontal,
            ]) {
              testWidgets('sits the buttons $between apart at the '
                  '${size.name} step: ${position.name}', (tester) async {
                await tester.pumpWidget(
                  themedHost(
                    build(
                      size: size,
                      actions: _buttons(position: position, secondary: false),
                    ),
                  ),
                );

                final rects = [
                  tester.getRect(_button(_retry)),
                  tester.getRect(_button(_back)),
                ]..sort((a, b) => a.left.compareTo(b.left));
                expect(rects.first.top, rects.last.top);
                expect(rects.last.left - rects.first.right, between);
              });
            }

            testWidgets('sits wrapped button rows $rowSpace apart at the '
                '${size.name} step', (tester) async {
              await tester.pumpWidget(
                themedHost(
                  Center(
                    child: SizedBox(
                      width: 280,
                      child: build(size: size, actions: _buttons()),
                    ),
                  ),
                ),
              );

              final rects = [
                for (final label in [_retry, _dismiss, _back])
                  tester.getRect(_button(label)),
              ];
              final tops = {for (final rect in rects) rect.top}.toList()
                ..sort();
              expect(tops.length, greaterThan(1));
              final firstRowBottom = rects
                  .firstWhere((rect) => rect.top == tops.first)
                  .bottom;
              expect(tops[1] - firstRowBottom, rowSpace);
            });
          }

          testWidgets('places the buttons at the start with no position when '
              'center is false', (tester) async {
            await tester.pumpWidget(
              themedHost(build(actions: _buttons(), center: false)),
            );

            final row = tester.getRect(_actionRow);
            expect(tester.getRect(_button(_retry)).left, row.left);
            expect(tester.getRect(_button(_back)).right, lessThan(row.right));
          });

          testWidgets('places the buttons at the center with no position in a '
              'centered section', (tester) async {
            await tester.pumpWidget(
              themedHost(build(actions: _buttons(), center: true)),
            );

            final row = tester.getRect(_actionRow);
            final first = tester.getRect(_button(_back));
            final last = tester.getRect(_button(_retry));
            expect(first.left, greaterThan(row.left));
            expect((first.left + last.right) / 2, closeTo(row.center.dx, 0.5));
          });

          testWidgets('keeps a passed position in a centered section', (
            tester,
          ) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumBottomActionsPosition.start,
                  ),
                  center: true,
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            expect(tester.getRect(_button(_retry)).left, row.left);
            expect(tester.getRect(_button(_back)).right, lessThan(row.right));
          });

          testWidgets('places the buttons at the end', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(position: StratumBottomActionsPosition.end),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            expect(tester.getRect(_button(_retry)).right, row.right);
            expect(tester.getRect(_button(_back)).left, greaterThan(row.left));
          });

          testWidgets('places the buttons at the center', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumBottomActionsPosition.center,
                  ),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            final first = tester.getRect(_button(_back));
            final last = tester.getRect(_button(_retry));
            expect((first.left + last.right) / 2, closeTo(row.center.dx, 0.5));
          });

          testWidgets('places the buttons across the full width, sharing it', (
            tester,
          ) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumBottomActionsPosition.horizontal,
                    tertiary: false,
                  ),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            final first = tester.getRect(_button(_dismiss));
            final second = tester.getRect(_button(_retry));
            expect(first.left, row.left);
            expect(second.right, row.right);
            expect(first.width, second.width);

            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumBottomActionsPosition.horizontal,
                    secondary: false,
                    tertiary: false,
                  ),
                ),
              ),
            );
            expect(tester.getRect(_button(_retry)).width, row.width);
          });

          for (final (position, drawnReversed) in _positionOrders) {
            final order = drawnReversed
                ? 'tertiary, secondary, then primary'
                : 'primary, secondary, then tertiary';
            testWidgets('draws $order at ${position.name}', (tester) async {
              await tester.pumpWidget(
                themedHost(build(actions: _buttons(position: position))),
              );

              final retry = tester.getRect(_button(_retry));
              final dismiss = tester.getRect(_button(_dismiss));
              final back = tester.getRect(_button(_back));
              if (position == StratumBottomActionsPosition.vertical) {
                expect(retry.top, lessThan(dismiss.top));
                expect(dismiss.top, lessThan(back.top));
              } else if (drawnReversed) {
                expect(back.left, lessThan(dismiss.left));
                expect(dismiss.left, lessThan(retry.left));
              } else {
                expect(retry.left, lessThan(dismiss.left));
                expect(dismiss.left, lessThan(back.left));
              }
            });
          }

          testWidgets('stacks the buttons in a centred column of at most 400, '
              'primary on top', (tester) async {
            tester.view.physicalSize = const Size(1200, 1200);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              themedHost(
                SizedBox(
                  width: 1000,
                  child: build(
                    actions: _buttons(
                      position: StratumBottomActionsPosition.vertical,
                    ),
                  ),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            expect(row.width, greaterThan(400));
            final rects = [
              for (final label in [_retry, _dismiss, _back])
                tester.getRect(_button(label)),
            ];
            for (final rect in rects) {
              expect(rect.width, 400);
              expect(rect.center.dx, row.center.dx);
            }
            expect(rects[1].top - rects[0].bottom, 12);
            expect(rects[2].top - rects[1].bottom, 12);
          });

          testWidgets('stacks a horizontal row, primary on top, once one label '
              'is wider than its part', (tester) async {
            Widget host(double width) => themedHost(
              Center(
                child: SizedBox(
                  width: width,
                  child: build(
                    actions: _buttons(
                      position: StratumBottomActionsPosition.horizontal,
                      tertiary: false,
                    ),
                  ),
                ),
              ),
            );

            await tester.pumpWidget(host(600));
            expect(
              tester.getRect(_button(_retry)).top,
              tester.getRect(_button(_dismiss)).top,
            );

            await tester.pumpWidget(host(200));
            final row = tester.getRect(_actionRow);
            final primary = tester.getRect(_button(_retry));
            final second = tester.getRect(_button(_dismiss));
            expect(second.top, greaterThan(primary.bottom));
            expect(primary.width, row.width);
            expect(second.width, row.width);
          });

          testWidgets('shares the width the tertiary button leaves in the '
              'horizontal responsive position', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumBottomActionsPosition.horizontalResponsive,
                  ),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            final first = tester.getRect(_button(_back));
            final primary = tester.getRect(_button(_retry));
            final second = tester.getRect(_button(_dismiss));
            expect(first.left, row.left);
            expect(primary.right, row.right);
            expect(primary.width, second.width);
            expect(primary.width, greaterThan(first.width));
          });

          for (final position in StratumBottomActionsPosition.values) {
            testWidgets('text scale: a ${position.name} state row at twice the '
                'text size cuts off no label', (tester) async {
              await tester.pumpWidget(
                MediaQuery(
                  data: const MediaQueryData(textScaler: TextScaler.linear(2)),
                  child: themedHost(
                    Center(
                      child: SizedBox(
                        width: 320,
                        child: SingleChildScrollView(
                          child: build(actions: _buttons(position: position)),
                        ),
                      ),
                    ),
                  ),
                ),
              );

              expect(tester.takeException(), isNull);
              for (final label in [_retry, _dismiss, _back]) {
                final paragraph = tester.renderObject<RenderParagraph>(
                  find.text(label),
                );
                expect(paragraph.didExceedMaxLines, isFalse, reason: label);
                expect(
                  paragraph.size.width,
                  greaterThanOrEqualTo(
                    paragraph.getMinIntrinsicWidth(double.infinity),
                  ),
                  reason: label,
                );
              }
            });
          }

          testWidgets('keyboard and focus: a state row that stacks keeps the '
              'focus', (tester) async {
            Widget host(double width) => keyboardHost(
              SizedBox(
                width: width,
                child: build(
                  actions: _buttons(
                    position: StratumBottomActionsPosition.horizontal,
                  ),
                ),
              ),
            );
            await tester.pumpWidget(host(600));
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            final focused = FocusManager.instance.primaryFocus;
            expect(focused?.context, isNotNull);

            await tester.pumpWidget(host(260));

            expect(
              tester.getRect(_button(_dismiss)).top,
              greaterThan(tester.getRect(_button(_retry)).top),
            );
            expect(FocusManager.instance.primaryFocus, same(focused));
          });

          testWidgets('keyboard and focus: focus stays on the same action when '
              'the position or a neighbor changes', (tester) async {
            Widget host(
              StratumBottomActionsPosition position, {
              bool tertiary = false,
            }) => keyboardHost(
              build(
                actions: _buttons(position: position, tertiary: tertiary),
              ),
            );
            await tester.pumpWidget(host(StratumBottomActionsPosition.start));
            expect(await tabStops(tester, 2), [_retry, _dismiss]);
            final focused = FocusManager.instance.primaryFocus;
            bool isOnDismiss() =>
                FocusManager.instance.primaryFocus?.context
                    ?.findAncestorWidgetOfExactType<StratumButton>()
                    ?.label ==
                _dismiss;
            expect(isOnDismiss(), isTrue);

            for (final (position, tertiary) in [
              (StratumBottomActionsPosition.end, false),
              (StratumBottomActionsPosition.vertical, false),
              (StratumBottomActionsPosition.vertical, true),
              (StratumBottomActionsPosition.start, false),
            ]) {
              await tester.pumpWidget(host(position, tertiary: tertiary));
              await tester.pump();
              final reason = '${position.name} tertiary: $tertiary';
              expect(
                FocusManager.instance.primaryFocus,
                same(focused),
                reason: reason,
              );
              expect(isOnDismiss(), isTrue, reason: reason);
            }
          });

          testWidgets('keyboard and focus: Tab follows the screen down a '
              'stacked row', (tester) async {
            await tester.pumpWidget(
              keyboardHost(
                SizedBox(
                  width: 260,
                  child: build(
                    actions: _buttons(
                      position: StratumBottomActionsPosition.horizontal,
                    ),
                  ),
                ),
              ),
            );
            final tops = [
              for (final label in [_retry, _dismiss, _back])
                tester.getRect(_button(label)).top,
            ];
            expect(tops[1], greaterThan(tops[0]));
            expect(tops[2], greaterThan(tops[1]));

            expect(await tabStops(tester, 3), [_retry, _dismiss, _back]);
          });

          testWidgets('mirrors under right-to-left text: the start sits at the '
              'right edge', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(actions: _buttons()),
                textDirection: TextDirection.rtl,
              ),
            );

            final row = tester.getRect(_actionRow);
            expect(tester.getRect(_button(_retry)).right, row.right);
            expect(
              tester.getRect(_button(_dismiss)).right,
              lessThan(tester.getRect(_button(_retry)).left),
            );
          });
        });

        group('accessibility gate', () {
          for (final kind in StratumStateKind.values) {
            testWidgets('color-only meaning: ${kind.name} shows its own shape '
                'under high contrast', (tester) async {
              await tester.pumpWidget(highContrastHost(build(kind: kind)));

              final glyph = _look(kind).glyph;
              if (glyph == null) {
                expect(_logo, findsOneWidget);
              } else {
                expect(_glyphOf(glyph), findsOneWidget);
              }
              for (final other in StratumStateKind.values) {
                final shape = _look(other).glyph;
                if (other != kind && shape != null) {
                  expect(_glyphOf(shape), findsNothing, reason: other.name);
                }
              }
            });
          }

          for (final size in _steps) {
            testWidgets('target size: every button meets the platform minimum: '
                '${size.name}', (tester) async {
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                themedHost(build(size: size, actions: _buttons())),
              );

              await expectLater(
                tester,
                meetsGuideline(androidTapTargetGuideline),
              );
              await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
              await expectLater(
                tester,
                meetsGuideline(
                  const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
                ),
              );
              handle.dispose();
            });
          }

          testWidgets(
            'keyboard and focus: Tab reaches primary, secondary, then '
            'tertiary, the section itself taking no stop',
            (tester) async {
              await tester.pumpWidget(keyboardHost(build(actions: _buttons())));

              expect(await tabStops(tester, 3), [_retry, _dismiss, _back]);
            },
          );

          for (final (position, drawnReversed) in _positionOrders) {
            testWidgets(
              'keyboard and focus: Tab reaches the actions in drawn order at '
              '${position.name}',
              (tester) async {
                await tester.pumpWidget(
                  keyboardHost(build(actions: _buttons(position: position))),
                );

                expect(
                  await tabStops(tester, 3),
                  drawnReversed
                      ? [_back, _dismiss, _retry]
                      : [_retry, _dismiss, _back],
                );
              },
            );
          }

          for (final (name, key) in [
            ('Enter', LogicalKeyboardKey.enter),
            ('Space', LogicalKeyboardKey.space),
          ]) {
            testWidgets('keyboard and focus: $name runs the focused action', (
              tester,
            ) async {
              final taps = <String>[];
              await tester.pumpWidget(
                keyboardHost(
                  build(
                    actions: StratumStateActions.buttons(
                      primary: _action(_retry, () => taps.add(_retry)),
                      secondary: _action(_dismiss, () => taps.add(_dismiss)),
                    ),
                  ),
                ),
              );

              await tabUntil(tester, _dismiss);
              await tester.sendKeyEvent(key);
              await tester.pump();

              expect(taps, [_dismiss]);
            });
          }

          testWidgets(
            'mouse cursor: a mouse on a button shows the enabled tap cursor',
            (tester) async {
              debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
              try {
                await tester.pumpWidget(
                  themedHost(withCursorSentinel(build(actions: _buttons()))),
                );

                for (final label in [_retry, _dismiss, _back]) {
                  expect(
                    await cursorAt(tester, tester.getCenter(_button(label))),
                    enabledTapCursor,
                    reason: label,
                  );
                }
              } finally {
                debugDefaultTargetPlatformOverride = null;
              }
            },
          );

          testWidgets(
            'pointer and drag: a tap runs the handler of the button that is '
            'pressed, with no drag',
            (tester) async {
              final taps = <String>[];
              await tester.pumpWidget(
                themedHost(
                  build(
                    actions: StratumStateActions.buttons(
                      primary: _action(_retry, () => taps.add(_retry)),
                      secondary: _action(_dismiss, () => taps.add(_dismiss)),
                      tertiary: _action(_back, () => taps.add(_back)),
                    ),
                  ),
                ),
              );

              for (final label in [_dismiss, _back, _retry]) {
                await tester.tap(_button(label));
                await tester.pump();
              }

              expect(taps, [_dismiss, _back, _retry]);
            },
          );
        });
      });
    });
  }
  group('StateWrap', () {
    testWidgets('StateWrap stacks the content under the graphic below the '
        'least width', (tester) async {
      await tester.pumpWidget(_wrap(width: 280));

      final content = _rectOf(tester, _contentKey);
      expect(_rectOf(tester, _graphicKey).topLeft, Offset.zero);
      expect(content.top, _graphicSide + 24);
      expect(content.left, 0);
      expect(content.width, 280);
    });

    testWidgets('StateWrap sets the content beside the graphic once it fits', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(width: 400));

      final graphic = _rectOf(tester, _graphicKey);
      final content = _rectOf(tester, _contentKey);
      expect(content.left, 64);
      expect(content.width, 336);
      expect(content.top, graphic.top);
    });

    testWidgets('StateWrap stacks the content when beside the graphic it '
        'would stand taller than stacked', (tester) async {
      // 24 chips of 60 x 20: four to a row in the 292 px beside the graphic
      // (6 rows, 120 px), six to a row stacked (4 rows, 20 + 8 + 80 px).
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 400,
              child: StateWrap(
                key: _wrapKey,
                gap: 8,
                contentMinWidth: 216,
                graphic: const SizedBox(
                  key: _graphicKey,
                  width: 100,
                  height: 20,
                ),
                content: Wrap(
                  key: _contentKey,
                  children: [
                    for (var chip = 0; chip < 24; chip++)
                      const SizedBox(width: 60, height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final content = _rectOf(tester, _contentKey);
      expect(content.top, 28);
      expect(content.left, 0);
      expect(content.width, 400);
      expect(tester.getSize(find.byKey(_wrapKey)).height, 108);
    });

    testWidgets('StateWrap lays the content out once per arrangement it '
        'weighs, keeping the row it measured last', (tester) async {
      var layouts = 0;
      await tester.pumpWidget(
        _wrapAround(
          width: 400,
          content: _CountingLayout(
            onLayout: () => layouts++,
            child: const SizedBox(key: _contentKey, height: _contentHeight),
          ),
        ),
      );

      expect(_rectOf(tester, _contentKey).left, 64);
      expect(layouts, 2);
    });

    testWidgets('StateWrap lays the content out twice on a relayout that '
        'keeps the stacked column', (tester) async {
      var layouts = 0;
      // 120 chips of 60 x 20: five to a row beside the graphic (480 px),
      // six to a row stacked (40 + 24 + 400 px).
      await tester.pumpWidget(
        _wrapAround(
          width: 400,
          content: _CountingLayout(
            onLayout: () => layouts++,
            child: Wrap(
              key: _contentKey,
              children: [
                for (var chip = 0; chip < 120; chip++)
                  const SizedBox(width: 60, height: 20),
              ],
            ),
          ),
        ),
      );
      expect(_rectOf(tester, _contentKey).left, 0);

      layouts = 0;
      // The content itself changes, so no layout of it is a cached no-op.
      tester.renderObject(find.byType(_CountingLayout)).markNeedsLayout();
      await tester.pump();

      expect(_rectOf(tester, _contentKey).left, 0);
      expect(layouts, 2);
    });

    testWidgets('StateWrap raises the graphic to its least width', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(width: 403, graphicMinWidth: 100));
      expect(_rectOf(tester, _contentKey).top, greaterThan(0));

      await tester.pumpWidget(_wrap(width: 404, graphicMinWidth: 100));
      final content = _rectOf(tester, _contentKey);
      expect(_rectOf(tester, _graphicKey).width, 100);
      expect(content.top, 0);
      expect(content.left, 124);
    });

    testWidgets('StateWrap shares a centered row between both slots', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(width: 600, center: true, graphicMinWidth: 256, gap: 20),
      );

      final graphic = _rectOf(tester, _graphicKey);
      final content = _rectOf(tester, _contentKey);
      expect(graphic.center.dx, 290 / 2);
      expect(content.left, 310);
      expect(content.width, 290);
      expect(graphic.center.dy, content.center.dy);
    });

    testWidgets('StateWrap answers intrinsic height inside IntrinsicHeight', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 280,
              child: IntrinsicHeight(child: _wrap(width: 280)),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(_wrapKey)).height,
        _graphicSide + 24 + _contentHeight,
      );
    });

    testWidgets('StateWrap answers a finite intrinsic height at infinite width '
        'on the centered path', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 600,
              child: StateWrap(
                key: _wrapKey,
                gap: 24,
                contentMinWidth: 280,
                graphicMinWidth: 256,
                center: true,
                graphic: const SizedBox.square(dimension: _graphicSide),
                content: const Text('Nothing here, try again.'),
              ),
            ),
          ),
        ),
      );

      final height = tester
          .renderObject<RenderBox>(find.byKey(_wrapKey))
          .getMaxIntrinsicHeight(double.infinity);

      expect(tester.takeException(), isNull);
      expect(height.isFinite, isTrue);
    });

    testWidgets('StateWrap mirrors under right-to-left text', (tester) async {
      await tester.pumpWidget(
        _wrap(width: 400, textDirection: TextDirection.rtl),
      );

      expect(_rectOf(tester, _graphicKey).right, 400);
      expect(_rectOf(tester, _contentKey).right, 400 - 64);
    });
  });

  group('a section given dark in a light app', () {
    testWidgets('contrast: a brand state section given dark in a light app '
        "shows the logo slot's dark file", (tester) async {
      await tester.pumpWidget(
        _lightAppHost(
          _state(kind: StratumStateKind.brand, themeMode: ThemeMode.dark),
          light: _lightLogoPath,
          dark: _darkLogoPath,
        ),
      );

      expect(_svgAt(_darkLogoPath), findsOneWidget);
      expect(_svgAt(_lightLogoPath), findsNothing);
    });

    testWidgets("contrast: an empty state section's standalone logo given "
        "dark in a light app shows the logo slot's dark file", (tester) async {
      await tester.pumpWidget(
        _lightAppHost(
          _empty(accent: _Accent.medium, themeMode: ThemeMode.dark),
          light: _lightLogoPath,
          dark: _darkLogoPath,
        ),
      );

      expect(_svgAt(_darkLogoPath), findsOneWidget);
      expect(_svgAt(_lightLogoPath), findsNothing);
    });

    testWidgets('a section given no mode in the same app shows the logo '
        "slot's light file", (tester) async {
      await tester.pumpWidget(
        _lightAppHost(
          _state(kind: StratumStateKind.brand),
          light: _lightLogoPath,
          dark: _darkLogoPath,
        ),
      );

      expect(_svgAt(_lightLogoPath), findsOneWidget);
      expect(_svgAt(_darkLogoPath), findsNothing);
    });

    testWidgets('a passed brand mark still wins in a section given dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        _lightAppHost(
          _state(
            kind: StratumStateKind.brand,
            brandMark: _brandMark,
            themeMode: ThemeMode.dark,
          ),
          light: _lightLogoPath,
          dark: _darkLogoPath,
        ),
      );

      expect(find.byKey(const ValueKey('brand-mark')), findsOneWidget);
      expect(find.byType(SvgPicture), findsNothing);
      expect(find.byType(StratumThemeAssetView), findsNothing);
    });

    testWidgets('a dark data with an empty logo slot still shows the built-in '
        'mark in a section given dark', (tester) async {
      await tester.pumpWidget(
        _lightAppHost(
          _state(kind: StratumStateKind.brand, themeMode: ThemeMode.dark),
          light: _lightLogoPath,
        ),
      );

      expect(_logo, findsOneWidget);
      expect(find.byType(SvgPicture), findsNothing);
    });

    testWidgets('contrast: a theme parsed from yaml with a light and dark logo '
        'pair shows the dark file in a section given dark and the light file '
        'in one given no mode', (tester) async {
      final themes = _logoPairSet();
      const brand = StratumStateKind.brand;

      await tester.pumpWidget(
        _lightAppHostOf(_state(kind: brand, themeMode: ThemeMode.dark), themes),
      );
      expect(_svgAt('themes/brand/logo-dark.svg'), findsOneWidget);
      expect(_svgAt('themes/brand/logo-light.svg'), findsNothing);

      await tester.pumpWidget(_lightAppHostOf(_state(kind: brand), themes));
      expect(_svgAt('themes/brand/logo-light.svg'), findsOneWidget);
      expect(_svgAt('themes/brand/logo-dark.svg'), findsNothing);
    });

    for (final (mode, shown, hidden) in [
      (ThemeMode.dark, 'logo-dark.svg', 'logo-light.svg'),
      (ThemeMode.light, 'logo-light.svg', 'logo-dark.svg'),
    ]) {
      testWidgets('contrast: with high contrast on, a section given '
          '${mode.name} shows the ${mode.name} file of a yaml logo pair', (
        tester,
      ) async {
        final themes = _logoPairSet();

        await tester.pumpWidget(
          _lightAppHostOf(
            _state(kind: StratumStateKind.brand, themeMode: mode),
            themes,
            highContrast: StratumHighContrastMode.on,
          ),
        );

        final view = tester.element(find.byType(StratumThemeAssetView));
        expect(
          StratumThemeApplication.maybeOf(view),
          same(
            mode == ThemeMode.dark
                ? themes.highContrastDark
                : themes.highContrastLight,
          ),
        );
        expect(_svgAt('themes/brand/$shown'), findsOneWidget);
        expect(_svgAt('themes/brand/$hidden'), findsNothing);
      });
    }
  });

  for (final MapEntry(key: name, value: build) in _sections.entries) {
    group('$name with a passed icon', () {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        final c = mode == ThemeMode.light
            ? defaultThemeSet.light.color
            : darkTheme.color;

        testWidgets('draws it at 32 px on the neutral square, in the primary '
            'icon color: ${mode.name}', (tester) async {
          await tester.pumpWidget(
            defaultSetHost(build(icon: _passed), themeMode: mode),
          );

          final colors = _squareColors(tester);
          expect(colors.fill, isSameColorAs(c.transparent.p4Inverse));
          expect(colors.ring, isSameColorAs(c.transparent.p4Inverse));
          final glyph = _paintedGlyph(tester, PhosphorIconsRegular.bell);
          expect(glyph.color, isSameColorAs(c.icon.defaults.primary));
          expect(glyph.size, 32);
        });

        testWidgets('draws it in the inverse icon color on a custom state '
            'icon color: ${mode.name}', (tester) async {
          const fill = Color(0xFFE91E63);
          await tester.pumpWidget(
            defaultSetHost(
              build(icon: _passed, color: fill),
              themeMode: mode,
            ),
          );

          expect(_squareColors(tester).fill, isSameColorAs(fill));
          expect(
            _paintedGlyph(tester, PhosphorIconsRegular.bell).color,
            isSameColorAs(c.icon.defaults.primaryInverse),
          );
        });

        testWidgets('draws the search square in the neutral fill and ring '
            'without one: ${mode.name}', (tester) async {
          await tester.pumpWidget(
            defaultSetHost(
              build(kind: StratumStateKind.search),
              themeMode: mode,
            ),
          );

          final colors = _squareColors(tester);
          expect(colors.fill, isSameColorAs(c.transparent.p4Inverse));
          expect(colors.ring, isSameColorAs(c.transparent.p4Inverse));
        });
      }

      for (final kind in StratumStateKind.values) {
        testWidgets('wins over the mark of the ${kind.name} kind and the '
            'brand mark', (tester) async {
          await tester.pumpWidget(
            themedHost(build(icon: _passed, kind: kind, brandMark: _brandMark)),
          );

          expect(
            find.descendant(of: _stateIcon, matching: find.byType(Icon)),
            findsOneWidget,
          );
          expect(_glyphOf(PhosphorIconsRegular.bell), findsOneWidget);
          expect(find.byKey(const ValueKey('brand-mark')), findsNothing);
          expect(_logo, findsNothing);
        });
      }

      testWidgets('keeps the color and size an icon sets itself', (
        tester,
      ) async {
        const own = Color(0xFF00695C);
        await tester.pumpWidget(
          themedHost(
            build(
              icon: const Icon(PhosphorIconsRegular.bell, color: own, size: 20),
            ),
          ),
        );

        final glyph = _paintedGlyph(tester, PhosphorIconsRegular.bell);
        expect(glyph.color, isSameColorAs(own));
        expect(glyph.size, 20);
      });

      testWidgets('lays any other widget out in the 32 px glyph box', (
        tester,
      ) async {
        const key = ValueKey('picture');
        await tester.pumpWidget(
          themedHost(
            build(icon: const SizedBox.square(key: key, dimension: 48)),
          ),
        );

        expect(tester.getSize(find.byKey(key)), const Size.square(32));
      });

      testWidgets('hides it from a screen reader', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final accent in _Accent.values) {
          await tester.pumpWidget(
            themedHost(build(icon: _passed, accent: accent)),
          );
          expect(find.bySemanticsLabel('Bell'), findsNothing);
        }
        semantics.dispose();
      });

      // Where the section draws no state icon square.
      final alone = [
        (accent: _Accent.light, size: WidgetSize.large),
        (accent: _Accent.medium, size: WidgetSize.large),
        (accent: _Accent.strong, size: WidgetSize.small),
      ];
      for (final (:accent, :size) in alone) {
        testWidgets('draws it alone at the plain icon size and color: '
            '${accent.name} ${size.name}', (tester) async {
          final c = fakeTheme.color.icon.defaults;
          await tester.pumpWidget(
            themedHost(build(icon: _passed, accent: accent, size: size)),
          );

          final side = name == 'StratumStateSection'
              ? StratumStateSectionMetrics.of(
                  size,
                  type: StratumStateSectionType.icon,
                  accent: StratumStateSectionAccent.values.byName(accent.name),
                ).iconSide
              : StratumEmptyStateSectionMetrics.of(
                  size,
                  accent: StratumEmptyStateSectionAccent.values.byName(
                    accent.name,
                  ),
                ).iconSide;
          final glyph = _paintedGlyph(tester, PhosphorIconsRegular.bell);
          expect(_stateIcon, findsNothing);
          expect(_logo, findsNothing);
          expect(glyph.size, side);
          expect(
            glyph.color,
            isSameColorAs(switch (accent) {
              _Accent.light => c.tertiary,
              _Accent.medium => c.secondary,
              _Accent.strong => c.primary,
            }),
          );
        });
      }
    });
  }

  testWidgets('a custom icon color colors a passed icon drawn alone', (
    tester,
  ) async {
    const color = Color(0xFF6A1B9A);
    for (final section in [
      const StratumStateSection(
        title: _title,
        description: _description,
        type: StratumStateSectionType.icon,
        accent: StratumStateSectionAccent.medium,
        icon: _passed,
        customStyle: StratumStateSectionCustomStyle(iconColor: color),
      ),
      const StratumEmptyStateSection(
        title: _title,
        description: _description,
        accent: StratumEmptyStateSectionAccent.medium,
        icon: _passed,
        customStyle: StratumEmptyStateSectionCustomStyle(iconColor: color),
      ),
    ]) {
      await tester.pumpWidget(themedHost(section));

      expect(
        _paintedGlyph(tester, PhosphorIconsRegular.bell).color,
        isSameColorAs(color),
      );
    }
  });
}
