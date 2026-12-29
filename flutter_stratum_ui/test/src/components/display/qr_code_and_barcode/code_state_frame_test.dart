import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'expired_blur_probe.dart';

const _glyphKey = Key('glyph');
const _glyphSize = Size(100, 100);
const _moduleSpan = 20.0;

Widget _frame(
  CodeLook look, {
  Size glyphSize = _glyphSize,
  VoidCallback? onRefreshPressed,
}) => CodeStateFrame(
  glyph: const SizedBox.expand(key: _glyphKey),
  glyphSize: glyphSize,
  moduleSpan: _moduleSpan,
  look: look,
  label: 'Code',
  onRefreshPressed: onRefreshPressed,
);

Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  double textScale = 1,
  bool reducedMotion = false,
}) => MediaQuery(
  data: MediaQueryData(
    textScaler: TextScaler.linear(textScale),
    disableAnimations: reducedMotion,
  ),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: FocusScope(autofocus: true, child: Center(child: child)),
        ),
      ),
    ),
  ),
);

final Finder _filled = find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration is StyleDecoration &&
      (widget.decoration as StyleDecoration).color != null,
);

StyleDecoration _decorationOf(WidgetTester tester, Finder box) =>
    tester.widget<DecoratedBox>(box).decoration as StyleDecoration;

StratumTheme _lightThemeOf(WidgetTester tester, Finder finder) =>
    StratumTheme.of(tester.element(finder), themeMode: ThemeMode.light);

Finder _errorFill(StratumTheme light) => find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration is StyleDecoration &&
      (widget.decoration as StyleDecoration).color ==
          light.color.background.defaults.surfaceLight,
);

Finder _strokeOf(StratumTheme light) => find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.position == DecorationPosition.foreground &&
      widget.decoration ==
          BoxDecoration(
            border: Border.all(color: light.color.border.control.solid),
          ),
);

Finder get _switcher => find.byType(AnimatedSwitcher);
Finder get _skeleton => find.byType(StratumSquareSkeleton);
Finder get _button => find.byType(StratumButton);

void main() {
  group('CodeStateFrame', () {
    test('codeLookOf orders loading over error over expired over code', () {
      CodeLook look({
        required bool loading,
        required bool fits,
        required bool expired,
      }) => codeLookOf(loading: loading, fits: fits, expired: expired);

      expect(look(loading: true, fits: false, expired: true), CodeLook.loading);
      expect(look(loading: false, fits: false, expired: true), CodeLook.error);
      expect(look(loading: false, fits: true, expired: true), CodeLook.expired);
      expect(look(loading: false, fits: true, expired: false), CodeLook.code);
    });

    testWidgets('loading look fills the glyph size with a skeleton', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_frame(CodeLook.loading)));

      expect(_skeleton, findsOneWidget);
      expect(tester.getSize(_skeleton), _glyphSize);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('reduced motion stops the shimmer', (tester) async {
      await tester.pumpWidget(
        _host(_frame(CodeLook.loading), reducedMotion: true),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(_skeleton, findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('expired look dims the glyph', (tester) async {
      await tester.pumpWidget(_host(_frame(CodeLook.expired)));

      final dim = find.ancestor(
        of: find.byKey(_glyphKey),
        matching: find.byType(Opacity),
      );
      expect(tester.widget<Opacity>(dim).opacity, lessThan(1));
    });

    testWidgets('expired look blurs the glyph and leaves the icon, text, and '
        'Refresh button sharp', (tester) async {
      await tester.pumpWidget(
        _host(_frame(CodeLook.expired, onRefreshPressed: () {})),
      );

      final blur = find.byType(ExpiredCodeBlur);
      expect(blur, findsOneWidget);
      expect(
        find.descendant(of: blur, matching: find.byKey(_glyphKey)),
        findsOneWidget,
      );
      for (final sharp in [
        find.byIcon(PhosphorIconsRegular.clockCountdown),
        find.text('Code expired'),
        _button,
      ]) {
        expect(find.descendant(of: blur, matching: sharp), findsNothing);
      }
      final sigma = expectExpiredBlurPainted(tester);
      expect(sigma, greaterThanOrEqualTo(_glyphSize.width / _moduleSpan));
    });

    testWidgets('code look paints the glyph with no blur', (tester) async {
      await tester.pumpWidget(_host(_frame(CodeLook.code)));

      expect(find.byType(ExpiredCodeBlur), findsNothing);
      expect(tester.layers.whereType<ImageFilterLayer>(), isEmpty);
    });

    testWidgets('expired look shows its icon and text and no button without '
        'onRefreshPressed', (tester) async {
      await tester.pumpWidget(_host(_frame(CodeLook.expired)));

      expect(find.byIcon(PhosphorIconsRegular.clockCountdown), findsOneWidget);
      expect(find.text('Code expired'), findsOneWidget);
      expect(_button, findsNothing);
    });

    testWidgets('a parent with less room shrinks the glyph keeping its '
        'aspect ratio', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 40,
            child: _frame(CodeLook.code, glyphSize: const Size(80, 40)),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(_glyphKey)), const Size(40, 20));
    });

    testWidgets('code look shows the glyph at full strength', (tester) async {
      await tester.pumpWidget(_host(_frame(CodeLook.code)));

      expect(tester.getSize(find.byKey(_glyphKey)), _glyphSize);
      expect(
        find.ancestor(
          of: find.byKey(_glyphKey),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
    });

    for (final look in [CodeLook.error, CodeLook.expired]) {
      testWidgets('overflowing state content enlarges the box in the '
          '${look.name} look', (tester) async {
        const short = Size(120, 40);
        await tester.pumpWidget(
          _host(
            _frame(look, glyphSize: short, onRefreshPressed: () {}),
            textScale: 2,
          ),
        );

        final box = tester.getSize(find.byType(CodeStateFrame));
        expect(box.width, short.width);
        expect(box.height, greaterThan(short.height));
      });
    }

    testWidgets('Refresh runs onRefreshPressed on Enter and Space', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(
        _host(_frame(CodeLook.expired, onRefreshPressed: () => pressed++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(pressed, 2);
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('Refresh is the outline small Button with its icon under '
          'the light mode in a ${mode.name} app theme', (tester) async {
        await tester.pumpWidget(
          _host(_frame(CodeLook.expired, onRefreshPressed: () {}), mode: mode),
        );

        final button = tester.widget<StratumButton>(_button);
        expect(button.label, 'Refresh');
        expect(button.style, StratumButtonStyle.outline);
        expect(button.size, WidgetSize.small);
        expect(button.leadingIcon, PhosphorIconsRegular.arrowClockwise);
        expect(button.themeMode, ThemeMode.light);
      });
    }

    testWidgets('error look shows its icon and text under the light mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_frame(CodeLook.error), mode: ThemeMode.dark),
      );

      expect(find.byIcon(PhosphorIconsRegular.warningCircle), findsOneWidget);
      final context = tester.element(find.text("Can't show code"));
      final style = StratumTextStyle.body.s14.regular.colorSecondary;
      final text = tester.widget<Text>(find.text("Can't show code"));
      expect(
        text.style?.color,
        isSameColorAs(style.lightTheme.build(context).color!),
      );
      expect(
        text.style?.color,
        isNot(isSameColorAs(style.darkTheme.build(context).color!)),
      );
      final icon = tester.widget<Icon>(
        find.byIcon(PhosphorIconsRegular.warningCircle),
      );
      final light = StratumTheme.of(context, themeMode: ThemeMode.light);
      expect(icon.color, isSameColorAs(light.color.icon.color.negative));
    });

    testWidgets('state change crossfades on the default curve', (tester) async {
      await tester.pumpWidget(_host(_frame(CodeLook.loading)));
      await tester.pumpWidget(_host(_frame(CodeLook.error)));
      await tester.pump(const Duration(milliseconds: 1));

      final switcher = tester.widget<AnimatedSwitcher>(_switcher);
      expect(switcher.duration, greaterThan(Duration.zero));
      expect(switcher.switchInCurve, Curves.easeInOutSine);
      expect(switcher.switchOutCurve, Curves.easeInOutSine);
      expect(_skeleton, findsOneWidget);
      expect(find.text("Can't show code"), findsOneWidget);

      await tester.pump(switcher.duration);
      expect(_skeleton, findsNothing);
    });

    testWidgets('loading skeleton draws under the light mode in a dark app '
        'theme', (tester) async {
      await tester.pumpWidget(
        _host(_frame(CodeLook.loading), mode: ThemeMode.dark),
      );

      expect(
        tester.widget<StratumSquareSkeleton>(_skeleton).themeMode,
        ThemeMode.light,
      );
    });

    for (final gapMs in [20, 100]) {
      testWidgets('a look that returns within its fade lays out clean with '
          '$gapMs ms between changes', (tester) async {
        await tester.pumpWidget(_host(_frame(CodeLook.code)));
        for (final look in [
          CodeLook.expired,
          CodeLook.code,
          CodeLook.expired,
        ]) {
          await tester.pumpWidget(_host(_frame(look)));
          await tester.pump(Duration(milliseconds: gapMs));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Code expired'), findsOneWidget);
      });
    }

    testWidgets('a leaving Refresh takes no tap and no key while the look '
        'fades', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _host(_frame(CodeLook.expired, onRefreshPressed: () => pressed++)),
      );
      await tester.pumpWidget(
        _host(_frame(CodeLook.loading, onRefreshPressed: () => pressed++)),
      );
      await tester.pump(const Duration(milliseconds: 1));

      expect(_button, findsOneWidget);
      await tester.tap(_button, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 0);
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('the expired card is opaque white with the large radius and '
          'shadow 3 under the light mode in a ${mode.name} app theme', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_frame(CodeLook.expired), mode: mode));

        final text = find.text('Code expired');
        final card = _decorationOf(
          tester,
          find.ancestor(of: text, matching: _filled).first,
        );
        final light = _lightThemeOf(tester, text);
        expect(card.color, isSameColorAs(light.transparent.white.p100));
        expect(card.color!.a, 1);
        expect(card.borderRadius, BorderRadius.circular(light.radius.lg));
        expect(card.dropShadow, light.shadow.level3);
        expect(
          tester.widget<Text>(text).style?.color,
          isSameColorAs(light.color.text.defaults.secondary),
        );
        expect(
          tester.widget<Icon>(find.byType(Icon)).color,
          isSameColorAs(light.color.icon.color.warning),
        );
      });

      for (final (name, code, boxOf) in [
        (
          'a 160 px square on the QR code card of 200',
          const StratumQrCode(data: ''),
          (Rect area) =>
              Rect.fromCenter(center: area.center, width: 160, height: 160),
        ),
        (
          'a 256 px square on a QR code card of 320',
          const StratumQrCode(data: '', customSize: 320),
          (Rect area) =>
              Rect.fromCenter(center: area.center, width: 256, height: 256),
        ),
        (
          '11 px in from each side of the barcode area',
          const StratumBarcode(data: '', customWidth: 320),
          (Rect area) => area.deflate(11),
        ),
      ]) {
        testWidgets('the error box is $name, filled and stroked with square '
            'corners, in a ${mode.name} app theme', (tester) async {
          await tester.pumpWidget(_host(code, mode: mode));

          final text = find.text("Can't show code");
          final light = _lightThemeOf(tester, text);
          final fill = _errorFill(light);
          expect(fill, findsOneWidget);
          expect(_decorationOf(tester, fill).borderRadius, isNull);
          expect(_decorationOf(tester, fill).dropShadow, isNull);
          final stroke = _strokeOf(light);
          expect(stroke, findsOneWidget);
          expect(tester.getRect(stroke), tester.getRect(fill));
          final area = tester.getRect(find.byType(CodeStateFrame));
          expect(tester.getRect(fill), rectMoreOrLessEquals(boxOf(area)));
          // The message card is gone; only the code's own white card is left.
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.decoration is StyleDecoration &&
                  (widget.decoration as StyleDecoration).color ==
                      light.transparent.white.p100,
            ),
            findsOneWidget,
          );
        });
      }
    }

    testWidgets('a barcode in a parent with no width limit keeps its width in '
        'the error look', (tester) async {
      await tester.pumpWidget(
        _host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [StratumBarcode(data: '', loading: true)],
          ),
        ),
      );
      final loading = tester.getSize(find.byType(CodeStateFrame)).width;

      await tester.pumpWidget(
        _host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [StratumBarcode(data: '')],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final area = tester.getRect(find.byType(CodeStateFrame));
      final light = _lightThemeOf(tester, find.text("Can't show code"));
      final box = tester.getRect(_errorFill(light));
      expect(area.width, loading);
      expect(box.left - area.left, 11);
      expect(area.right - box.right, 11);
    });

    for (final (name, code) in [
      ('QR code', const StratumQrCode(data: '', customSize: 120)),
      (
        'barcode',
        const StratumBarcode(data: '', customWidth: 160, customHeight: 24),
      ),
    ]) {
      testWidgets('the $name error box grows with its content at twice the '
          'text size and keeps it clear of the stroke', (tester) async {
        final text = find.text("Can't show code");
        Rect box() => tester.getRect(_errorFill(_lightThemeOf(tester, text)));
        await tester.pumpWidget(_host(code));
        final unscaled = box();

        await tester.pumpWidget(_host(code, textScale: 2));

        final scaled = box();
        final gap = _lightThemeOf(tester, text).space.sm;
        final area = tester.getRect(find.byType(CodeStateFrame));
        expect(scaled.height, greaterThan(unscaled.height));
        expect(
          tester.getRect(find.byType(Icon)).top - scaled.top,
          greaterThanOrEqualTo(gap),
        );
        expect(
          scaled.bottom - tester.getRect(text).bottom,
          greaterThanOrEqualTo(gap),
        );
        expect(area.expandToInclude(scaled), area);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('expiredText, refreshLabel, and errorText replace the '
        'built-in strings', (tester) async {
      Widget frame(CodeLook look) => CodeStateFrame(
        glyph: const SizedBox.expand(),
        glyphSize: _glyphSize,
        moduleSpan: _moduleSpan,
        look: look,
        label: 'Code',
        expiredText: 'Ablaufen',
        refreshLabel: 'Neu laden',
        errorText: 'Fehler',
        onRefreshPressed: () {},
      );

      await tester.pumpWidget(_host(frame(CodeLook.expired)));
      expect(find.text('Ablaufen'), findsOneWidget);
      expect(find.text('Neu laden'), findsOneWidget);
      expect(find.text('Code expired'), findsNothing);

      await tester.pumpWidget(_host(frame(CodeLook.error)));
      await tester.pumpAndSettle();
      expect(find.text('Fehler'), findsOneWidget);
      expect(find.text("Can't show code"), findsNothing);
    });

    testWidgets('reduced motion shows the new look at once', (tester) async {
      await tester.pumpWidget(
        _host(_frame(CodeLook.loading), reducedMotion: true),
      );
      await tester.pumpWidget(
        _host(_frame(CodeLook.error), reducedMotion: true),
      );
      await tester.pump();

      expect(_skeleton, findsNothing);
      expect(find.text("Can't show code"), findsOneWidget);
    });
  });
}
