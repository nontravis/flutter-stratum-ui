import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/knob_probe.dart';

/// Records the `text` of every `Clipboard.setData` call.
List<String> _recordClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

CatalogDocs _docs(List<CatalogUsage> usage) => CatalogDocs(
  figma: null,
  usage: usage,
  dos: const ['Keep it short'],
  donts: const ['Nest it'],
  accessibility: const ['Reads as a button', 'Focus ring on keyboard focus'],
);

ShowUsage _show(String code) =>
    ShowUsage(code: code, build: (_) => const SizedBox.shrink());

void main() {
  setUp(resetDartCodeViewCache);

  testWidgets('the copy action puts the shown code on the '
      'clipboard', (tester) async {
    final copied = _recordClipboard(tester);
    await tester.pumpWidget(
      probeApp(child: UsageDocBlock(_docs([_show('Stub(label: 1)')]))),
    );

    expect(find.text('Copy'), findsOneWidget);
    await tester.tap(find.text('Copy'));
    await tester.pump();

    expect(copied, ['Stub(label: 1)']);
  });

  testWidgets('the copy action keeps a multi-line Thai usage sample whole', (
    tester,
  ) async {
    const usage = "StratumPlaceholderPage(\n  title: 'หน้านี้ยังไม่พร้อม',\n)";
    final copied = _recordClipboard(tester);
    await tester.pumpWidget(
      probeApp(child: UsageDocBlock(_docs([_show(usage)]))),
    );

    await tester.tap(find.text('Copy'));
    await tester.pump();

    expect(copied, [usage]);
  });

  testWidgets('the docs show every part', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: ColumnLayout(
          children: [
            UsageDocBlock(_docs([_show('Stub()')])),
            const AccessibilityNotesDocBlock(['Reads as a button']),
            PropsDocBlock(args: [StringArg('hello', name: 'label')]),
          ],
        ),
      ),
    );

    expect(
      tester.widget<DartCodeView>(find.byType(DartCodeView)).code,
      'Stub()',
    );
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Accessibility'), findsOneWidget);
    expect(find.textContaining('Reads as a button'), findsOneWidget);
    expect(find.text('label'), findsOneWidget);
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('under Thai the labels read in Thai', (tester) async {
    await tester.pumpWidget(
      probeApp(
        locale: const Locale('th'),
        child: ColumnLayout(
          children: [
            UsageDocBlock(_docs([_show('Stub()')])),
            const AccessibilityNotesDocBlock(['x']),
          ],
        ),
      ),
    );

    for (final label in ['คัดลอก', 'การเข้าถึง']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('a page with two examples shows two boxes in its order', (
    tester,
  ) async {
    await tester.pumpWidget(
      probeApp(child: UsageDocBlock(_docs([_show('A()'), _show('B()')]))),
    );

    final boxes = find.byType(UsageBox);
    expect(boxes, findsNWidgets(2));
    expect(tester.widget<UsageBox>(boxes.at(0)).usage.code, 'A()');
    expect(tester.widget<UsageBox>(boxes.at(1)).usage.code, 'B()');
    expect(tester.widget<UsageBox>(boxes.at(0)).number, 1);
    expect(tester.widget<UsageBox>(boxes.at(1)).number, 2);
    expect(
      tester.getTopLeft(boxes.at(0)).dy,
      lessThan(tester.getTopLeft(boxes.at(1)).dy),
    );
  });

  testWidgets('a page with one example gives its box no number', (
    tester,
  ) async {
    await tester.pumpWidget(
      probeApp(child: UsageDocBlock(_docs([_show('A()')]))),
    );

    expect(tester.widget<UsageBox>(find.byType(UsageBox)).number, isNull);
  });

  testWidgets('the usage section shows one heading', (tester) async {
    await tester.pumpWidget(
      probeApp(child: UsageDocBlock(_docs([_show('A()'), _show('B()')]))),
    );
    expect(find.text('Usage'), findsOneWidget);

    await tester.pumpWidget(
      probeApp(
        locale: const Locale('th'),
        child: UsageDocBlock(_docs([_show('A()'), _show('B()')])),
      ),
    );
    expect(find.text('การใช้งาน'), findsOneWidget);
  });

  testWidgets('a page with no example hides the usage section', (tester) async {
    await tester.pumpWidget(probeApp(child: UsageDocBlock(_docs(const []))));

    expect(find.text('Usage'), findsNothing);
    expect(find.byType(UsageBox), findsNothing);
  });
}
