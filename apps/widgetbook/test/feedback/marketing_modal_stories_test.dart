import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/feedback/marketing_modal.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' show Story;

import '../support/open_catalog_path.dart';

const _toolbar = {
  'viewport': {'name': 'desktop'},
  'locale': {'name': 'en'},
};

Story _story(String name) => StratumMarketingModalComponent.stories.singleWhere(
  (story) => story.name == name,
);

Future<void> _open(WidgetTester tester, String path) => openCatalogPath(
  tester,
  path,
  toolbar: _toolbar,
  catalog: [StratumMarketingModalComponent],
);

Future<void> _openScenario(WidgetTester tester, String name) => _open(
  tester,
  _story(StoryNames.example).scenarios
      .singleWhere((scenario) => scenario.name == name)
      .path,
);

Iterable<StratumMarketingModal> _modals(WidgetTester tester) =>
    tester.widgetList<StratumMarketingModal>(
      find.byType(StratumMarketingModal, skipOffstage: false),
    );

String _graphicOf(StratumMarketingModal modal) => modal.media != null
    ? 'IMAGE_VIDEO'
    : modal.illustration != null
    ? 'ILLUSTRATION'
    : 'ICON';

/// Pumps through a route's transition; a photo that has not decoded keeps a
/// loading look moving, so the tree never settles.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Opens the modal of the scenario [name] by its button and returns it.
Future<StratumMarketingModal> _openOffer(
  WidgetTester tester,
  String name,
) async {
  await _openScenario(tester, name);
  expect(_modals(tester), isEmpty);
  await tester.tap(find.widgetWithText(StratumButton, 'Show the offer'));
  await _pumpFrames(tester);
  expect(tester.takeException(), isNull);
  return _modals(tester).single;
}

void main() {
  testWidgets('Variants draws the nine position and graphic pairs and the '
      'three styles', (tester) async {
    await _open(tester, _story(StoryNames.variants).path);

    final pairs = {
      for (final modal in _modals(tester)) (modal.position, _graphicOf(modal)),
    };
    expect(pairs, {
      for (final position in StratumMarketingModalPosition.values)
        for (final graphic in ['ICON', 'ILLUSTRATION', 'IMAGE_VIDEO'])
          (position, graphic),
    });
    final styles = {
      for (final scope in tester.widgetList<ModalLayoutScope>(
        find.byType(ModalLayoutScope, skipOffstage: false),
      ))
        scope.style,
    };
    expect(styles, ModalLayoutStyle.values.toSet());
    for (final graphic in ['ICON', 'ILLUSTRATION', 'IMAGE_VIDEO']) {
      for (final position in ['← LEFT', '→ RIGHT', '↑ TOP']) {
        expect(
          find.textContaining(
            '📍 position=$position, 🏞️ graphic=$graphic',
            skipOffstage: false,
          ),
          findsOneWidget,
        );
      }
    }
  });

  for (final call in [
    'showMarketingModal',
    'showCenterModal',
    'showFloatModal',
    'showSheetModal',
  ]) {
    testWidgets('the Playground $call button opens the modal', (tester) async {
      await _open(tester, _story(StoryNames.playground).path);
      final before = _modals(tester).length;

      await tester.tap(find.widgetWithText(StratumButton, call));
      await tester.pumpAndSettle();
      expect(_modals(tester), hasLength(before + 1));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_modals(tester), hasLength(before));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the close button of a modal opened from the Playground closes '
      'it', (tester) async {
    await _open(tester, _story(StoryNames.playground).path);
    final before = _modals(tester).length;
    await tester.tap(find.widgetWithText(StratumButton, 'showCenterModal'));
    await tester.pumpAndSettle();
    expect(_modals(tester), hasLength(before + 1));

    await tester.tap(find.bySemanticsLabel('Close').last);
    await tester.pumpAndSettle();

    expect(_modals(tester), hasLength(before));
    expect(find.textContaining('onClose'), findsWidgets);
  });

  testWidgets('the upgrade offer opens with a photo on top and one button', (
    tester,
  ) async {
    final modal = await _openOffer(tester, 'Photo app - time for an upgrade');

    expect(modal.media, isNotNull);
    expect(modal.position, StratumMarketingModalPosition.top);
    expect(modal.actionsPosition, StratumBottomActionsPosition.vertical);
    expect(modal.secondaryButton, isNull);
  });

  testWidgets('the newsletter offer opens with an email field at the start', (
    tester,
  ) async {
    final modal = await _openOffer(tester, 'News - subscribe to Stratum');

    expect(modal.icon, isNotNull);
    expect(modal.position, StratumMarketingModalPosition.start);
    expect(modal.textInput, isNotNull);
    expect(modal.primaryButton?.label, 'Subscribe');
  });

  testWidgets('the Premium offer opens with an illustration and two stacked '
      'buttons', (tester) async {
    final modal = await _openOffer(tester, 'Software - upgrade to Premium');

    expect(modal.illustration, isNotNull);
    expect(modal.position, StratumMarketingModalPosition.top);
    expect(modal.actionsPosition, StratumBottomActionsPosition.vertical);
    expect(modal.secondaryButton?.label, 'Maybe later');

    await tester.tap(find.widgetWithText(StratumButton, 'Maybe later'));
    await tester.pumpAndSettle();
    expect(_modals(tester), isEmpty);
  });

  testWidgets('the card in a page leaves the page when its close button is '
      'pressed', (tester) async {
    await _openScenario(tester, 'Store - an offer card on the home page');
    expect(_modals(tester), hasLength(1));

    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();

    expect(_modals(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
