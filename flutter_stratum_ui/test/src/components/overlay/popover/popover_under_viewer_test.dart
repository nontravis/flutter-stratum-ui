import 'dart:async';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const _triggerKey = Key('trigger');
const _slotKey = Key('slot');
const _outside = Offset(20, 20);
const _viewerCenter = Offset(400, 300);
const _actionLabels = ['One', 'Two', 'Three'];

PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
    PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    );

/// A popover whose picture slot opens the viewer, under the default themes in
/// an 800 x 600 view; [nested] puts it inside a second navigator, and [sibling]
/// adds a second popover to the same page.
Future<void> _pumpHost(
  WidgetTester tester,
  StratumOverlayController controller, {
  required bool nested,
  StratumOverlayController? sibling,
}) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final picture = ReadyPicture(await pictureOf(tester));
  final container = Center(
    child: StratumPopoverContainer(
      triggerLabel: 'Filters',
      controller: controller,
      popover: StratumPopover(
        title: 'Narrow the list',
        image: Builder(
          builder: (context) => StratumInkWell(
            key: _slotKey,
            onTap: () => unawaited(
              showMediaViewer(
                context,
                items: [MediaViewerItem.image(picture)],
                actions: [
                  for (final label in _actionLabels)
                    MediaViewerAction(
                      icon: Icons.star,
                      label: label,
                      onPressed: (_) {},
                    ),
                ],
              ),
            ),
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      ),
      child: const Focus(
        key: _triggerKey,
        child: ColoredBox(
          color: Color(0xFF808080),
          child: SizedBox.square(dimension: 48),
        ),
      ),
    ),
  );
  final page = sibling == null
      ? container
      : Stack(
          children: [
            container,
            Align(
              alignment: Alignment.topLeft,
              child: StratumPopoverContainer(
                triggerLabel: 'Sort',
                controller: sibling,
                popover: const StratumPopover(title: 'Order the list'),
                child: const SizedBox.square(dimension: 48),
              ),
            ),
          ],
        );
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => _route<T>(settings, builder),
      home: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: nested
            ? Navigator(
                onGenerateRoute: (settings) =>
                    _route<void>(settings, (_) => page),
              )
            : page,
      ),
    ),
  );
}

Future<void> _openPopover(WidgetTester tester) async {
  await tester.tap(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
}

Future<void> _openViewer(WidgetTester tester) async {
  await _openPopover(tester);
  await tester.tap(find.byKey(_slotKey));
  await tester.pumpAndSettle();
  expect(find.byType(MediaViewer), findsOneWidget);
}

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

void main() {
  late StratumOverlayController controller;

  setUp(() => controller = StratumOverlayController());
  tearDown(() => controller.dispose());

  for (final nested in [false, true]) {
    final where = nested ? 'a nested navigator' : 'the root navigator';

    testWidgets('a press in the viewer leaves the popover of $where open', (
      tester,
    ) async {
      await _pumpHost(tester, controller, nested: nested);
      await _openViewer(tester);

      await tester.tapAt(_viewerCenter);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('Escape closes the viewer alone over the popover of $where', (
      tester,
    ) async {
      await _pumpHost(tester, controller, nested: nested);
      await _openViewer(tester);

      await _escape(tester);

      expect(find.byType(MediaViewer), findsNothing);
      expect(controller.isOpen, isTrue);

      await _escape(tester);

      expect(controller.isOpen, isFalse);
    });
  }

  testWidgets("opening the viewer's More menu leaves the popover below open", (
    tester,
  ) async {
    await _pumpHost(tester, controller, nested: false);
    await _openViewer(tester);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is StratumIconButton && widget.semanticLabel == 'More',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(_actionLabels.last), findsOneWidget);
    expect(controller.isOpen, isTrue);
  });

  testWidgets('a popover opened on the covered page closes the one below', (
    tester,
  ) async {
    final sibling = StratumOverlayController();
    addTearDown(sibling.dispose);
    await _pumpHost(tester, controller, nested: false, sibling: sibling);
    await _openPopover(tester);
    Navigator.of(
      tester.element(find.byKey(_triggerKey)),
    ).push(_route<void>(const RouteSettings(), (_) => const SizedBox.expand()));
    await tester.pumpAndSettle();

    sibling.open();
    await tester.pumpAndSettle();

    expect(controller.isOpen, isFalse);
    expect(sibling.isOpen, isTrue);
  });

  testWidgets('an outside press closes the popover once the viewer is gone', (
    tester,
  ) async {
    await _pumpHost(tester, controller, nested: true);
    await _openViewer(tester);
    await _escape(tester);

    await tester.tapAt(_outside);
    await tester.pumpAndSettle();

    expect(controller.isOpen, isFalse);
  });
}
