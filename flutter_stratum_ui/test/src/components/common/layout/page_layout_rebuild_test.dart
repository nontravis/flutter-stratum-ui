import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

/// Counts its own builds, by [name], in [counts]; a stable key keeps the
/// same `Element` across a resize that leaves the widget tree in place.
class _Counter extends StatelessWidget {
  new(this.name, this.counts) : super(key: ValueKey(name));

  final String name;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    counts.update(name, (n) => n + 1, ifAbsent: () => 1);
    return Text(name);
  }
}

/// Sizes the test view to [size], reset after the test: a mid-test resize
/// sets `tester.view.physicalSize` again and pumps, with no second
/// `pumpWidget`, so the render surface and `MediaQuery.sizeOf` agree and no
/// slot widget is rebuilt from scratch.
void _view(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [header], [left], [mainTop], [body], and [footer] in one [PageLayout],
/// under a theme and direction only: no ambient `MediaQuery` override, since
/// the view's own size is read directly.
Widget _page({
  Widget? header,
  Widget? left,
  Widget? mainTop,
  Widget? right,
  required Widget body,
  Widget? footer,
  Widget? bottom,
  Widget? snack,
  PageLayoutController? controller,
  bool loading = false,
  bool keyboard = false,
}) {
  final page = PageLayout(
    header: header,
    left: left,
    mainTop: mainTop,
    right: right,
    body: body,
    footer: footer,
    bottom: bottom,
    snack: snack,
    controller: controller,
    loading: loading,
  );
  return StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: TextDirection.ltr,
      // The app's default Tab key in a focused scope, so Tab walks focus.
      child: keyboard
          ? Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: FocusScope(autofocus: true, child: page),
              ),
            )
          : page,
    ),
  );
}

void main() {
  group('PageLayout build counts', () {
    testWidgets('a drawer opens and closes, no slot builds '
        'again', (tester) async {
      _view(tester, const Size(390, 844));
      final counts = <String, int>{};
      final controller = PageLayoutController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
          controller: controller,
        ),
      );
      counts.clear();
      controller.openLeft();
      await tester.pumpAndSettle();
      controller.close();
      await tester.pumpAndSettle();
      // 'left' builds once when the drawer shows its content; every other
      // slot builds zero times.
      expect(counts.keys.where((key) => key != 'left'), isEmpty);
      expect(counts['left'], 1);
    });

    testWidgets('the iOS slide drawer opens and closes, no slot '
        'builds again', (tester) async {
      _view(tester, const Size(390, 844));
      final counts = <String, int>{};
      final controller = PageLayoutController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
          controller: controller,
        ),
      );
      counts.clear();
      controller.openLeft();
      await tester.pumpAndSettle();
      controller.close();
      await tester.pumpAndSettle();
      expect(counts.keys.where((key) => key != 'left'), isEmpty);
      expect(counts['left'], 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a 60-frame pane drag builds no slot', (tester) async {
      _view(tester, const Size(1300, 800));
      final counts = <String, int>{};
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
        ),
      );
      counts.clear();
      final gesture = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Resize panes').first),
      );
      for (var i = 0; i < 60; i++) {
        await gesture.moveBy(const Offset(1, 0));
        await tester.pump();
      }
      await gesture.up();
      await tester.pump();
      expect(counts, isEmpty);
    });

    testWidgets('hovering and keyboard-focusing a side divider builds no '
        'slot again', (tester) async {
      _view(tester, const Size(1300, 800));
      final counts = <String, int>{};
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          right: _Counter('right', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
          keyboard: true,
        ),
      );
      counts.clear();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      Iterable<SplitDividerState> states() => tester
          .widgetList<StratumSideDivider>(find.byType(StratumSideDivider))
          .map((divider) => divider.state);
      await mouse.addPointer(
        location: tester.getCenter(find.bySemanticsLabel('Resize panes').first),
      );
      await tester.pump();
      expect(states().any((state) => state.hovered), isTrue);
      await mouse.moveTo(const Offset(650, 400));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(states().any((state) => state.focused), isTrue);
      expect(counts, isEmpty);
    });

    testWidgets('a tablet-to-desktop resize, both above the drawer '
        'cut, builds no slot', (tester) async {
      _view(tester, const Size(1000, 800)); // tablet
      final counts = <String, int>{};
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
        ),
      );
      counts.clear();
      tester.view.physicalSize = const Size(1300, 800); // desktop
      await tester.pump();
      expect(counts, isEmpty);
    });

    testWidgets('a drawer-cut crossing remounts no center slot', (
      tester,
    ) async {
      _view(tester, const Size(390, 844)); // mobile: left is a closed
      // drawer, never built.
      final counts = <String, int>{};
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
        ),
      );
      counts.clear();
      tester.view.physicalSize = const Size(1000, 800); // tablet: left
      // becomes an inline pane in the same SplitLayout tree.
      await tester.pump();
      expect(counts.keys.where((key) => key != 'left'), isEmpty);
      expect(counts['left'], 1);
    });

    testWidgets('a drawer-cut crossing down remounts no center slot', (
      tester,
    ) async {
      _view(tester, const Size(1000, 800)); // tablet: left is an inline
      // pane, already built.
      final counts = <String, int>{};
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
        ),
      );
      counts.clear();
      tester.view.physicalSize = const Size(390, 844); // mobile: left
      // becomes a closed drawer again; a teardown builds nothing.
      await tester.pump();
      expect(counts, isEmpty);
    });

    testWidgets('a controller width set in code builds no slot', (
      tester,
    ) async {
      _view(tester, const Size(1300, 800));
      final counts = <String, int>{};
      final controller = PageLayoutController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          left: _Counter('left', counts),
          body: _Counter('body', counts),
          footer: _Counter('footer', counts),
          controller: controller,
        ),
      );
      counts.clear();
      controller.leftWidth = 300;
      await tester.pump();
      expect(counts, isEmpty);
    });

    testWidgets('toggling loading rebuilds only the loading layer', (
      tester,
    ) async {
      _view(tester, const Size(390, 844));
      final counts = <String, int>{};
      final header = _Counter('header', counts);
      final left = _Counter('left', counts);
      final body = _Counter('body', counts);
      final footer = _Counter('footer', counts);
      await tester.pumpWidget(
        _page(header: header, left: left, body: body, footer: footer),
      );
      counts.clear();
      // Same slot instances both pumps: only `loading` changes.
      await tester.pumpWidget(
        _page(
          header: header,
          left: left,
          body: body,
          footer: footer,
          loading: true,
        ),
      );
      // Not pumpAndSettle: the default spinner is indeterminate and
      // never settles while loading stays true.
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.descendant(
          of: find.byType(FadeTransition),
          matching: find.byType(SystemBarFill),
        ),
        findsOneWidget,
      );
      expect(counts, isEmpty);
    });

    testWidgets('the app wraps only body, only its listener rebuilds', (
      tester,
    ) async {
      _view(tester, const Size(390, 844));
      final counts = <String, int>{};
      final state = ValueNotifier(0);
      addTearDown(state.dispose);
      await tester.pumpWidget(
        _page(
          header: _Counter('header', counts),
          mainTop: _Counter('mainTop', counts),
          body: ValueListenableBuilder<int>(
            valueListenable: state,
            builder: (context, value, _) => _Counter('body $value', counts),
          ),
        ),
      );
      counts.clear();
      state.value = 1;
      await tester.pump();
      expect(counts, {'body 1': 1});
    });

    testWidgets('the app wraps the whole page, every slot rebuilds', (
      tester,
    ) async {
      final counts = <String, int>{};
      final state = ValueNotifier(0);
      addTearDown(state.dispose);
      _view(tester, const Size(390, 844));
      await tester.pumpWidget(
        ValueListenableBuilder<int>(
          valueListenable: state,
          builder: (context, value, _) => _page(
            header: _Counter('header', counts),
            body: _Counter('body', counts),
          ),
        ),
      );
      counts.clear();
      state.value = 1;
      await tester.pump();
      // The app's own choice of scope: both slots it rebuilds build
      // again, since it passed a new widget for each.
      expect(counts, {'header': 1, 'body': 1});
    });

    testWidgets(
      "changing bottom's height builds no slot the app passed again",
      (tester) async {
        _view(tester, const Size(390, 844));
        final counts = <String, int>{};
        final header = _Counter('header', counts);
        final body = _Counter('body', counts);
        final footer = _Counter('footer', counts);
        Widget page(double height) => _page(
          header: header,
          body: body,
          footer: footer,
          bottom: SizedBox(height: height),
        );
        await tester.pumpWidget(page(72));
        await tester.pumpAndSettle();
        counts.clear();
        await tester.pumpWidget(page(120));
        await tester.pumpAndSettle();
        expect(counts, isEmpty);
      },
    );

    testWidgets('the snack slot the app passed is not built again when '
        'bottom shows and hides', (tester) async {
      _view(tester, const Size(390, 844));
      const snack = SizedBox(key: Key('snack'), width: 100, height: 48);
      Widget page({Widget? bottom}) =>
          _page(body: const Text('body'), snack: snack, bottom: bottom);
      Material slotBox() => tester.widget<Material>(
        find
            .ancestor(
              of: find.byKey(const Key('snack')),
              matching: find.byType(Material),
            )
            .first,
      );
      double snackBottom() =>
          tester.getRect(find.byKey(const Key('snack'))).bottom;

      await tester.pumpWidget(page());
      await tester.pumpAndSettle();
      final resting = snackBottom();

      await tester.pumpWidget(page(bottom: const SizedBox(height: 72)));
      final beforeShow = slotBox();
      await tester.pumpAndSettle();
      expect(snackBottom(), lessThan(resting));
      expect(identical(slotBox(), beforeShow), isTrue);

      await tester.pumpWidget(page());
      final beforeHide = slotBox();
      await tester.pumpAndSettle();
      expect(snackBottom(), resting);
      expect(identical(slotBox(), beforeHide), isTrue);
    });
  });
}
