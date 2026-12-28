import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_caption_place.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_addon.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/divider.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumDividerComponent;

Future<void> _openGallery(WidgetTester tester) => openScenario<StratumDivider>(
  tester,
  '${_page.fullPath}/${StoryNames.example}',
  figmaExamplesScenarioName,
  catalog: [_page],
);

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      [
        'Two parts of a page',
        'A time in a conversation',
        'Add a section here',
        'A date in a conversation',
        'More of a long list',
        'Remove a row',
        'Where a reader is in a list',
        'Two groups of tools',
        'Two ways to sign in',
      ],
    );
  });

  testWidgets('each divider keeps the length Figma draws', (tester) async {
    await _openGallery(tester);

    final dividers = find.byType(StratumDivider).evaluate().toList();
    final sizes = [
      for (final element in dividers)
        (axis: (element.widget as StratumDivider).axis, size: element.size!),
    ];
    expect([
      for (final divider in sizes)
        if (divider.axis == Axis.horizontal) divider.size.width,
    ], List.filled(7, 280.0));
    expect(
      [
        for (final divider in sizes)
          if (divider.axis == Axis.vertical) divider.size.height,
      ],
      [24.0, 120.0],
    );
  });

  testWidgets('each divider draws its own addon', (tester) async {
    await _openGallery(tester);

    String drawn(StratumDividerAddon? addon) => switch (addon) {
      null => 'bare',
      StratumDividerCaption(:final text, :final place) => '$text ${place.name}',
      StratumDividerSlot(:final child) =>
        'button ${(child as StratumButton).style?.name} ${child.label}',
    };

    expect(
      [
        for (final divider in tester.widgetList<StratumDivider>(
          find.byType(StratumDivider),
        ))
          drawn(divider.addon),
      ],
      [
        'bare',
        '17:50 start',
        'button shaded Add section',
        'March 23 center',
        'button outline See more',
        'button destructive Remove row',
        '3 of 12 end',
        'bare',
        'or center',
      ],
    );
  });

  testWidgets('a line shows on both sides of each button at a text scale of '
      '2', (tester) async {
    await openScenario<StratumDivider>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      toolbar: const {
        'text-scale': {'factor': '2.00'},
      },
      catalog: [_page],
    );

    for (final label in ['Add section', 'See more', 'Remove row']) {
      final button = find.widgetWithText(StratumButton, label);
      final box = tester.getRect(button);
      final lines = find
          .descendant(
            of: find.ancestor(
              of: button,
              matching: find.byType(StratumDivider),
            ),
            matching: find.byType(ContainerLayout),
          )
          .evaluate()
          .map((element) => element.renderObject! as RenderBox)
          .where((line) => line.size.height == 1 && line.size.width > 0)
          .map((line) => line.localToGlobal(Offset.zero) & line.size)
          .toList();

      expect(
        lines.where((line) => line.right <= box.left),
        isNotEmpty,
        reason: 'before $label',
      );
      expect(
        lines.where((line) => line.left >= box.right),
        isNotEmpty,
        reason: 'after $label',
      );
    }
  });

  testWidgets('each Variants cell names its Figma variant and draws it', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells.map((cell) => cell.caption), [
      '🔖 addon=NONE · 55609:36521',
      '🔖 addon=TEXT_START · 55609:36526',
      '🔖 addon=TEXT_CENTER · 55609:36527',
      '🔖 addon=TEXT_END · 55609:36522',
      '🔖 addon=BUTTON · 55609:36539',
      '🔖 addon=NONE · 55609:36760',
      '🔖 addon=TEXT_TOP · 55609:36734',
      '🔖 addon=TEXT_CENTER · 55609:36718',
      '🔖 addon=TEXT_BOTTOM · 55609:36740',
      '🔖 addon=BUTTON · 55609:36726',
    ]);

    for (final (index, cell) in cells.indexed) {
      final line = inCell(cell, find.byType(StratumDivider));
      final addon = variantValues(cell)['addon']!;
      final drawn = tester.widget<StratumDivider>(line);
      expect(
        drawn.axis,
        index < 5 ? Axis.horizontal : Axis.vertical,
        reason: cell.caption,
      );
      expect(
        switch (drawn.addon) {
          null => 'NONE',
          StratumDividerSlot() => 'BUTTON',
          StratumDividerCaption(:final place) => place,
        },
        const {
              'TEXT_START': StratumDividerCaptionPlace.start,
              'TEXT_TOP': StratumDividerCaptionPlace.start,
              'TEXT_CENTER': StratumDividerCaptionPlace.center,
              'TEXT_END': StratumDividerCaptionPlace.end,
              'TEXT_BOTTOM': StratumDividerCaptionPlace.end,
            }[addon] ??
            addon,
        reason: cell.caption,
      );
      final size = tester.getSize(line);
      index < 5
          ? expect(size.width, 280, reason: cell.caption)
          : expect(size.height, 280, reason: cell.caption);
      expect(
        inCell(cell, find.text('Text')),
        addon.startsWith('TEXT') ? findsOneWidget : findsNothing,
        reason: cell.caption,
      );
      expect(
        inCell(cell, find.widgetWithText(StratumButton, 'Button')),
        addon == 'BUTTON' ? findsOneWidget : findsNothing,
        reason: cell.caption,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });
}
