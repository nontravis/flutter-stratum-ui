import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode_painter.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _link = 'https://example.com/tickets/9f8e7d6c5b4a';
const _ean = '5901234123457';
const _shimmerFrame = Duration(milliseconds: 100);

/// Past the end of a crossfade; the loading look never settles, so this
/// stands in for `pumpAndSettle`.
const _crossfadeEnd = Duration(seconds: 1);

void _noop() {}

typedef _Build = Widget Function({
  bool loading,
  bool expired,
  bool unfit,
  bool compact,
  VoidCallback? onRefreshPressed,
});

/// A QR code in the look the flags pick; [compact] sets a box too small for
/// the state content, so the box grows in a state look.
Widget _qr({
  bool loading = false,
  bool expired = false,
  bool unfit = false,
  bool compact = false,
  VoidCallback? onRefreshPressed,
}) => StratumQrCode(
  data: unfit ? null : _link,
  loading: loading,
  expired: expired,
  customSize: compact ? 80 : null,
  onRefreshPressed: onRefreshPressed,
);

/// A barcode in the look the flags pick; [compact] sets bars too short for
/// the state content, so the box grows in a state look.
Widget _barcode({
  bool loading = false,
  bool expired = false,
  bool unfit = false,
  bool compact = false,
  VoidCallback? onRefreshPressed,
}) => StratumBarcode(
  data: unfit ? null : _ean,
  loading: loading,
  expired: expired,
  customHeight: compact ? 40 : null,
  onRefreshPressed: onRefreshPressed,
);

/// A builder of a QR code at [size], in the code or the expired look.
Widget Function({required bool expired}) _customQr(double size) =>
    ({required expired}) => StratumQrCode(
      data: _link,
      expired: expired,
      customSize: size,
      onRefreshPressed: _noop,
    );

/// A builder of a barcode at [width] or [height], in the code or the expired
/// look.
Widget Function({required bool expired}) _customBarcode({
  double? width,
  double? height,
}) =>
    ({required expired}) => StratumBarcode(
      data: _ean,
      expired: expired,
      customWidth: width,
      customHeight: height,
      onRefreshPressed: _noop,
    );

class _Code {
  const new(this.label, this.shownText, this.build);

  /// The built-in label a screen reader reads first.
  final String label;

  /// The text the code shows under its glyph in the code look, or null.
  final String? shownText;

  final _Build build;
}

const _codes = [_Code('QR code', null, _qr), _Code('Barcode', _ean, _barcode)];

Finder get _frame => find.byType(CodeStateFrame);
Finder get _refresh => find.byType(StratumButton);
Finder get _glyph => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      (widget.painter is QrCodePainter || widget.painter is BarcodePainter),
);

/// [child] under the package default theme set in [mode], with the app's
/// [disableAnimations] and [textScale].
Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  bool disableAnimations = false,
  double textScale = 1,
}) => MediaQuery(
  data: MediaQueryData(
    disableAnimations: disableAnimations,
    textScaler: TextScaler.linear(textScale),
  ),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    highContrast: highContrast,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: child),
    ),
  ),
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// The color of the focus ring the Refresh button paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _refresh, matching: find.byType(StratumFocusBorder)),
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

/// The color the nearest styled box behind [text] paints, the card or the
/// state backing the code draws.
Color _backingOf(WidgetTester tester, Finder text) {
  final box = find.ancestor(
    of: text,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is StyleDecoration &&
          (widget.decoration as StyleDecoration).color != null,
    ),
  );
  final decoration = tester.widget<DecoratedBox>(box.first).decoration;
  return (decoration as StyleDecoration).color!;
}

/// The contrast ratio of the color of [text] on the box behind it.
double _cardContrastOf(WidgetTester tester, Finder text) {
  final card = _backingOf(tester, text);
  final ink = Color.alphaBlend(tester.widget<Text>(text).style!.color!, card);
  final inkLight = ink.computeLuminance();
  final cardLight = card.computeLuminance();
  final lighter = inkLight > cardLight ? inkLight : cardLight;
  final darker = inkLight > cardLight ? cardLight : inkLight;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Runs [body] with the default target platform overridden to [platform],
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

/// What a screen reader reads for [code] with [state] after its label and
/// shown text, if any.
String _nameOf(_Code code, {String? state, bool shown = true}) =>
    [code.label, if (shown) ?code.shownText, ?state].join(', ');

void main() {
  group('code accessibility gate', () {
    for (final code in _codes) {
      testWidgets(
        'contrast and labels: the ${code.label} expired look with its Refresh '
        'button passes text contrast and labeled tap targets',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(code.build(expired: true, onRefreshPressed: _noop)),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets(
        'keyboard and focus: Tab reaches the ${code.label} Refresh button and '
        'changes its look',
        (tester) async {
          await tester.pumpWidget(
            _keyboardHost(code.build(expired: true, onRefreshPressed: _noop)),
          );
          final idle = _ringColor(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        },
      );

      for (final (source, app, platform) in [
        ('no', false, false),
        ('app', true, false),
        ('platform', false, true),
      ]) {
        final reduced = app || platform;
        testWidgets(
          'reduced motion: with $source reduced motion the ${code.label} '
          'skeleton shimmer ${reduced ? 'stops' : 'keeps running'}',
          (tester) async {
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            await tester.pumpWidget(
              _host(code.build(loading: true), disableAnimations: app),
            );
            await tester.pump(_shimmerFrame);

            expect(tester.hasRunningAnimations, !reduced);
          },
        );

        testWidgets(
          'reduced motion: with $source reduced motion one frame after the '
          '${code.label} leaves its expired look the box '
          "${reduced ? 'shows' : 'still moves to'} the settled size",
          (tester) async {
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            Widget host({required bool expired}) => _host(
              code.build(expired: expired, compact: true),
              disableAnimations: app,
              textScale: 2,
            );
            // The target: the box once every animation has settled.
            await tester.pumpWidget(host(expired: true));
            await tester.pumpWidget(host(expired: false));
            await tester.pumpAndSettle();
            final target = tester.getRect(_frame);
            // A fresh, idle tree; then the same change and one frame.
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pumpWidget(host(expired: true));
            await tester.pumpAndSettle();
            await tester.pumpWidget(host(expired: false));
            await tester.pump();

            final settled = rectMoreOrLessEquals(target);
            expect(tester.getRect(_frame), reduced ? settled : isNot(settled));
          },
        );
      }

      testWidgets(
        'text scale: the ${code.label} expired and error looks at twice the '
        'text size show no overflow',
        (tester) async {
          for (final look in [
            code.build(expired: true, onRefreshPressed: _noop),
            code.build(unfit: true),
          ]) {
            await tester.pumpWidget(_host(look, textScale: 2));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );

      testWidgets(
        'target size: the ${code.label} Refresh button meets the platform size',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(code.build(expired: true, onRefreshPressed: _noop)),
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          handle.dispose();
        },
      );

      testWidgets(
        'screen reader: the ${code.label} reads as one image named by its '
        'label in every look',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final (look, name) in [
            (code.build(), _nameOf(code)),
            (code.build(loading: true), _nameOf(code, shown: false)),
            (
              code.build(unfit: true),
              _nameOf(code, shown: false, state: "Can't show code"),
            ),
            (code.build(expired: true), _nameOf(code, state: 'Code expired')),
          ]) {
            await tester.pumpWidget(_host(look));
            await tester.pump(_crossfadeEnd);
            expect(
              tester.getSemantics(_frame),
              matchesSemantics(label: name, isImage: true),
            );
          }
          handle.dispose();
        },
      );

      testWidgets(
        'contrast in every theme: the ${code.label} expired look passes text '
        'contrast and keeps its glyph color in every bundled theme',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final (mode, highContrast) in [
            (ThemeMode.light, StratumHighContrastMode.off),
            (ThemeMode.dark, StratumHighContrastMode.off),
            (ThemeMode.light, StratumHighContrastMode.on),
            (ThemeMode.dark, StratumHighContrastMode.on),
          ]) {
            final theme = '$mode, high contrast ${highContrast.name}';
            Future<void> show(Widget look) async {
              await tester.pumpWidget(
                _host(look, mode: mode, highContrast: highContrast),
              );
              await tester.pumpAndSettle();
            }

            await show(code.build(expired: true, onRefreshPressed: _noop));
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            expect(
              tester.renderObject(_glyph),
              paints..path(color: defaultThemeSet.light.palette.neutral.c950),
              reason: theme,
            );
            // The guideline reads only text a semantics node names; the state
            // text and the barcode's text sit under the image node.
            // The state text keeps the Figma look's gray, under the ratio in
            // the standard themes only.
            if (highContrast == StratumHighContrastMode.on) {
              expect(
                _cardContrastOf(tester, find.text('Code expired')),
                greaterThanOrEqualTo(
                  MinimumTextContrastGuideline.kMinimumRatioNormalText,
                ),
                reason: theme,
              );
            }
            final shown = code.shownText;
            if (shown == null) continue;
            await show(code.build());
            expect(
              _cardContrastOf(tester, find.text(shown)),
              greaterThanOrEqualTo(
                MinimumTextContrastGuideline.kMinimumRatioNormalText,
              ),
              reason: theme,
            );
          }
          handle.dispose();
        },
      );

      testWidgets(
        'color-only meaning: the ${code.label} expired and error looks show '
        'an icon and text under high contrast',
        (tester) async {
          for (final (look, icon, text) in [
            (
              code.build(expired: true),
              PhosphorIconsRegular.clockCountdown,
              'Code expired',
            ),
            (
              code.build(unfit: true),
              PhosphorIconsRegular.warningCircle,
              "Can't show code",
            ),
          ]) {
            await tester.pumpWidget(
              _host(look, highContrast: StratumHighContrastMode.on),
            );
            await tester.pumpAndSettle();
            expect(find.byIcon(icon), findsOneWidget);
            expect(find.text(text), findsOneWidget);
          }
        },
      );

      testWidgets(
        'mouse cursor: a mouse on the ${code.label} Refresh button shows the '
        'cursor of every tap surface',
        (tester) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            final tapSurface = await plainInkWellCursor(tester, _host);
            await tester.pumpWidget(
              _host(code.build(expired: true, onRefreshPressed: _noop)),
            );

            expect(
              await cursorAt(tester, tester.getCenter(_refresh)),
              tapSurface,
            );
          });
        },
      );
    }

    for (final (name, build, shownText, glyphSide)
        in <
          (String, Widget Function({required bool expired}), String?, double?)
        >[
          (
            'a QR code below the default custom size',
            _customQr(140),
            null,
            140,
          ),
          (
            'a QR code above the default custom size',
            _customQr(320),
            null,
            320,
          ),
          (
            'a barcode with a narrow custom width',
            _customBarcode(width: 160),
            _ean,
            null,
          ),
          (
            'a barcode with a short custom height',
            _customBarcode(height: 40),
            _ean,
            null,
          ),
        ]) {
      testWidgets(
        'text scale: $name at twice the text size shows no overflow, keeps '
        'its glyph size, and grows the box for the content',
        (tester) async {
          await tester.pumpWidget(_host(build(expired: false)));
          final glyphSize = tester.getSize(_glyph);
          final codeBox = tester.getSize(_frame);
          final textHeight = shownText == null
              ? null
              : tester.getSize(find.text(shownText)).height;
          if (glyphSide != null) expect(glyphSize, Size.square(glyphSide));

          await tester.pumpWidget(_host(build(expired: false), textScale: 2));
          expect(tester.getSize(_glyph), glyphSize);
          if (shownText != null) {
            expect(
              tester.getSize(find.text(shownText)).height,
              greaterThan(textHeight!),
            );
          }
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(_host(build(expired: true), textScale: 2));
          await tester.pumpAndSettle();
          final frame = tester.getRect(_frame);
          final content = tester.getRect(
            find
                .ancestor(of: _refresh, matching: find.byType(ColumnLayout))
                .first,
          );

          expect(tester.takeException(), isNull);
          expect(tester.getSize(_glyph), glyphSize);
          expect(frame.height, greaterThanOrEqualTo(codeBox.height));
          expect(content.top, greaterThanOrEqualTo(frame.top));
          expect(content.bottom, lessThanOrEqualTo(frame.bottom));
        },
      );
    }

    testWidgets(
      'text scale: a barcode shows its text larger at twice the text size and '
      'keeps its bars',
      (tester) async {
        final text = find.text(_ean);
        await tester.pumpWidget(_host(_barcode()));
        final textHeight = tester.getSize(text).height;
        final barsSize = tester.getSize(_glyph);
        final boxHeight = tester.getSize(_frame).height;

        await tester.pumpWidget(_host(_barcode(), textScale: 2));

        expect(tester.getSize(text).height, greaterThan(textHeight));
        expect(tester.getSize(_glyph), barsSize);
        expect(tester.getSize(_frame).height, greaterThan(boxHeight));
      },
    );

    testWidgets(
      'text scale: a barcode in its expired look with Refresh grows its box '
      'at twice the text size and clips none of the state content',
      (tester) async {
        await tester.pumpWidget(_host(_barcode(), textScale: 2));
        final codeHeight = tester.getSize(_frame).height;

        await tester.pumpWidget(
          _host(_barcode(expired: true, onRefreshPressed: _noop), textScale: 2),
        );
        await tester.pumpAndSettle();

        final frame = tester.getRect(_frame);
        final content = tester.getRect(
          find
              .ancestor(of: _refresh, matching: find.byType(ColumnLayout))
              .first,
        );
        expect(frame.height, greaterThan(codeHeight));
        expect(content.height, lessThanOrEqualTo(frame.height));
        expect(content.top, greaterThanOrEqualTo(frame.top));
        expect(content.bottom, lessThanOrEqualTo(frame.bottom));
      },
    );
  });
}
