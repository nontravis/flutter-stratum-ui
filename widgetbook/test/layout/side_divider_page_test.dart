import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/side_divider.stories.dart'
    as side_divider;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

final _page = '${CatalogSection.layout.label}/SideDivider';
final _playground = '$_page/Playground';

/// The one-page catalog every story of this test opens in.
final _catalog = [side_divider.StratumSideDividerComponent];

/// The device id `flutter_test` gives a mouse pointer.
const _mouseDevice = 1;

/// The painted pills of the divider on screen: one `ContainerLayout` each.
Finder get _pills => find.descendant(
  of: find.byType(StratumSideDivider),
  matching: find.byType(ContainerLayout),
);

void main() {
  test('the Playground has one knob per constructor param, in order', () {
    expect(
      [for (final arg in side_divider.$Playground.args.list) arg?.name],
      ['handle', 'state', 'customStyle'],
    );
  });

  testWidgets('switching the handle to topBottom paints two pills', (
    tester,
  ) async {
    await openStory<StratumSideDivider>(tester, _playground, catalog: _catalog);
    expect(_pills, findsOneWidget);

    await openStory<StratumSideDivider>(
      tester,
      _playground,
      catalog: _catalog,
      knobs: {'handle': 'topBottom'},
    );
    expect(_pills, findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the state knob pins the state the divider draws', (
    tester,
  ) async {
    await openStory<StratumSideDivider>(
      tester,
      _playground,
      catalog: _catalog,
      knobs: {'state': 'Focused'},
    );

    expect(
      tester.widget<StratumSideDivider>(find.byType(StratumSideDivider)).state,
      const SplitDividerState(focused: true),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground seam is as wide as the Figma divider', (
    tester,
  ) async {
    await openStory<StratumSideDivider>(
      tester,
      _playground,
      catalog: _catalog,
      toolbar: const {
        'viewport': {'name': 'desktop'},
      },
    );
    final split = tester.widget<SplitLayout>(find.byType(SplitLayout));
    expect(split.dividerThickness, 5);
    expect(StratumSideDivider.thickness, 5);
  });

  testWidgets('a drag on the seam moves it and paints the divider PRESSED', (
    tester,
  ) async {
    await openStory<StratumSideDivider>(
      tester,
      _playground,
      catalog: _catalog,
      toolbar: const {
        'viewport': {'name': 'desktop'},
      },
    );
    final sidePane = find.byWidgetPredicate(
      (widget) => widget is StratumSlot && widget.name == 'side pane',
    );
    double paneWidth() => tester.getSize(sidePane).width;
    StratumSideDivider divider() =>
        tester.widget<StratumSideDivider>(find.byType(StratumSideDivider));
    final before = paneWidth();
    expect(divider().state.dragging, isFalse);

    final drag = await tester.startGesture(
      tester.getCenter(find.byType(StratumSideDivider)),
    );
    await drag.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(divider().state.dragging, isTrue);
    expect(paneWidth(), greaterThan(before));

    await drag.up();
    await tester.pump();
    expect(divider().state.dragging, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Variants story draws every handle in each of its states', (
    tester,
  ) async {
    await openStory<StratumSideDivider>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );
    // Three states for the three always-shown handles, four for the two
    // that hide their pills.
    expect(find.byType(StratumSideDivider), findsNWidgets(3 * 3 + 4 * 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('every story of the page opens without an error', (tester) async {
    for (final story in [
      StoryNames.playground,
      StoryNames.variants,
      StoryNames.accessibility,
      StoryNames.example,
    ]) {
      await openStory<Directionality>(
        tester,
        '$_page/$story',
        catalog: _catalog,
        toolbar: const {
          'viewport': {'name': 'desktop'},
        },
      );
      expect(tester.takeException(), isNull, reason: story);
    }
  });

  // The catalog opens on its mobile window; no viewport is set here, so the
  // seam must have room to move at that width.
  testWidgets('a drag on the seam of each Example scenario moves it', (
    tester,
  ) async {
    for (final scenario in const [
      'Email - folder list beside the inbox',
      'Admin console - filters beside the order table',
      'Travel - itinerary beside the map',
    ]) {
      await openScenario<StratumSideDivider>(
        tester,
        '$_page/Example',
        scenario,
        catalog: _catalog,
        toolbar: const {
          'locale': {'name': 'th'},
        },
      );
      final seam = find.byType(StratumSideDivider);
      final before = tester.getCenter(seam).dx;

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(seam));
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
          _mouseDevice,
        ),
        SystemMouseCursors.resizeColumn,
        reason: scenario,
      );

      await mouse.down(tester.getCenter(seam));
      await mouse.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(
        tester.getCenter(seam).dx,
        greaterThan(before),
        reason: '$scenario right',
      );
      await mouse.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(
        tester.getCenter(seam).dx,
        lessThan(before),
        reason: '$scenario left',
      );
      await mouse.up();
      await mouse.removePointer();
      await tester.pump();
      expect(tester.takeException(), isNull, reason: scenario);
    }
  });

  testWidgets('Tab reaches the divider of the Keyboard and focus scenario', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumSideDivider>(
      tester,
      side_divider.StratumSideDividerComponent,
      StoryNames.keyboardAndFocus,
    );
    final seam = find.byType(StratumSideDivider).first;
    bool focused() => tester.widget<StratumSideDivider>(seam).state.focused;
    final before = tester.getCenter(seam).dx;
    expect(focused(), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(tester.getCenter(seam).dx, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('every seam of the Variants story is as wide as the divider', (
    tester,
  ) async {
    await openStory<StratumSideDivider>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );
    for (final element in find.byType(StratumSideDivider).evaluate()) {
      expect(element.size!.width, StratumSideDivider.thickness);
    }
  });

  testWidgets('each Example scenario draws a side divider in its page', (
    tester,
  ) async {
    for (final scenario in const [
      'Email - folder list beside the inbox',
      'Admin console - filters beside the order table',
      'Travel - itinerary beside the map',
    ]) {
      await openScenario<StratumSideDivider>(
        tester,
        '$_page/Example',
        scenario,
        catalog: _catalog,
        toolbar: const {
          'locale': {'name': 'th'},
          'viewport': {'name': 'desktop'},
        },
      );
      expect(find.byType(PageLayout), findsWidgets, reason: scenario);
      expect(tester.takeException(), isNull, reason: scenario);
    }
  });
}
