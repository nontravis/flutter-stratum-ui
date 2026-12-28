import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/drag_to_close.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';

const _page = ValueKey<String>('page');
const _spot = Offset(400, 200);
const Widget _ground = ColoredBox(
  key: _page,
  color: Color(0xFF00FF00),
  child: SizedBox.expand(),
);

Future<void> _pumpPage(WidgetTester tester, Widget page) => tester.pumpWidget(
  MaterialApp(
    home: StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: page,
    ),
  ),
);

double _topOf(WidgetTester tester) => tester.getTopLeft(find.byKey(_page)).dy;

void main() {
  // 80 px down, in the short steps of a hand that starts to move.
  final leaning = List.filled(100, const Offset(0.16, 0.8));
  for (final (name, page) in [
    ('a plain page', const DragToClose(child: _ground)),
    (
      'a page inside a zoom',
      InteractiveViewer(minScale: 1, child: const DragToClose(child: _ground)),
    ),
    (
      'a page of selectable text',
      DragToClose(
        child: SelectionArea(
          child: Stack(
            children: [
              _ground,
              Text('Words to select ' * 40, style: const TextStyle(height: 3)),
            ],
          ),
        ),
      ),
    ),
    (
      'a page of slides a mouse drags',
      DragToClose(
        child: ScrollConfiguration(
          behavior: const MaterialScrollBehavior().copyWith(
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          child: PageView(children: const [_ground, SizedBox()]),
        ),
      ),
    ),
    (
      'a page of one big button',
      DragToClose(
        child: GestureDetector(onTap: () {}, child: _ground),
      ),
    ),
  ]) {
    testWidgets('a mouse drag that leans pulls $name with the pointer', (
      tester,
    ) async {
      await _pumpPage(tester, page);
      final rest = _topOf(tester);

      final mouse = await tester.startGesture(
        _spot,
        kind: PointerDeviceKind.mouse,
      );
      for (final move in leaning) {
        await mouse.moveBy(move);
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(_topOf(tester) - rest, greaterThan(75));
      await mouse.cancel();
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a mouse click that slips on a control or a link of the page '
      'presses it once, and a longer drag presses nothing', (tester) async {
    final presses = <String>[];
    final link = TapGestureRecognizer()..onTap = () => presses.add('link');
    addTearDown(link.dispose);
    await _pumpPage(
      tester,
      DragToClose(
        child: Stack(
          children: [
            _ground,
            // A control of the app's own, drawn by no known button.
            Positioned(
              left: 300,
              top: 150,
              width: 200,
              height: 100,
              child: GestureDetector(
                onTap: () => presses.add('control'),
                child: const ColoredBox(color: Color(0xFFFF0000)),
              ),
            ),
            Positioned(
              left: 300,
              top: 400,
              child: Text.rich(
                TextSpan(text: 'A link to press', recognizer: link),
                style: const TextStyle(fontSize: 40),
              ),
            ),
          ],
        ),
      ),
    );

    Future<void> press(Offset at, double slip) async {
      final mouse = await tester.startGesture(
        at,
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 4; i++) {
        await mouse.moveBy(Offset(0, slip / 4));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await tester.pumpAndSettle();
    }

    for (final slip in [0.0, 3.0, 16.0]) {
      await press(_spot, slip);
      expect(presses, ['control'], reason: 'slip $slip');
      expect(_topOf(tester), 0);
      presses.clear();
    }
    await press(const Offset(320, 420), 8);
    expect(presses, ['link']);
    presses.clear();

    await press(_spot, 40);
    expect(presses, isEmpty);
  });

  testWidgets('a trackpad pan after a click that slipped pulls the page and '
      'presses nothing', (tester) async {
    var presses = 0;
    await _pumpPage(
      tester,
      DragToClose(
        child: GestureDetector(onTap: () => presses++, child: _ground),
      ),
    );
    final mouse = await tester.startGesture(
      _spot,
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(10, 0));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(presses, 1);

    final pan = await tester.createGesture(kind: PointerDeviceKind.trackpad);
    await pan.panZoomStart(_spot);
    for (var i = 1; i <= 10; i++) {
      await pan.panZoomUpdate(_spot, pan: Offset(0, i * 8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(_topOf(tester), greaterThan(50));
    await pan.panZoomEnd();
    await tester.pumpAndSettle();

    expect(presses, 1);
  });
}
