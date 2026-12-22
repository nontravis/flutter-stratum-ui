// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_contrast.dart';
import 'package:stratum_ui_widgetbook/kit/docs/markdown_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/section_heading.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/knob_probe.dart';

Widget _pane(
  Widget child, {
  double width = 800,
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  TextDirection textDirection = TextDirection.ltr,
}) => probeApp(
  locale: locale,
  child: sdk.Theme(
    data: sdk.ThemeData(brightness: brightness),
    child: Directionality(
      textDirection: textDirection,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: width,
          child: SingleChildScrollView(child: child),
        ),
      ),
    ),
  ),
);

Widget _doDont({
  List<String> dos = const ['Keep it short'],
  List<String> donts = const ['Nest it'],
}) => DoDontDocBlock(dos: dos, donts: donts);

Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(DecoratedBox));

Widget _stubBuild(BuildContext context) => const SizedBox.shrink();

void main() {
  testWidgets("Do and Don't show as two cards under one heading", (
    tester,
  ) async {
    await tester.pumpWidget(_pane(_doDont()));

    expect(find.text("Do and Don't"), findsOneWidget);
    expect(find.text('Do'), findsOneWidget);
    expect(find.text("Don't"), findsOneWidget);
    final doCard = tester.getRect(_card('Do').first);
    final dontCard = tester.getRect(_card("Don't").first);
    expect(dontCard.left, greaterThan(doCard.right));
    expect(dontCard.width, doCard.width);
  });

  testWidgets('a narrow pane stacks Do above Don\'t', (tester) async {
    await tester.pumpWidget(_pane(_doDont(), width: 400));

    final doCard = tester.getRect(_card('Do').first);
    final dontCard = tester.getRect(_card("Don't").first);
    expect(dontCard.left, doCard.left);
    expect(dontCard.top, greaterThan(doCard.bottom));
  });

  testWidgets('the meaning never rests on color alone', (tester) async {
    await tester.pumpWidget(_pane(_doDont()));

    for (final (title, icon) in [
      ('Do', PhosphorIconsFill.checkCircle),
      ("Don't", PhosphorIconsFill.xCircle),
    ]) {
      final card = _card(title).first;
      expect(
        find.descendant(of: card, matching: find.text(title)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.byIcon(icon)),
        findsOneWidget,
      );
    }
  });

  testWidgets('a card with two lines marks each as a bullet, one line as plain '
      'text', (tester) async {
    await tester.pumpWidget(
      _pane(_doDont(dos: const ['One', 'Two'], donts: const ['Alone'])),
    );

    expect(
      find.descendant(of: _card('Do').first, matching: find.text('•')),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: _card("Don't").first, matching: find.text('•')),
      findsNothing,
    );
    expect(find.text('Alone'), findsOneWidget);
  });

  testWidgets('a bullet line still draws its markdown', (tester) async {
    await tester.pumpWidget(
      _pane(_doDont(dos: const ['Use `Foo` here', 'Then **stop**'])),
    );

    expect(find.text('Foo'), findsOneWidget);
    expect(find.byType(MarkdownText), findsNWidgets(3));
  });

  for (final direction in TextDirection.values) {
    testWidgets('a bullet sits at the start of its line and wrapped text '
        'hangs under the text: ${direction.name}', (tester) async {
      final long = List.filled(12, 'word').join(' ');
      await tester.pumpWidget(
        _pane(
          _doDont(dos: [long, 'Short'], donts: const []),
          width: 300,
          textDirection: direction,
        ),
      );

      final bullets = find.text('•');
      final lines = find.descendant(
        of: _card('Do').first,
        matching: find.byType(MarkdownText),
      );
      final ltr = direction == TextDirection.ltr;
      for (var i = 0; i < 2; i++) {
        final bullet = tester.getRect(bullets.at(i));
        final line = tester.getRect(lines.at(i));
        expect(
          ltr
              ? bullet.right <= line.left + 0.01
              : bullet.left >= line.right - 0.01,
          isTrue,
          reason: 'bullet $bullet line $line',
        );
      }
      final wrapped = tester.getRect(lines.at(0));
      expect(wrapped.height, greaterThan(tester.getRect(lines.at(1)).height));
      final edge = ltr ? (Rect r) => r.left : (Rect r) => r.right;
      expect(
        edge(tester.getRect(lines.at(0))),
        closeTo(edge(tester.getRect(lines.at(1))), 0.01),
      );
    });
  }

  testWidgets('a screen reader reads each bullet line once, without the '
      'bullet', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        _pane(_doDont(dos: const ['One', 'Two'], donts: const [])),
      );

      expect(
        find.semantics.byPredicate((n) => n.label.contains('•')),
        findsNothing,
      );
      for (final line in ['One', 'Two']) {
        expect(
          find.semantics.byPredicate((n) => n.label == line),
          findsOneWidget,
          reason: line,
        );
      }
    } finally {
      handle.dispose();
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('the bullet reads at 3:1 or more on the card in a '
        '${brightness.name} pane', (tester) async {
      await tester.pumpWidget(
        _pane(
          _doDont(dos: const ['One', 'Two'], donts: const []),
          brightness: brightness,
        ),
      );

      final bullet = tester.widget<Text>(find.text('•').first);
      final surface = sdk.ThemeData(brightness: brightness).colorScheme.surface;
      expect(
        contrastRatio(bullet.style!.color!, surface),
        greaterThanOrEqualTo(3),
      );
    });
  }

  testWidgets('only Do lines show one card', (tester) async {
    await tester.pumpWidget(_pane(_doDont(donts: const [])));

    expect(find.text("Do and Don't"), findsOneWidget);
    expect(find.text('Do'), findsOneWidget);
    expect(find.text("Don't"), findsNothing);
    expect(find.byIcon(PhosphorIconsFill.xCircle), findsNothing);
  });

  testWidgets('no lines show no heading and no card', (tester) async {
    await tester.pumpWidget(_pane(_doDont(dos: const [], donts: const [])));

    expect(find.text("Do and Don't"), findsNothing);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets("Props shows its heading over its own table", (
    tester,
  ) async {
    await tester.pumpWidget(
      _pane(PropsDocBlock(args: [StringArg('hello', name: 'label')])),
    );

    expect(find.text('Props'), findsOneWidget);
    for (final column in ['Name', 'Value', 'Description']) {
      expect(find.text(column), findsOneWidget, reason: column);
    }

    await tester.pumpWidget(
      _pane(
        PropsDocBlock(args: [StringArg('hello', name: 'label')]),
        locale: const Locale('th'),
      ),
    );
    expect(find.text('พร็อพ'), findsOneWidget);
    for (final column in ['ชื่อ', 'ค่า', 'คำอธิบาย']) {
      expect(find.text(column), findsOneWidget, reason: column);
    }

    await tester.pumpWidget(_pane(const PropsDocBlock(args: [])));
    expect(find.text('Props'), findsNothing);
  });

  testWidgets('every section heading shares one style and gap', (tester) async {
    await tester.pumpWidget(
      _pane(
        ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const UsageDocBlock(
              CatalogDocs(
                figma: null,
                usage: [ShowUsage(code: 'Stub()', build: _stubBuild)],
                dos: [],
                donts: [],
                accessibility: [],
              ),
            ),
            _doDont(),
            const AccessibilityNotesDocBlock(['Reads as a button']),
            PropsDocBlock(args: [StringArg('hello', name: 'label')]),
          ],
        ),
      ),
    );

    final headings = ['Usage', "Do and Don't", 'Accessibility', 'Props'];
    final styles = [
      for (final h in headings) tester.widget<Text>(find.text(h)).style,
    ];
    expect(styles.toSet(), hasLength(1));
    for (final h in headings) {
      final heading = find.ancestor(
        of: find.text(h),
        matching: find.byType(SectionHeading),
      );
      expect(
        tester.getTopLeft(find.text(h)).dy - tester.getTopLeft(heading).dy,
        docsSectionGap,
        reason: h,
      );
      expect(
        tester.getBottomLeft(heading).dy -
            tester.getBottomLeft(find.text(h)).dy,
        docsHeadingGap,
        reason: h,
      );
    }
  });

  testWidgets('every heading sits the same distance above its content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _pane(
        ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const UsageDocBlock(
              CatalogDocs(
                figma: null,
                usage: [ShowUsage(code: 'Stub()', build: _stubBuild)],
                dos: [],
                donts: [],
                accessibility: [],
              ),
            ),
            _doDont(),
            const AccessibilityNotesDocBlock(['Reads as a button']),
            PropsDocBlock(args: [StringArg('hello', name: 'label')]),
          ],
        ),
      ),
    );

    double gapBelow(String heading, Finder content) =>
        tester.getTopLeft(content).dy -
        tester.getBottomLeft(find.text(heading)).dy;

    final gaps = {
      'Usage': gapBelow('Usage', find.byType(UsageBox)),
      "Do and Don't": gapBelow("Do and Don't", _card('Do').first),
      'Accessibility': gapBelow(
        'Accessibility',
        find.textContaining('Reads as a button'),
      ),
      'Props': gapBelow('Props', find.byType(Table)),
    };
    expect(gaps.values.toSet(), {docsHeadingGap}, reason: '$gaps');
  });

  testWidgets('each section heading reads as a header to a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        _pane(
          ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _doDont(),
              const AccessibilityNotesDocBlock(['x']),
              PropsDocBlock(args: [StringArg('hello', name: 'label')]),
            ],
          ),
        ),
      );

      for (final h in ["Do and Don't", 'Accessibility', 'Props']) {
        expect(
          tester.getSemantics(find.text(h)),
          matchesSemantics(label: h, isHeader: true),
          reason: h,
        );
      }
    } finally {
      handle.dispose();
    }
  });

  testWidgets('the cards carry the success and error borders', (tester) async {
    for (final (brightness, success) in [
      (Brightness.light, const Color(0xFF2E7D32)),
      (Brightness.dark, const Color(0xFF81C784)),
    ]) {
      await tester.pumpWidget(_pane(_doDont(), brightness: brightness));

      Border border(String title) =>
          (tester.widget<DecoratedBox>(_card(title).first).decoration
                      as BoxDecoration)
                  .border!
              as Border;
      final error = sdk.ThemeData(brightness: brightness).colorScheme.error;
      expect(border('Do').top.color, success, reason: '$brightness');
      expect(border("Don't").top.color, error, reason: '$brightness');
      expect(border('Do').top.width, border("Don't").top.width);
    }
  });

  testWidgets('a pane 560 px wide sits the cards side by side, 559 stacks', (
    tester,
  ) async {
    await tester.pumpWidget(_pane(_doDont(), width: doDontStackWidth));
    expect(
      tester.getRect(_card("Don't").first).left,
      greaterThan(tester.getRect(_card('Do').first).right),
    );

    await tester.pumpWidget(_pane(_doDont(), width: doDontStackWidth - 1));
    expect(
      tester.getRect(_card("Don't").first).top,
      greaterThan(tester.getRect(_card('Do').first).bottom),
    );
  });

  testWidgets('no accessibility notes draw no heading and no content', (
    tester,
  ) async {
    await tester.pumpWidget(_pane(const AccessibilityNotesDocBlock([])));

    expect(find.text('Accessibility'), findsNothing);
    expect(find.byType(SectionHeading), findsNothing);
  });

  testWidgets('under Thai the headings read in Thai', (tester) async {
    await tester.pumpWidget(
      _pane(
        locale: const Locale('th'),
        ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const UsageDocBlock(
              CatalogDocs(
                figma: null,
                usage: [ShowUsage(code: 'Stub()', build: _stubBuild)],
                dos: [],
                donts: [],
                accessibility: [],
              ),
            ),
            _doDont(),
            const AccessibilityNotesDocBlock(['x']),
            PropsDocBlock(args: [StringArg('hello', name: 'label')]),
          ],
        ),
      ),
    );

    for (final h in ['การใช้งาน', 'ควรทำและไม่ควรทำ', 'การเข้าถึง', 'พร็อพ']) {
      expect(find.text(h), findsOneWidget, reason: h);
    }
  });
}
