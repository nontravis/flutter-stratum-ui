import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stratum_ui_widgetbook/feedback/alert_modal.stories.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:widgetbook/widgetbook.dart' show Story;

import '../render/knob_driver.dart';
import '../support/open_catalog_path.dart';

const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'en'},
};

/// The close button a modal layout draws, by its place in the focus order.
final _close = find.byWidgetPredicate(
  (widget) =>
      widget is FocusTraversalOrder &&
      widget.order is NumericFocusOrder &&
      (widget.order as NumericFocusOrder).order == 5,
);

Story _story(String name) => StratumAlertModalComponent.stories.singleWhere(
  (story) => story.name == name,
);

Future<void> _open(
  WidgetTester tester,
  String path, {
  Map<String, Map<String, String>> toolbar = _toolbar,
}) => openCatalogPath(
  tester,
  path,
  toolbar: toolbar,
  catalog: [StratumAlertModalComponent],
);

/// Fails unless each modal-type alert on the page draws a close button within
/// its card, and each sheet-type one draws none, as its route would.
void _expectCloseOnCard(WidgetTester tester) {
  var checked = 0;
  for (final alert in find.byType(StratumAlertModal).evaluate()) {
    final inAlert = find.byElementPredicate((element) => element == alert);
    final layout = find.descendant(
      of: inAlert,
      matching: find.byType(ModalLayout),
    );
    final close = find.descendant(of: layout, matching: _close);
    if (ModalLayoutScope.maybeOf(alert)?.style != ModalLayoutStyle.modal) {
      expect(close, findsNothing);
      continue;
    }
    expect(close, findsOneWidget);
    final card = tester.getRect(
      find.descendant(
        of: layout,
        matching: find.byKey(const ValueKey('alertBody')),
      ),
    );
    // The button's tap target may reach past the card, so compare the layout
    // that places it: wider than the card, it draws the button off it.
    final placed = tester.getRect(layout);
    expect(placed.left, closeTo(card.left, 1), reason: '$card');
    expect(placed.right, closeTo(card.right, 1), reason: '$card');
    checked++;
  }
  expect(checked, greaterThan(0));
}

/// Fails unless the phone stage of type [stage] shows each card whole across,
/// in its middle.
void _expectCardsCentered(WidgetTester tester, Type stage) {
  final shown = tester.getRect(find.byType(stage));
  final cards = find.byType(ModalLayout, skipOffstage: false);
  expect(cards, findsWidgets);
  for (final element in cards.evaluate()) {
    final box = element.renderObject! as RenderBox;
    final card = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    expect(card.left, greaterThanOrEqualTo(shown.left - 0.01));
    expect(card.right, lessThanOrEqualTo(shown.right + 0.01));
    // A sheet's 380 px cell starts at the edge of the 390 px stage.
    expect(card.center.dx, closeTo(shown.center.dx, 6));
  }
}

void main() {
  testWidgets('each Variants card shows whole in the middle of a phone stage', (
    tester,
  ) async {
    await _open(tester, _story(StoryNames.variants).path);
    _expectCardsCentered(tester, VariantsGrid);
  });

  testWidgets('each Example card shows whole in the middle of a phone stage', (
    tester,
  ) async {
    await _open(tester, _story(StoryNames.example).scenarios.single.path);
    _expectCardsCentered(tester, ExampleGallery);
  });

  testWidgets('the Delete preset draws a destructive button', (tester) async {
    await _open(tester, _story(StoryNames.playground).path);

    final delete = tester.widget<StratumButton>(
      find.widgetWithText(StratumButton, 'Delete'),
    );

    expect(delete.style, StratumButtonStyle.destructive);
  });

  testWidgets('each Variants close button sits on its card', (tester) async {
    await _open(tester, _story(StoryNames.variants).path);
    _expectCloseOnCard(tester);
  });

  testWidgets('each Example close button sits on its card', (tester) async {
    await _open(tester, _story(StoryNames.example).scenarios.single.path);
    _expectCloseOnCard(tester);
  });

  testWidgets('the Accessibility scenarios draw the close button', (
    tester,
  ) async {
    final scenario = _story(StoryNames.accessibility).scenarios.singleWhere(
      (scenario) => scenario.name == StoryNames.keyboardAndFocus,
    );
    await _open(tester, scenario.path);
    _expectCloseOnCard(tester);
  });

  for (final scale in ['1.00', '2.00']) {
    testWidgets('the show buttons stay clear of a tall alert at $scale text', (
      tester,
    ) async {
      final story = _story(StoryNames.playground);
      await _open(
        tester,
        story.path,
        toolbar: {
          ..._toolbar,
          'text-scale': {'factor': scale},
        },
      );
      for (final (knob, preset) in [
        ('illustration', 'slot'),
        ('tertiaryButton', 'View details'),
        ('title', 'Long'),
      ]) {
        final arg = story.args.safeList.singleWhere((a) => a.name == knob);
        final value = knobValues(arg)
            .singleWhere((value) => '$value'.split('.').last == preset);
        await pickArg(tester, arg, value);
      }
      await tester.pumpAndSettle();

      final layout = tester.getRect(find.byType(ModalLayout));
      for (final call in [
        'showAlertModal',
        'showCenterModal',
        'showFloatModal',
        'showSheetModal',
      ]) {
        final button = tester.getRect(find.widgetWithText(StratumButton, call));
        expect(button.overlaps(layout), isFalse, reason: '$call $button');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a watch stage at 2.00 text still shows the alert', (
    tester,
  ) async {
    await _open(
      tester,
      _story(StoryNames.playground).path,
      toolbar: {
        ..._toolbar,
        'viewport': {'name': 'watch'},
        'text-scale': {'factor': '2.00'},
      },
    );
    final layout = find.byType(ModalLayout, skipOffstage: false);
    await tester.ensureVisible(layout);
    await tester.pumpAndSettle();

    final preview = tester.getRect(layout);
    expect(preview.height, greaterThanOrEqualTo(100));
    final buttons = find.byType(StratumButton, skipOffstage: false);
    final calls = buttons.evaluate().where(
      (element) => (element.widget as StratumButton).label.startsWith('show'),
    );
    expect(calls, hasLength(4));
    for (final call in calls) {
      final box = call.renderObject! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      expect(rect.overlaps(preview), isFalse, reason: '$rect $preview');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the show buttons start at the right in right to left', (
    tester,
  ) async {
    await _open(
      tester,
      _story(StoryNames.playground).path,
      toolbar: {
        ..._toolbar,
        'right-to-left': {'enabled': 'true'},
      },
    );
    final first = find.widgetWithText(StratumButton, 'showAlertModal');
    final stage = tester.getRect(
      find.ancestor(of: first, matching: find.byType(Navigator)).first,
    );
    // The band's padding, plus the small button's tap target padding.
    expect(stage.right - tester.getRect(first).right, lessThan(16));
  });
}
