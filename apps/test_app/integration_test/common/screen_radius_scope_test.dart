// Proves the screen-radius cases that need the real OS,
// through the public surface a device round drives (`StratumThemeApplication`
// plus `context.deviceWindow.radius`), gated by the platform and probe
// behavior the run observes, never by device name:
//
// - Unmocked, on the real OS this run's own `dart:io` reports: Android
//   API 31+ reads Flutter's own filled value, Windows, Linux, and web
//   read null, and the real native probe on a real iPhone
//   or Mac, gated on the real OS major version this run reads from
//   `Platform.operatingSystemVersion`: non-null on iOS 26+ and macOS 27+,
//   null on iOS 25 or earlier and macOS 26 or earlier. On an iOS device
//   with a home indicator, whose screen is always round, every corner is
//   over 0. A native-probe regression that always answers null, or 0 on a
//   round screen, fails this test; no widget test drives the real plugin.
//
// The mocked consequence of each probe answer is a widget test:
// `test/src/components/common/responsive/screen_radius_scope_test.dart` and
// `test/src/themes/theme_application_test.dart`.
//
//   flutter test integration_test/common/screen_radius_scope_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/common/screen_radius_scope_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/os_major_version.dart';

/// Whether this run's own platform subscribes to the probe at all
/// (`_darwin` in `screen_radius_scope.dart`): the gate this file reads at
/// runtime instead of a device name.
bool get _subscribesToProbe =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

/// Whether the screen is known to be round: every iOS device that has a home
/// indicator has round screen corners, and one with a home button has neither.
bool _hasRoundScreen(WidgetTester tester) =>
    defaultTargetPlatform == TargetPlatform.iOS &&
    tester.view.viewPadding.bottom > 0;

/// Whether each corner of [radius] is over 0.
bool _isRoundAtEveryCorner(BorderRadius? radius) =>
    radius != null &&
    [
      radius.topLeft,
      radius.topRight,
      radius.bottomLeft,
      radius.bottomRight,
    ].every((corner) => corner.x > 0);

/// The longest the probe may take to answer: it reports once the window has
/// laid out, which `pumpAndSettle` does not wait for.
const _probeTimeout = Duration(seconds: 5);
const _probePollInterval = Duration(milliseconds: 100);

/// A minimal app wrapper the device round's own boot path also builds:
/// one `StratumThemeApplication` over a radius reader, sharing
/// [controller] across every pump so the preloaded theme loads once.
Widget _radiusApp(
  StratumThemeController controller,
  void Function(BorderRadius?) onRadius,
) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Builder(
    builder: (context) {
      onRadius(context.deviceWindow.radius);
      return const SizedBox();
    },
  ),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a Flutter-filled radius (Android API 31+) is never '
      'overridden, and Windows/Linux/web/API-30 Android read null with no '
      "probe mocked", (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    const flutterValue = BorderRadius.all(Radius.circular(28));
    BorderRadius? radius = BorderRadius.zero;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(displayCornerRadii: flutterValue),
        child: _radiusApp(controller, (r) => radius = r),
      ),
    );
    await tester.pumpAndSettle();

    expect(radius, flutterValue);

    BorderRadius? noFlutterValue = BorderRadius.zero;
    await tester.pumpWidget(_radiusApp(controller, (r) => noFlutterValue = r));
    await tester.pumpAndSettle();

    if (!_subscribesToProbe) {
      expect(
        noFlutterValue,
        isNull,
        reason:
            'with no Flutter-filled radius and no probe subscription, '
            'the window reports no corner radii at all',
      );
    }
  });

  testWidgets('on the real OS this run reports, unmocked, '
      'radius is non-null on iOS 26+ and macOS 27+, over 0 on a round iOS '
      'screen, and null on an older iOS or macOS, Android, Windows, Linux, '
      'and web', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    BorderRadius? radius = BorderRadius.zero;
    await tester.pumpWidget(_radiusApp(controller, (r) => radius = r));
    await tester.pumpAndSettle();

    if (!_subscribesToProbe) {
      expect(
        radius,
        isNull,
        reason:
            'Android, Windows, Linux, and web read no corner radii '
            'with no plugin subscribed and nothing filling '
            'displayCornerRadii',
      );
      return;
    }
    final cutoff = defaultTargetPlatform == TargetPlatform.iOS ? 26 : 27;
    final major = realOSMajorVersion;
    final expectNonNull = major != null && major >= cutoff;
    final expectRound = expectNonNull && _hasRoundScreen(tester);
    bool hasAnswer() =>
        expectRound ? _isRoundAtEveryCorner(radius) : radius != null;
    if (expectNonNull) {
      for (
        var waited = Duration.zero;
        waited < _probeTimeout && !hasAnswer();
        waited += _probePollInterval
      ) {
        await tester.pump(_probePollInterval);
      }
    }
    expect(
      radius,
      expectNonNull ? isNotNull : isNull,
      reason: expectNonNull
          ? 'the real native probe on $defaultTargetPlatform $major '
                'should answer with the real screen corners, not stay '
                'unreadable'
          : 'an older $defaultTargetPlatform than $cutoff has no probe '
                'to answer, so the radius stays unreadable, null',
    );
    if (expectRound) {
      expect(
        _isRoundAtEveryCorner(radius),
        isTrue,
        reason:
            'a device with a home indicator has round screen corners, but '
            'the probe answered $radius',
      );
    }
  });
}
