// Imports the package barrel on purpose, to prove these symbols are public.
// ignore_for_file: stratum_lint/stratum_no_own_barrel_import
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'components/common/fakes/fake_stratum_theme.dart';

/// An app's own factory, written with the public names alone.
class _AppFactory implements MediaPlaybackFactory {
  @override
  VideoPlaybackController createVideo(MediaSource source) =>
      throw UnimplementedError();

  @override
  MediaPlaybackController createAudio(MediaSource source) =>
      throw UnimplementedError();
}

void main() {
  test('an app can write a playback factory of its own from the package '
      'barrel', () {
    expect(_AppFactory(), isA<MediaPlaybackFactory>());
  });

  testWidgets('tabs reached through the package barrel draw the label of '
      'every item', (tester) async {
    await tester.pumpWidget(
      themedHost(
        StratumTabs(
          items: [for (var i = 0; i < 3; i++) StratumTabItem(label: 'Tab $i')],
          selectedIndex: 1,
        ),
      ),
    );

    expect(find.text('Tab 0'), findsOneWidget);
    expect(find.text('Tab 1'), findsOneWidget);
    expect(find.text('Tab 2'), findsOneWidget);
  });

  testWidgets('a tree view reached through the package barrel draws the '
      'label of every top-level node', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const SizedBox(
          width: 300,
          height: 300,
          child: StratumTreeView(
            nodes: [
              StratumTreeNode(id: 'docs', label: 'Documents'),
              StratumTreeNode(id: 'pics', label: 'Pictures'),
            ],
            selectedId: 'docs',
            showExpandButton: StratumTreeExpandButtonMode.always,
            rowTapAction: StratumTreeRowTapAction.toggle,
          ),
        ),
      ),
    );

    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Pictures'), findsOneWidget);
  });

  testWidgets('a breadcrumb reached through the package barrel draws the '
      'label of every item', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const StratumBreadcrumb(
          items: [
            StratumBreadcrumbItem(label: 'Home'),
            StratumBreadcrumbItem(label: 'Shop'),
            StratumBreadcrumbItem(label: 'Shoes'),
          ],
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Shoes'), findsOneWidget);
  });

  testWidgets('ReduceMotionScope is exported from the package barrel', (
    tester,
  ) async {
    expect(
      const ReduceMotionScope(reduceMotion: true, child: SizedBox()),
      isA<InheritedWidget>(),
    );
  });

  test('StratumPopoverContainer is public through the package barrel with '
      'every documented param', () {
    final controller = StratumOverlayController();
    addTearDown(controller.dispose);
    final container = StratumPopoverContainer(
      triggerLabel: 'Filters',
      popover: const StratumPopover(title: 'Narrow the list'),
      side: StratumOverlaySide.end,
      touchTrigger: StratumTouchTrigger.longPress,
      controller: controller,
      disabled: true,
      child: const SizedBox.square(dimension: 48),
    );

    expect(container.triggerLabel, 'Filters');
    expect(container.side, StratumOverlaySide.end);
    expect(container.touchTrigger, StratumTouchTrigger.longPress);
    expect(container.controller, controller);
    expect(container.disabled, isTrue);
  });
}
