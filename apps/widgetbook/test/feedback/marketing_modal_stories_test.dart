import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/marketing_modal.stories.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' show Story;

import '../support/open_catalog_path.dart';
import 'gallery_support.dart';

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

Iterable<StratumMarketingModal> _modals(WidgetTester tester) =>
    tester.widgetList<StratumMarketingModal>(
      find.byType(StratumMarketingModal, skipOffstage: false),
    );

String _graphicOf(StratumMarketingModal modal) => modal.media != null
    ? 'IMAGE_VIDEO'
    : modal.illustration != null
    ? 'ILLUSTRATION'
    : 'ICON';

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

  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumMarketingModal>(
      tester,
      StratumMarketingModalComponent,
    );

    expect(captionsOf(tester), [
      'Upgrade the plan',
      'Subscribe to a newsletter',
      'Upgrade to Premium',
    ]);
    expect(
      [
        for (final modal in _modals(tester))
          '${modal.position.name} ${_graphicOf(modal)} '
              '${modal.primaryButton?.label}',
      ],
      [
        'top IMAGE_VIDEO Get in touch',
        'start ICON Subscribe',
        'top ILLUSTRATION Upgrade now',
      ],
    );
    expect(find.bySemanticsLabel('Email'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a modal leaves at its close button or Maybe later, and Show '
      'again brings it back', (tester) async {
    await openGallery<StratumMarketingModal>(
      tester,
      StratumMarketingModalComponent,
    );
    final showAgain = find.widgetWithText(StratumButton, 'Show again');

    await press(tester, find.bySemanticsLabel('Close').first);
    expect(_modals(tester), hasLength(2));
    await press(tester, showAgain);
    expect(_modals(tester), hasLength(3));

    await press(tester, find.widgetWithText(StratumButton, 'Maybe later'));
    expect(_modals(tester), hasLength(2));
    await press(tester, showAgain);

    await press(tester, find.widgetWithText(StratumButton, 'Get in touch'));
    expect(find.text('Get in touch called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each modal keeps its Figma width in a wide window', (
    tester,
  ) async {
    await openGallery<StratumMarketingModal>(
      tester,
      StratumMarketingModalComponent,
    );

    expect(
      [
        for (final element in find.byType(ModalLayout).evaluate())
          element.size!.width,
      ],
      [400, 600, 400],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each modal fits a mobile window', (tester) async {
    await openGallery<StratumMarketingModal>(
      tester,
      StratumMarketingModalComponent,
      window: 'mobile',
    );

    final stage = tester.getRect(find.byType(ExampleGallery));
    final modals = find.byType(ModalLayout);
    expect(modals, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      final modal = tester.getRect(modals.at(i));
      expect(modal.left, greaterThanOrEqualTo(stage.left), reason: '$i');
      expect(modal.right, lessThanOrEqualTo(stage.right), reason: '$i');
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
