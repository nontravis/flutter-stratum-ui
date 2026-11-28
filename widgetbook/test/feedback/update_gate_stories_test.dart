import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/feedback/update_gate.stories.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/slot_preset.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.feedback.label}/Update gate';

void main() {
  test('the Update gate Playground has one knob per '
      'constructor param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['checker', 'builder', 'child'],
    );
  });

  test('a widget without size or disabled shows neither '
      'knob', () {
    final names = [for (final arg in $Playground.args.list) arg?.name];

    expect(names, isNot(contains('size')));
    expect(names, isNot(contains('disabled')));
  });

  test('the checker, builder, and child take their kit '
      'knobs', () {
    final checker = $Playground.args.checkerArg;

    expect(checker, isA<RequiredPresetArg<UpdateChecker>>());
    expect(
      [
        for (final p in (checker as RequiredPresetArg<UpdateChecker>).values)
          p.name,
      ],
      [for (final status in UpdateStatus.values) status.name],
    );
    expect(
      $Playground.args.builderArg,
      isA<RequiredPresetArg<UpdateGateBuilder>>(),
    );
    expect($Playground.args.childArg, isA<EnumArg<SlotPreset>>());
  });

  test('the Update gate docs open in the standard block order', () {
    final blocks = StratumUpdateGateComponent.docsBuilder!([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DartCommentDocBlock,
      UsageDocBlock,
      AccessibilityNotesDocBlock,
      ArgsDocBlock,
    ]);
    expect((blocks[1] as FigmaLinkDocBlock).figma, isNull);
  });

  testWidgets('the update gate\'s screens '
      'stand in as slots: required paints the force update screen slot', (
    tester,
  ) async {
    await openStory<StratumUpdateGate>(
      tester,
      '$_page/Playground',
      knobs: {'checker': 'required'},
    );

    expect(find.text('❖ force update screen'), findsOneWidget);
    expect(find.text('❖ app'), findsNothing);
  });

  testWidgets('the update gate\'s screens '
      'stand in as slots: maintenance paints the maintenance screen slot', (
    tester,
  ) async {
    await openStory<StratumUpdateGate>(
      tester,
      '$_page/Playground',
      knobs: {'checker': 'maintenance'},
    );

    expect(find.text('❖ maintenance screen'), findsOneWidget);
  });

  testWidgets('the update gate\'s screens '
      'stand in as slots: available paints the update dialog slot above the '
      'app slot', (tester) async {
    await openStory<StratumUpdateGate>(
      tester,
      '$_page/Playground',
      knobs: {'checker': 'available'},
    );

    final dialogRoute = ModalRoute.of(
      tester.element(find.text('❖ update dialog')),
    );
    final appRoute = ModalRoute.of(tester.element(find.text('❖ app')));
    expect(dialogRoute, isNotNull);
    expect(appRoute, isNotNull);
    expect(dialogRoute, isNot(same(appRoute)));
    expect(dialogRoute!.isCurrent, isTrue);
    expect(appRoute!.isCurrent, isFalse);
  });

  testWidgets('the available dialog follows '
      'dark mode and right-to-left', (tester) async {
    await openStory<StratumUpdateGate>(
      tester,
      '$_page/Playground',
      knobs: {'checker': 'available'},
      toolbar: {
        'theme': {'name': 'default · Dark'},
        'right-to-left': {'enabled': 'true'},
        'viewport': {'name': 'desktop'},
      },
    );

    final dialog = tester.element(find.text('❖ update dialog'));
    expect(Directionality.of(dialog), TextDirection.rtl);
    expect(StratumThemeApplication.of(dialog).themeMode, ThemeMode.dark);
  });

  testWidgets('the Update gate Variants show one frame per '
      'status', (tester) async {
    await openStory<StratumUpdateGate>(tester, '$_page/Variants');
    await tester.pumpAndSettle();

    for (final status in UpdateStatus.values) {
      expect(find.text(status.name), findsOneWidget, reason: status.name);
    }
    expect(find.byType(StratumUpdateGate), findsNWidgets(4));
    expect(find.text('❖ force update screen'), findsOneWidget);
    expect(find.text('❖ maintenance screen'), findsOneWidget);
    expect(find.text('❖ update dialog'), findsOneWidget);
  });

  test('the Update gate page sits under Feedback', () {
    expect(StratumUpdateGateComponent.path, CatalogSection.feedback.label);
    expect(components, contains(StratumUpdateGateComponent));
  });

  const exampleScenes = {
    'Banking: security update required before sign-in': (
      'ต้องอัปเดตความปลอดภัยก่อนเข้าสู่ระบบ',
      'ธนาคารใจดี',
    ),
    'Ride hailing: service paused for maintenance': (
      'ระบบเรียกรถพักปรับปรุง',
      'รับที่ สยามสแควร์ ซอย 3',
    ),
    'Food delivery: new version offered on launch': (
      'มีเวอร์ชันใหม่ให้ใช้งาน',
      'ร้านอาหารใกล้คุณ',
    ),
  };

  testWidgets('each Example scenario draws its own scene in '
      'Thai', (tester) async {
    for (final MapEntry(key: name, value: (text, context))
        in exampleScenes.entries) {
      await openScenario<StratumUpdateGate>(
        tester,
        '$_page/Example',
        name,
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
      );

      expect(find.text(text), findsOneWidget, reason: name);
      expect(find.text(context), findsOneWidget, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('the Later action closes the update dialog over the restaurant '
      'list', (tester) async {
    await openScenario<StratumUpdateGate>(
      tester,
      '$_page/Example',
      'Food delivery: new version offered on launch',
      toolbar: {
        'viewport': {'name': 'mobile'},
        'locale': {'name': 'th'},
      },
    );
    expect(find.text('มีเวอร์ชันใหม่ให้ใช้งาน'), findsOneWidget);
    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel('ไว้ทีหลัง'),
      findsOneWidget,
      reason: 'the later button slot reads as its action',
    );
    semantics.dispose();

    await tester.tap(find.text('❖ later button'));
    await tester.pumpAndSettle();

    expect(find.text('มีเวอร์ชันใหม่ให้ใช้งาน'), findsNothing);
    expect(find.text('ร้านอาหารใกล้คุณ'), findsOneWidget);
  });

  testWidgets('every Update gate story opens without an '
      'error', (tester) async {
    expect(StratumUpdateGateComponent.stories, hasLength(4));

    for (final story in StratumUpdateGateComponent.stories) {
      await openStory<StratumUpdateGate>(tester, '$_page/${story.name}');
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });
}
