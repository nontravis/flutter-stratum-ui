import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

/// The rect of the open sheet's surface, the box that draws its shadow.
Rect _surface(WidgetTester tester) {
  final theme = StratumTheme.of(tester.element(find.byType(ModalLayout)));
  final box = find
      .descendant(
        of: find.byType(ModalLayout),
        matching: find.byType(AnimatedStyledBox),
      )
      .evaluate()
      .map((element) => element.widget as AnimatedStyledBox)
      .firstWhere((box) => box.style?.dropShadow == theme.shadow.level4);
  return tester.getRect(find.byWidget(box));
}

Future<void> _open(
  WidgetTester tester,
  double width,
  ModalLayoutType type,
) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Directionality(textDirection: TextDirection.ltr, child: child!),
      ),
      home: const SizedBox.expand(),
    ),
  );
  unawaited(
    showModalLayout<void>(
      tester.element(find.byType(SizedBox)),
      type: type,
      builder: (_) => const ModalLayout(body: Text('Body')),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a bottom sheet on a 500 wide phone window is 400 wide and '
      'centred', (tester) async {
    await _open(tester, 500, ModalLayoutType.bottomSheet);

    final surface = _surface(tester);

    expect(surface.width, 400);
    expect(surface.center.dx, 250);
  });

  testWidgets('a bottom sheet on a 390 wide window spans it', (tester) async {
    await _open(tester, 390, ModalLayoutType.bottomSheet);

    expect(_surface(tester).width, 390);
  });

  testWidgets('a floating sheet on a 500 wide window is 400 wide with its '
      'margin, centred', (tester) async {
    await _open(tester, 500, ModalLayoutType.floating);

    final surface = _surface(tester);

    expect(surface.width, 400);
    expect(surface.center.dx, 250);
  });

  testWidgets('a floating sheet on a 390 wide window spans it, margin '
      'included', (tester) async {
    await _open(tester, 390, ModalLayoutType.floating);

    expect(_surface(tester).width, 390);
  });
}
