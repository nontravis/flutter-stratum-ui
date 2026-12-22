import 'dart:ui' show PictureRecorder;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _ink = Color(0xFF123456);
const _label = 'Remove Draft';

Finder get _subject => find.byType(StratumBadgeCloseButton);

Finder get _glyph => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is CloseGlyphPainter,
  ),
);

Widget _button({
  FullWidgetState state = FullWidgetState.normal,
  VoidCallback? onPressed,
  WidgetSize size = WidgetSize.small,
  Color? glyphColor = _ink,
  StratumBadgeCloseButtonMetrics? metrics,
  double? box,
}) => StratumBadgeCloseButton(
  size: size,
  metrics: metrics,
  box: box,
  state: state,
  onPressed: onPressed,
  semanticsLabel: _label,
  glyphColor: glyphColor,
);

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

/// The color the glyph's last stroke paints, the glyph itself after any
/// shadow strokes.
Color _glyphColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(_glyph),
    paints..everything((method, arguments) {
      if (method == #drawPath) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

void main() {
  group('StratumBadgeCloseButton', () {
    testWidgets('the glyph takes its opacity once where the two strokes '
        'cross', (tester) async {
      const scale = 8.0;
      const side = 7.0;
      final recorder = PictureRecorder();
      const CloseGlyphPainter(
        color: Color(0xFF000000),
        shadows: [],
        opacity: 0.6,
      ).paint(Canvas(recorder)..scale(scale), const Size.square(side));
      final bytes = await tester.runAsync(() async {
        final image = await recorder.endRecording().toImage(
          (side * scale).round(),
          (side * scale).round(),
        );
        return image.toByteData();
      });
      double alphaAt(double x, double y) {
        final width = (side * scale).round();
        final offset = (y.round() * width + x.round()) * 4;
        return bytes!.getUint8(offset + 3) / 255;
      }

      final center = alphaAt(side * scale / 2, side * scale / 2);
      final arm = alphaAt(side * scale / 4, side * scale / 4);
      expect(arm, closeTo(0.6, 0.02));
      expect(center, closeTo(arm, 0.02));
    });

    testWidgets(
      'the ink of the glyph spans the 7 point path plus its square caps, '
      'about 9 points',
      (tester) async {
        const scale = 8.0;
        const side = 7.0;
        const pad = 2.0;
        const full = side + 2 * pad;
        final recorder = PictureRecorder();
        const CloseGlyphPainter(
          color: Color(0xFF000000),
          shadows: [],
          opacity: 1,
        ).paint(
          Canvas(recorder)
            ..scale(scale)
            ..translate(pad, pad),
          const Size.square(side),
        );
        final bytes = await tester.runAsync(() async {
          final image = await recorder.endRecording().toImage(
            (full * scale).round(),
            (full * scale).round(),
          );
          return image.toByteData();
        });
        final width = (full * scale).round();
        var left = width;
        var right = -1;
        for (var y = 0; y < width; y++) {
          for (var x = 0; x < width; x++) {
            if (bytes!.getUint8((y * width + x) * 4 + 3) > 25) {
              if (x < left) left = x;
              if (x > right) right = x;
            }
          }
        }

        expect((right - left + 1) / scale, closeTo(9, 0.3));
      },
    );

    testWidgets('the glyph shows at opacity 0.6, 1.0, and 0.7 in the normal, '
        'hovered, and pressed states', (tester) async {
      for (final (state, opacity) in [
        (FullWidgetState.normal, 0.6),
        (FullWidgetState.hovered, 1.0),
        (FullWidgetState.pressed, 0.7),
      ]) {
        await tester.pumpWidget(themedHost(_button(state: state)));
        await tester.pumpAndSettle();
        expect(_glyphColor(tester).a, closeTo(opacity, 0.01), reason: '$state');
        expect(
          _glyphColor(tester),
          isSameColorAs(_ink.withValues(alpha: opacity)),
        );
      }
    });

    testWidgets('the button takes a 16 px box at every badge size with the '
        'glyph centered in it', (tester) async {
      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
        WidgetSize.huge,
      ]) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: _button(size: size),
            ),
          ),
        );

        expect(
          tester.getSize(_subject),
          const Size.square(16),
          reason: '$size',
        );
        expect(
          tester.getCenter(_glyph) - tester.getCenter(_subject),
          Offset.zero,
          reason: '$size',
        );
      }
    });

    testWidgets('a mouse over the button lifts the glyph to full opacity and '
        'leaving it drops it back', (tester) async {
      await tester.pumpWidget(themedHost(_button(onPressed: () {})));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(1, 1));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(_glyphColor(tester).a, closeTo(1.0, 0.01));

      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(_glyphColor(tester).a, closeTo(0.6, 0.01));
    });

    testWidgets('a press on the button settles the glyph at opacity 0.7', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_button(onPressed: () {})));
      final touch = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_glyphColor(tester).a, closeTo(0.7, 0.01));
      await touch.up();
    });

    testWidgets('the glyph keeps the Figma size and the hit area is a 24 px '
        'square centered on the glyph', (tester) async {
      final step = StratumBadgeCloseButtonMetrics.of(WidgetSize.small);
      await tester.pumpWidget(themedHost(_button(onPressed: () {})));
      final handle = tester.ensureSemantics();

      final glyph = tester.getSize(_glyph);
      expect(glyph.width, greaterThanOrEqualTo(step.glyph));
      final node = tester.getSemantics(find.bySemanticsLabel(_label));
      expect(node.rect.size, const Size.square(24));
      expect(
        tester.getRect(_subject).center,
        tester.getCenter(find.bySemanticsLabel(_label)),
      );
      handle.dispose();
    });

    testWidgets('metrics replace the glyph of the step for this button only', (
      tester,
    ) async {
      final custom = StratumBadgeCloseButtonMetrics.of(WidgetSize.small)
          .copyWith(glyph: 9);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              _button(onPressed: () {}, metrics: custom),
              _button(onPressed: () {}),
            ],
          ),
        ),
      );
      final glyphs = _glyph.evaluate().map((e) => e.size).toList();
      expect(glyphs, [const Size.square(9), const Size.square(7)]);
    });

    testWidgets('a drawn box under 24 px keeps a 24 px square hit area', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final narrow = StratumBadgeCloseButtonMetrics.of(WidgetSize.small)
          .copyWith(box: 12);
      await tester.pumpWidget(
        themedHost(_button(onPressed: () {}, metrics: narrow)),
      );
      expect(tester.getSize(_subject), const Size.square(12));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)).rect.size,
        const Size.square(24),
      );
      handle.dispose();
    });

    testWidgets('a drawn box over 24 px takes its own size as the hit area', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final wide = StratumBadgeCloseButtonMetrics.of(WidgetSize.small)
          .copyWith(box: 30);
      await tester.pumpWidget(
        themedHost(_button(onPressed: () {}, metrics: wide)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)).rect.size,
        const Size.square(30),
      );
      handle.dispose();
    });

    testWidgets('a box prop wins over the metrics box', (tester) async {
      final wide = StratumBadgeCloseButtonMetrics.of(WidgetSize.small)
          .copyWith(box: 30);
      await tester.pumpWidget(
        themedHost(_button(onPressed: () {}, metrics: wide, box: 20)),
      );
      expect(tester.getSize(_subject), const Size.square(20));
    });

    testWidgets(
      'Enter, Space, Delete, and Backspace each call onPressed once',
      (tester) async {
        var calls = 0;
        await tester.pumpWidget(
          _keyboardHost(_button(onPressed: () => calls++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        for (final (index, key) in [
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.delete,
          LogicalKeyboardKey.backspace,
        ].indexed) {
          await tester.sendKeyEvent(key);
          await tester.pump();
          expect(calls, index + 1, reason: key.keyLabel);
        }
      },
    );

    testWidgets('a tap on the button calls onPressed once', (tester) async {
      var calls = 0;
      await tester.pumpWidget(themedHost(_button(onPressed: () => calls++)));
      await tester.tap(_subject);
      await tester.pump();
      expect(calls, 1);
    });

    testWidgets('under a disabled ancestor the button takes no tap and no '
        'focus', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _keyboardHost(
          StratumDisabled(
            disabled: true,
            child: _button(onPressed: () => calls++),
          ),
        ),
      );
      await tester.tap(_subject, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(calls, 0);
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    testWidgets('a held Enter, Space, Delete, or Backspace calls onPressed '
        'once, not once per key repeat', (tester) async {
      var calls = 0;
      await tester.pumpWidget(_keyboardHost(_button(onPressed: () => calls++)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      for (final key in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.delete,
        LogicalKeyboardKey.backspace,
      ]) {
        final before = calls;
        await tester.sendKeyDownEvent(key);
        await tester.sendKeyRepeatEvent(key);
        await tester.sendKeyRepeatEvent(key);
        await tester.sendKeyUpEvent(key);
        await tester.pump();
        expect(calls - before, 1, reason: key.keyLabel);
      }
    });

    testWidgets('a disabled ancestor that turns on while the button holds '
        'focus takes the focus away and the keys stop', (tester) async {
      var calls = 0;
      Widget host({required bool disabled}) => _keyboardHost(
        StratumDisabled(
          disabled: disabled,
          child: _button(onPressed: () => calls++),
        ),
      );
      await tester.pumpWidget(host(disabled: false));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));

      await tester.pumpWidget(host(disabled: true));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(calls, 0);
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    testWidgets('the glyph shows jump to the settled opacity under reduced '
        'motion and fade without it', (tester) async {
      for (final (source, reduced) in [('no', false), ('app', true)]) {
        Widget host(FullWidgetState state) => MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: themedHost(_button(state: state)),
        );
        await tester.pumpWidget(host(FullWidgetState.normal));
        await tester.pumpAndSettle();
        await tester.pumpWidget(host(FullWidgetState.hovered));
        await tester.pump();
        final alpha = _glyphColor(tester).a;
        expect(
          alpha,
          reduced ? closeTo(1.0, 0.01) : lessThan(0.99),
          reason: '$source reduced motion',
        );
      }
    });

    for (final (platform, height) in [
      for (final platform in [TargetPlatform.iOS, TargetPlatform.android])
        for (final height in [10.0, 40.0]) (platform, height),
    ]) {
      testWidgets('target size: on ${platform.name} a removable badge and tag '
          "at a custom height of $height take a tap 12 px from the glyph's "
          'center and none past it', (tester) async {
        final handle = tester.ensureSemantics();
        debugDefaultTargetPlatformOverride = platform;
        try {
          var calls = 0;
          void remove() => calls++;
          for (final widget in [
            StratumBadge(
              label: 'Draft',
              customHeight: height,
              onRemove: remove,
            ),
            StratumTag(label: 'Draft', customHeight: height, onRemove: remove),
          ]) {
            calls = 0;
            await tester.pumpWidget(themedHost(widget));
            final node = tester.getSemantics(
              find.bySemanticsLabel('Remove Draft'),
            );
            expect(node.rect.size, const Size(24, 24));
            final center = tester.getCenter(
              find.byType(StratumBadgeCloseButton),
            );
            await tester.tapAt(center + const Offset(0, 11.5));
            await tester.pump();
            expect(calls, 1, reason: '${widget.runtimeType} 11.5 px');
            await tester.tapAt(center + const Offset(0, -11.5));
            await tester.pump();
            expect(calls, 2, reason: '${widget.runtimeType} -11.5 px');
            await tester.tapAt(center + const Offset(0, 12.5));
            await tester.pump();
            expect(calls, 2, reason: '${widget.runtimeType} 12.5 px');
            await tester.tapAt(center + const Offset(0, -12.5));
            await tester.pump();
            expect(calls, 2, reason: '${widget.runtimeType} -12.5 px');
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
          handle.dispose();
        }
      });
    }

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('target size: on ${platform.name} a removable badge and tag '
          'at a narrow custom width keep the 24 px close area', (tester) async {
        final handle = tester.ensureSemantics();
        debugDefaultTargetPlatformOverride = platform;
        try {
          var calls = 0;
          void remove() => calls++;
          for (final widget in [
            StratumBadge(label: 'Draft', customWidth: 20, onRemove: remove),
            StratumTag(label: 'Draft', customWidth: 20, onRemove: remove),
          ]) {
            calls = 0;
            await tester.pumpWidget(themedHost(widget));
            expect(tester.takeException(), isNull);
            final node = tester.getSemantics(
              find.bySemanticsLabel('Remove Draft'),
            );
            expect(node.rect.size, const Size(24, 24));
            final center = tester.getCenter(
              find.byType(StratumBadgeCloseButton),
            );
            await tester.tapAt(center + const Offset(0, 11.5));
            await tester.pump();
            expect(calls, 1, reason: '${widget.runtimeType} 11.5 px');
            await tester.tapAt(center + const Offset(0, 12.5));
            await tester.pump();
            expect(calls, 1, reason: '${widget.runtimeType} 12.5 px');
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
          handle.dispose();
        }
      });
    }
  });
}
