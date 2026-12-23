import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A [ListViewLayout] on [controller] that shows [children].
Widget listOf({
  required ScrollController controller,
  required List<Widget> children,
}) => ListViewLayout.builder(
  controller: controller,
  itemCount: children.length,
  itemBuilder: (_, index) => children[index],
);

/// A controller for a page, disposed with the test.
ScrollController pageController() {
  final page = ScrollController();
  addTearDown(page.dispose);
  return page;
}

/// A scrolling page on [page] whose first 600 px hold [inside].
Widget scrollingPage(ScrollController page, Widget inside) => listOf(
  controller: page,
  children: [
    SizedBox(height: 600, child: inside),
    const SizedBox(height: 3000),
  ],
);

/// Fails when Page Down, Page Up, Home, or End moves [page] from 100.
Future<void> expectPageStill(WidgetTester tester, ScrollController page) async {
  page.jumpTo(100);
  await tester.pumpAndSettle();
  for (final key in [
    LogicalKeyboardKey.pageDown,
    LogicalKeyboardKey.pageUp,
    LogicalKeyboardKey.home,
    LogicalKeyboardKey.end,
  ]) {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
    expect(page.offset, 100, reason: key.keyLabel);
  }
}
