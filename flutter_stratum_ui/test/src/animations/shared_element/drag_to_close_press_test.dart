import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/drag_to_close.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/number_input/number_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_expand_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';
import '../../components/common/fakes/windows_arrow_finder.dart';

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

/// Presses the mouse at [at], runs [whileHeld], and lifts it [slip] px lower.
Future<void> _press(
  WidgetTester tester,
  Offset at,
  double slip, {
  Future<void> Function()? whileHeld,
}) async {
  final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
  await tester.pump(const Duration(milliseconds: 20));
  await whileHeld?.call();
  for (var i = 0; i < 4; i++) {
    await mouse.moveBy(Offset(0, slip / 4));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await mouse.up();
  await mouse.removePointer();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// A box of the app's own that runs [onTap].
Widget _box(VoidCallback? onTap) => GestureDetector(
  onTap: onTap,
  child: const ColoredBox(
    color: Color(0xFFFF0000),
    child: SizedBox(width: 120, height: 60),
  ),
);

/// Adds what a press runs to [log].
typedef _Controls = Widget Function(List<String> log);

/// Controls, each centered on the page or found by a finder, under which
/// another one lies that must stay alone.
final _controls = <(String, _Controls, Finder?)>[
  (
    'a seek bar that reads where the pointer is',
    (log) => Center(
      child: GestureDetector(
        onTapUp: (details) => log.add('${details.localPosition.dx.round()}'),
        child: const ColoredBox(
          key: ValueKey('seek'),
          color: Color(0xFFFF0000),
          child: SizedBox(width: 400, height: 60),
        ),
      ),
    ),
    find.byKey(const ValueKey('seek')),
  ),
  (
    'the chevron of a tree row',
    (log) => StratumTreeView(
      showExpandButton: StratumTreeExpandButtonMode.always,
      nodes: const [
        StratumTreeNode(
          id: 'docs',
          label: 'Documents',
          children: [StratumTreeNode(id: 'a', label: 'A')],
        ),
      ],
      onSelected: (id) => log.add('selected $id'),
      onExpandChanged: (id, isExpanded) => log.add('expanded $id'),
    ),
    find.byType(TreeExpandButton),
  ),
  (
    'a rating on a card',
    (log) => GestureDetector(
      onTap: () => log.add('card'),
      child: ColoredBox(
        color: const Color(0xFFEEEEEE),
        child: Center(
          child: StratumRating(
            semanticLabel: 'Rate',
            score: 1,
            onChanged: (score) => log.add('rated $score'),
          ),
        ),
      ),
    ),
    find.byType(StratumRating),
  ),
  (
    'the rail of a range slider',
    (log) => Center(
      child: StratumHorizontalSlider.range(
        semanticLabel: 'Price',
        startValue: 0,
        endValue: 20,
        maximum: 100,
        onChanged: (range) => log.add('$range'),
      ),
    ),
    find.byKey(const Key('slider_track.rail')),
  ),
  (
    'a slider of the app',
    (log) => Center(
      child: Slider(value: 0, onChanged: (value) => log.add('$value')),
    ),
    find.byType(Slider),
  ),
  (
    'a button whose child opens a menu',
    (log) => Center(
      child: ElevatedButton(
        onPressed: () => log.add('button'),
        child: GestureDetector(
          onSecondaryTapUp: (_) => log.add('menu'),
          child: const SizedBox(width: 100, height: 40, child: Text('Open')),
        ),
      ),
    ),
    find.byType(ElevatedButton),
  ),
  for (final (name, field) in _fields)
    (
      name,
      (log) => Center(
        child: SizedBox(
          width: 400,
          child: Focus(
            canRequestFocus: false,
            onFocusChange: (isFocused) => log.addAll([if (isFocused) 'focus']),
            child: field,
          ),
        ),
      ),
      find.byType(EditableText),
    ),
];

/// Fields a click puts the caret in.
final _fields = <(String, Widget)>[
  ('a text input', const StratumTextInput(label: 'Name')),
  ('a tag input', const StratumTagInput(semanticLabel: 'Tags')),
  ('a PIN input', const StratumPinInput(semanticLabel: 'Code')),
  ('a text area', const StratumTextArea(semanticLabel: 'Notes')),
  (
    'a combobox',
    StratumCombobox<String>(label: 'City', optionsBuilder: (_) => const []),
  ),
  (
    'a number input',
    StratumNumberInput(label: 'Count', value: 1, onChanged: (_) {}),
  ),
];

void main() {
  // 80 px down, in the short steps of a hand that starts to move.
  final leaning = List.filled(100, const Offset(0.16, 0.8));
  for (final (name, page, travel) in [
    ('a plain page', const DragToClose(child: _ground), 75),
    (
      'a page inside a zoom',
      InteractiveViewer(minScale: 1, child: const DragToClose(child: _ground)),
      75,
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
      75,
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
      75,
    ),
    (
      'a page of one big button',
      DragToClose(
        child: GestureDetector(onTap: () {}, child: _ground),
      ),
      // Less the slack of a click, as under a finger.
      60,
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

      expect(_topOf(tester) - rest, greaterThan(travel));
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

    for (final slip in [0.0, 3.0, 15.0]) {
      await _press(tester, _spot, slip);
      expect(presses, ['control'], reason: 'slip $slip');
      expect(_topOf(tester), 0);
      presses.clear();
    }
    await _press(tester, const Offset(320, 420), 8);
    expect(presses, ['link']);
    presses.clear();

    await _press(tester, _spot, 40);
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

  for (final (name, controls, finder) in _controls) {
    testWidgets(
      'a mouse click that slips on $name acts as one that does not',
      (tester) async {
        final log = <String>[];
        await _pumpPage(
          tester,
          HitOnlyRegion(
            child: DragToClose(
              child: Material(
                key: _page,
                child: SizedBox.expand(child: controls(log)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final box = tester.getRect(finder!);
        // Off the center, where a screen reader's tap would land.
        final at = Offset(box.left + box.width * 0.75, box.center.dy);

        await _press(tester, at, 0);
        final straight = [...log];
        expect(straight, hasLength(1));

        for (final slip in [3.0, 15.0]) {
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump();
          log.clear();
          await _press(tester, at, slip);
          expect(log, straight, reason: 'slip $slip');
          expect(_topOf(tester), 0, reason: 'slip $slip');
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.android,
      }),
    );
  }

  testWidgets(
    'a mouse drag down from a text area selects its text and leaves '
    'the page, and one from a PIN input pulls the page',
    (tester) async {
      final text = TextEditingController(text: 'one\ntwo\nthree\nfour');
      addTearDown(text.dispose);
      await _pumpPage(
        tester,
        DragToClose(
          child: Material(
            key: _page,
            child: ListView(
              children: [
                StratumTextArea(semanticLabel: 'Notes', controller: text),
                const StratumPinInput(semanticLabel: 'Code'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final editors = find.byType(EditableText);

      Future<double> pull(Offset from) async {
        final mouse = await tester.startGesture(
          from,
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < 40; i++) {
          await mouse.moveBy(const Offset(0, 1));
          await tester.pump(const Duration(milliseconds: 16));
        }
        final top = _topOf(tester);
        await mouse.up();
        await mouse.removePointer();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        return top;
      }

      final start = tester.getTopLeft(editors.first) + const Offset(1, 8);
      expect(await pull(start), 0);
      expect(text.selection.textInside(text.text), startsWith('one\n'));
      expect(await pull(tester.getCenter(editors.last)), greaterThan(15));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
  );

  for (final (name, bar) in [
    (
      'the library',
      (Widget list) => StratumScrollbar(
        customStyle: const StratumScrollbarStyle(
          visibility: StratumScrollbarVisibility.always,
        ),
        child: list,
      ),
    ),
    (
      'the app',
      (Widget list) =>
          Scrollbar(thumbVisibility: true, trackVisibility: true, child: list),
    ),
  ]) {
    testWidgets('a mouse click that slips on the scrollbar track of $name '
        'scrolls one page', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await _pumpPage(
        tester,
        DragToClose(
          child: Material(
            child: PrimaryScrollController(
              controller: controller,
              child: bar(
                ListView(
                  primary: true,
                  children: const [SizedBox(height: 6000)],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(ListView));

      final scrolled = <double>[];
      for (final slip in [0.0, 3.0, 15.0]) {
        controller.jumpTo(0);
        await tester.pump();
        await _press(tester, Offset(size.width - 4, size.height * 0.8), slip);
        scrolled.add(controller.offset);
      }

      expect(scrolled.first, greaterThan(0));
      expect(scrolled, everyElement(scrolled.first));
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }

  testWidgets('a mouse that slides on the arrow of a Windows scrollbar scrolls '
      'and leaves the page', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _pumpPage(
      tester,
      DragToClose(
        child: StratumScrollbar(
          key: _page,
          controller: controller,
          look: StratumScrollbarLook.windows,
          customStyle: const StratumScrollbarStyle(
            visibility: StratumScrollbarVisibility.always,
          ),
          child: ListView(
            controller: controller,
            children: const [SizedBox(height: 6000)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final arrow = tester.getCenter(windowsArrowPainters.last);

    final mouse = await tester.startGesture(
      arrow,
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 40; i++) {
      await mouse.moveBy(const Offset(0, 1));
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(controller.offset, greaterThan(0));
    expect(_topOf(tester), 0);
    await mouse.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a mouse click that slips after its control moved, was disabled, '
      'or left runs what one that does not slip runs', (tester) async {
    final log = <String>[];
    for (final (name, before, after) in <(String, Widget, Widget)>[
      (
        'moved',
        Column(
          children: [
            const SizedBox(height: 270),
            _box(() => log.add('open')),
            _box(() => log.add('delete')),
          ],
        ),
        Column(
          children: [
            const SizedBox(height: 210),
            _box(() => log.add('open')),
            _box(() => log.add('delete')),
          ],
        ),
      ),
      (
        'disabled',
        Center(child: _box(() => log.add('pressed'))),
        Center(child: _box(null)),
      ),
      ('left', Center(child: _box(() => log.add('pressed'))), const Center()),
    ]) {
      Future<List<String>> pressed(double slip) async {
        log.clear();
        await tester.pumpWidget(const SizedBox());
        Widget page(Widget body) =>
            DragToClose(child: SizedBox.expand(child: body));
        await _pumpPage(tester, page(before));
        await _press(
          tester,
          const Offset(400, 300),
          slip,
          whileHeld: () => _pumpPage(tester, page(after)),
        );
        expect(tester.takeException(), isNull, reason: '$name, slip $slip');
        return [...log];
      }

      final straight = await pressed(0);
      for (final slip in [3.0, 15.0]) {
        expect(await pressed(slip), straight, reason: '$name, slip $slip');
      }
    }
  });

  testWidgets('a mouse press on a control that is cancelled after a slip '
      'presses nothing', (tester) async {
    var presses = 0;
    await _pumpPage(
      tester,
      DragToClose(child: Center(child: _box(() => presses++))),
    );

    final mouse = await tester.startGesture(
      const Offset(400, 300),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(0, 3));
    await mouse.cancel();
    await tester.pumpAndSettle();

    expect(presses, 0);
  });
}
