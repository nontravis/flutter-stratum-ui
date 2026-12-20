// Proves, on every engine and over the real OS drop bridge, that a drop zone
// mounts with no error, that the engine's own accessibility tree reads it as
// one button named by its label and hinted by its helper line, and that the
// error line is one live region holding its text. An operating system drop
// cannot be injected from Dart, so the announcement a drop makes is proven by
// the widget test, and what a screen reader then says is the e2e leg's.
//
//   flutter test integration_test/form/drop_zone_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/drop_zone_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/drop_zone.dart';

/// The labels of every live-region node under [node].
List<String> _liveRegionLabels(SemanticsNode node) {
  final data = node.getSemanticsData();
  final labels = [if (data.flagsCollection.isLiveRegion) data.label];
  node.visitChildren((child) {
    labels.addAll(_liveRegionLabels(child));
    return true;
  });
  return labels;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('screen reader: the engine reads one button named by the label '
      'and hinted by the helper, and the error as one live region', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => binding.setSurfaceSize(null));
    final controller = await StratumThemeController.preload(
      googleFontsTimeout: Duration.zero,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/drop_zone', themeController: controller),
    );
    await binding.waitUntilFirstFrameRasterized;
    await tester.pump(const Duration(seconds: 1));

    final zone = tester.getSemantics(
      find.bySemanticsLabel(dropZoneFixtureLabel),
    );
    expect(zone.label, dropZoneFixtureLabel);
    expect(zone.hint, dropZoneFixtureHelper);
    expect(zone.getSemanticsData().flagsCollection.isButton, isTrue);
    final root = tester
        .binding
        .renderViews
        .single
        .owner!
        .semanticsOwner!
        .rootSemanticsNode!;
    expect(_liveRegionLabels(root), [dropZoneFixtureError]);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
