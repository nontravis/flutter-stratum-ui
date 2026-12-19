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

void main() {
  for (final (mode, set) in [
    (ThemeMode.light, defaultThemeSet.light),
    (ThemeMode.dark, defaultThemeSet.dark!),
  ]) {
    for (final type in ModalLayoutType.values) {
      testWidgets('a plain $type keeps the default background fill in '
          '${mode.name}', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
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
              themeMode: mode,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: child!,
              ),
            ),
            home: const SizedBox.expand(),
          ),
        );
        final opener = tester.element(find.byType(SizedBox));
        unawaited(
          showModalLayout<void>(
            opener,
            type: type,
            builder: (_) => const ModalLayout(body: Text('Body')),
          ),
        );
        await tester.pumpAndSettle();

        final theme = StratumTheme.of(tester.element(find.byType(ModalLayout)));
        final surfaces = tester
            .widgetList<AnimatedStyledBox>(
              find.descendant(
                of: find.byType(ModalLayout),
                matching: find.byType(AnimatedStyledBox),
              ),
            )
            .where((box) => box.style?.dropShadow == theme.shadow.level4);
        expect(surfaces, isNotEmpty);
        expect(
          surfaces.first.style!.backgroundColor,
          set.color.background.defaults.normal,
        );
      });
    }
  }
}
