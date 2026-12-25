// Proves, on every engine, that a media preview opens the viewer on the root
// navigator above a nested one and gives back what it took: the preview's focus,
// the open rich tooltip it sits in, and the open popover it sits in. The modal
// name the viewer reads is the viewer's own leg to prove.
//
//   flutter test integration_test/display/media_preview_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/media_preview_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/display/media_preview.dart';

import '../common/support/physical_key.dart';

/// More Tab presses than the page has stops, so a preview with none shows.
const _tabs = 6;

Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: MediaPreviewFixture()),
);

/// Settles, so the picture has decoded and the preview takes a press.
Future<void> _pumpFixture(WidgetTester tester) async {
  final controller = await StratumThemeController.preload();
  addTearDown(controller.dispose);
  await tester.pumpWidget(_app(controller));
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendPhysicalKeyEvent(key);
  await tester.pumpAndSettle();
}

Finder _previewIn(Type overlay) => find.descendant(
  of: find.byType(overlay),
  matching: find.byType(StratumMediaPreview),
);

Rect _rectOf(Finder finder) {
  final box = finder.evaluate().single.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Whether the primary focus sits on [finder], not on a scope around it,
/// which its larger rect tells apart.
bool _hasFocusOn(Finder finder) {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null) return false;
  final target = _rectOf(finder).inflate(1);
  return target.contains(focus.rect.topLeft) &&
      target.contains(focus.rect.bottomRight);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Enter on a preview opens the viewer, and Escape gives the '
      'preview its focus back', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    final preview = find.byType(StratumMediaPreview);
    final button = find.bySemanticsLabel(
      'Open picture, $mediaPreviewFixtureName',
    );
    expect(button, findsOneWidget);
    for (var press = 0; press < _tabs && !_hasFocusOn(preview); press++) {
      await _press(tester, LogicalKeyboardKey.tab);
    }
    expect(_hasFocusOn(preview), isTrue, reason: 'Tab never reached it');
    expect(tester.getSemantics(button), isSemantics(isFocused: true));

    await _press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(MediaViewer), findsOneWidget);
    await _press(tester, LogicalKeyboardKey.escape);

    expect(find.byType(MediaViewer), findsNothing);
    expect(_hasFocusOn(preview), isTrue);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Escape over an open tooltip closes the viewer alone', (
    tester,
  ) async {
    await _pumpFixture(tester);
    await tester.longPress(find.text(mediaPreviewFixtureHintLabel));
    await tester.pumpAndSettle();
    await tester.tap(_previewIn(StratumRichTooltip));
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(MediaViewer), findsNothing);
    expect(find.text(mediaPreviewFixtureHintTitle), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.escape);
    expect(find.text(mediaPreviewFixtureHintTitle), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a press in the viewer leaves the popover of a nested navigator '
      'open', (tester) async {
    await _pumpFixture(tester);
    await tester.tap(find.text(mediaPreviewFixturePanelLabel));
    await tester.pumpAndSettle();
    await tester.tap(_previewIn(StratumPopover));
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(MediaViewer)));
    await tester.pumpAndSettle();
    await _press(tester, LogicalKeyboardKey.escape);

    expect(find.byType(MediaViewer), findsNothing);
    expect(find.text(mediaPreviewFixturePanelTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
