import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

Widget _appWithHeroController() => StratumThemeApplication(
  themes: StratumThemeSet(light: fakeStratumTheme()),
  themeMode: ThemeMode.light,
  child: WidgetsApp(
    color: const Color(0xFF000000),
    navigatorObservers: [HeroController()],
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: const SizedBox.expand(),
  ),
);

double? _scrimOpacity(WidgetTester tester) {
  final fades = find.descendant(
    of: find.byType(Scrim),
    matching: find.byType(FadeTransition),
  );
  if (fades.evaluate().isEmpty) return null;
  return tester.renderObject<RenderAnimatedOpacity>(fades.first).opacity.value;
}

void main() {
  testWidgets("a sheet's scrim paints nothing on the frame its route is "
      'measured offstage', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_appWithHeroController());
    final opener = tester.element(find.byType(SizedBox));

    // Runs before the HeroController's post-frame callback puts the route
    // back onstage, so it reads what the first frame painted.
    var didRead = false;
    double? firstFrame;
    tester.binding.addPostFrameCallback((_) {
      didRead = true;
      firstFrame = _scrimOpacity(tester);
    });
    unawaited(
      showModalLayout<void>(
        opener,
        type: ModalLayoutType.bottomSheet,
        builder: (_) => const ModalLayout(body: Text('Sheet body')),
      ),
    );
    await tester.pump();

    expect(didRead, isTrue);
    expect(firstFrame ?? 0, 0);
    await tester.pumpAndSettle();
    expect(_scrimOpacity(tester), greaterThan(0));
  });
}
