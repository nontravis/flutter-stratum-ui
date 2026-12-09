import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/placeholder_page/placeholder_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/feedback/placeholder_page.stories.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/kit/slot_preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.feedback.label}/Placeholder page';

final _catalog = <Component>[StratumPlaceholderPageComponent];

void main() {
  test('the Placeholder page Playground has one knob per '
      'constructor param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['title', 'message', 'icon'],
    );
  });

  test('a widget without size or disabled shows neither '
      'knob', () {
    final names = [for (final arg in $Playground.args.list) arg?.name];

    expect(names, isNot(contains('size')));
    expect(names, isNot(contains('disabled')));
  });

  test('the title, message, and icon take their kit '
      'knobs', () {
    final title = $Playground.args.titleArg;

    expect(title, isA<PresetArg<String>>());
    expect(
      [for (final p in (title as PresetArg<String>).values) p.name],
      ['None', 'Title'],
    );
    expect($Playground.args.iconArg, isA<EnumArg<SlotPreset>>());
  });

  test('the Placeholder page docs open in the standard block order', () {
    final blocks = StratumPlaceholderPageComponent.docsBuilder!([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DescriptionDocBlock,
      UsageDocBlock,
      DoDontDocBlock,
      AccessibilityNotesDocBlock,
      PropsDocBlock,
    ]);
    expect((blocks[1] as FigmaLinkDocBlock).figma, isNull);
  });

  testWidgets('the placeholder page title follows the '
      'toolbar language', (tester) async {
    await openStory<StratumPlaceholderPage>(
      tester,
      '$_page/Playground',
      knobs: {'title': 'Title'},
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    expect(find.text(SampleTexts.title.th), findsOneWidget);
  });

  testWidgets('the Variants story shows seven frames, each '
      'with the params its label names', (tester) async {
    await openStory<StratumPlaceholderPage>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    const labels = [
      'title + message + icon',
      'message + icon',
      'title + icon',
      'title + message',
      'icon',
      'message',
      'title',
    ];
    final pages = tester
        .widgetList<StratumPlaceholderPage>(find.byType(StratumPlaceholderPage))
        .toList();
    expect(pages, hasLength(labels.length));
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
      final page = tester.widget<StratumPlaceholderPage>(
        find.descendant(
          of: find
              .ancestor(
                of: find.text(label),
                matching: find.byType(ColumnLayout),
              )
              .first,
          matching: find.byType(StratumPlaceholderPage),
        ),
      );
      expect(page.title != null, label.contains('title'), reason: label);
      expect(page.message != null, label.contains('message'), reason: label);
      expect(page.icon != null, label.contains('icon'), reason: label);
    }
  });

  test('the Placeholder page sits under Feedback', () {
    expect(StratumPlaceholderPageComponent.path, CatalogSection.feedback.label);
  });

  const exampleScenes = {
    'Banking - investment tab is coming soon': (
      'การลงทุนเร็ว ๆ นี้',
      'สวัสดี คุณสมศรี',
    ),
    'E-commerce - live shopping opens next month': (
      'ไลฟ์ช้อปปิ้งเปิดเดือนหน้า',
      'ผ้าซิ่นไหมมัดหมี่ ฿1,250',
    ),
    'Fitness - coach booking is not ready yet': (
      'การจองโค้ชยังไม่พร้อม',
      'โค้ชของฉัน',
    ),
  };

  testWidgets('each Example scenario draws its own scene in '
      'Thai', (tester) async {
    for (final MapEntry(key: name, value: (text, context))
        in exampleScenes.entries) {
      await openScenario<StratumPlaceholderPage>(
        tester,
        '$_page/Example',
        name,
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );

      expect(find.text(text), findsOneWidget, reason: name);
      expect(find.text(context), findsOneWidget, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('every Placeholder page story opens without '
      'an error', (tester) async {
    expect(StratumPlaceholderPageComponent.stories, hasLength(4));

    for (final story in StratumPlaceholderPageComponent.stories) {
      await openStory<StratumPlaceholderPage>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test('the Placeholder page Accessibility story holds the nine scenarios', () {
    final story = StratumPlaceholderPageComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets(
    'each Placeholder page Accessibility scenario draws the StratumPlaceholderPage',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumPlaceholderPage>(
          tester,
          StratumPlaceholderPageComponent,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
    },
  );
}
