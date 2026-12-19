import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/combobox.dart';

void main() {
  testWidgets('typing lists the matching cities, tapping one reaches the echo '
      'line, and the field node reads as a text field with its open state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/combobox', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.text(comboboxFixturePlaceholder), findsOneWidget);
    expect(find.text('$comboboxFixturePickedPrefix -'), findsOneWidget);
    final closed = tester
        .getSemantics(find.bySemanticsLabel(comboboxFixtureLabel))
        .getSemanticsData();
    expect(closed.flagsCollection.isTextField, isTrue);
    expect(closed.flagsCollection.isExpanded, Tristate.isFalse);

    await tester.enterText(find.byType(EditableText), 'be');
    await tester.pumpAndSettle();
    expect(find.text('Berlin'), findsOneWidget);
    expect(find.text('Bern'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(comboboxFixtureLabel))
          .getSemanticsData()
          .flagsCollection
          .isExpanded,
      Tristate.isTrue,
    );

    await tester.tap(find.text('Bern'));
    await tester.pumpAndSettle();
    expect(find.text('$comboboxFixturePickedPrefix Bern'), findsOneWidget);
    handle.dispose();
  });
}
