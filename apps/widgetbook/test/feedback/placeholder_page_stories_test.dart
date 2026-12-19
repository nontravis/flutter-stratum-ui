import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/placeholder_page/placeholder_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/feedback/placeholder_page.stories.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/kit/slot_preset.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.feedback.label}/Placeholder page';

final _catalog = <Component>[StratumPlaceholderPageComponent];

Finder _inPage(String text) => find.descendant(
  of: find.byType(StratumPlaceholderPage),
  matching: find.text(text),
);

void main() {
  test('the title, message, and icon take their kit '
      'knobs', () {
    final title = $Playground.args.titleArg;
    final message = $Playground.args.messageArg;

    expect(title, isA<PresetArg<String>>());
    expect(
      [for (final p in (title as PresetArg<String>).values) p.name],
      ['None', 'Title'],
    );
    expect(message, isA<PresetArg<String>>());
    expect(
      [for (final p in (message as PresetArg<String>).values) p.name],
      ['None', 'Message'],
    );
    expect($Playground.args.iconArg, isA<EnumArg<SlotPreset>>());
  });

  for (final (language, title, message) in [
    ('th', SampleTexts.title.th, SampleTexts.message.th),
    ('en', SampleTexts.title.en, SampleTexts.message.en),
  ]) {
    testWidgets('the placeholder page title and message follow the toolbar '
        'language: $language', (tester) async {
      await openStory<StratumPlaceholderPage>(
        tester,
        '$_page/Playground',
        knobs: {'title': 'Title', 'message': 'Message'},
        toolbar: {
          'locale': {'name': language},
        },
        catalog: _catalog,
      );

      expect(_inPage(title), findsOneWidget);
      expect(_inPage(message), findsOneWidget);
    });
  }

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
}
