import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'text_boxes.dart';

const _rail = Key('slider_track.rail');
const _fill = Key('slider_track.fill');
const _endHandle = Key('slider_track.handle.end');

/// Builds one public track form at [value].
typedef _Track = Widget Function(
  double value, {
  bool disabled,
  bool showTooltip,
});

final Map<Axis, _Track> _tracks = {
  Axis.horizontal: (value, {disabled = false, showTooltip = false}) =>
      StratumTrackHorizontal(
        value: value,
        disabled: disabled,
        showTooltip: showTooltip,
        valueText: _percent,
        semanticLabel: 'Volume',
        onChanged: (_) {},
      ),
  Axis.vertical: (value, {disabled = false, showTooltip = false}) =>
      StratumTrackVertical(
        value: value,
        disabled: disabled,
        showTooltip: showTooltip,
        valueText: _percent,
        semanticLabel: 'Volume',
        onChanged: (_) {},
      ),
};

String _percent(double value) => '${value.round()} percent';

Rect _rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

void main() {
  for (final MapEntry(key: axis, value: track) in _tracks.entries) {
    group('${axis.name} track gate', () {
      testWidgets('text scale: at twice the text size the track keeps its size '
          'and its tooltip text grows whole', (tester) async {
        Future<(Size, Size, Rect)> drawnAt(double textScale) async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpWidget(
            themedHost(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
                child: HitOnlyRegion(
                  child: Center(child: track(50, showTooltip: true)),
                ),
              ),
            ),
          );
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(_rect(tester, _endHandle).center);
          await tester.pumpAndSettle();
          final tooltip = find.byType(StratumSimpleTooltip);
          final text = wholeTextRect(
            tester,
            find.descendant(of: tooltip, matching: find.text('50 percent')),
          );
          expect(holds(tester.getRect(tooltip), text), isTrue);
          final sizes = (
            _rect(tester, _rail).size,
            _rect(tester, _endHandle).size,
            text,
          );
          await mouse.removePointer();
          return sizes;
        }

        final (rail, handle, text) = await drawnAt(1);
        final (scaledRail, scaledHandle, scaledText) = await drawnAt(2);

        expect(tester.takeException(), isNull);
        expect(scaledRail, rail);
        expect(scaledHandle, handle);
        expect(scaledText.height, greaterThan(text.height * 1.5));
      });

      testWidgets('color-only meaning: a value shows by the handle and the '
          'fill, and disabled by its flag and cursor', (tester) async {
        final semantics = tester.ensureSemantics();
        Widget host(double value, {bool disabled = false}) =>
            StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              highContrast: StratumHighContrastMode.on,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: HitOnlyRegion(
                  child: Center(child: track(value, disabled: disabled)),
                ),
              ),
            );
        // How far the handle and the fill reach from the minimum end.
        (double, double) reach() {
          final rail = _rect(tester, _rail);
          final handle = _rect(tester, _endHandle).center;
          final fill = _rect(tester, _fill);
          return axis == Axis.horizontal
              ? (handle.dx - rail.left, fill.width)
              : (rail.bottom - handle.dy, fill.height);
        }

        await tester.pumpWidget(host(20));
        final (handle, fill) = reach();
        await tester.pumpWidget(host(80));
        await tester.pumpAndSettle();
        expect(reach().$1, greaterThan(handle));
        expect(reach().$2, greaterThan(fill));

        await tester.pumpWidget(host(80, disabled: true));
        await tester.pumpAndSettle();
        expect(
          tester.semantics
              .find(find.byKey(_endHandle))
              .flagsCollection
              .isEnabled,
          Tristate.isFalse,
        );
        expect(
          await cursorAt(tester, _rect(tester, _rail).center),
          SystemMouseCursors.forbidden,
        );
        semantics.dispose();
      });

      testWidgets("contrast and labels: the handle's node is named, and each "
          'tap target', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            ColoredBox(
              color: fakeTheme.color.background.defaults.normal,
              child: HitOnlyRegion(child: Center(child: track(50))),
            ),
          ),
        );

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        // The guideline skips a node with no tap action, as a slider's is.
        expect(tester.semantics.find(find.byKey(_endHandle)).label, 'Volume');
        semantics.dispose();
      });
    });
  }
}
