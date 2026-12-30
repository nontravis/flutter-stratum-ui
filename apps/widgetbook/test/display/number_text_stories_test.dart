import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/number_text.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumNumberTextComponent;
final _catalog = [_page];

Future<void> _openGallery(WidgetTester tester) =>
    openScenario<StratumNumberText>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: _catalog,
    );

/// Every text [number] paints, joined.
String _painted(WidgetTester tester, Finder number) => tester
    .widgetList<RichText>(
      find.descendant(of: number, matching: find.byType(RichText)),
    )
    .map((text) => text.text.toPlainText())
    .join();

void main() {
  testWidgets('the Variants story draws one captioned cell per Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells, hasLength(126));
    expect({for (final cell in cells) cell.caption}, hasLength(126));
    expect(
      cells.first.caption,
      '📐 size=56, 🌈 color=PRIMARY, 🚦 state=NORMAL, 👁️ hidden=False, '
      '🔘 mono=False · 40002796:61251',
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example gallery captions the Figma examples in Figma '
      'order', (tester) async {
    await _openGallery(tester);

    expect(
      [
        for (final example
            in tester
                .widget<ExampleGallery>(find.byType(ExampleGallery))
                .examples)
          example.caption,
      ],
      [
        'A wallet balance',
        'A daily gain',
        'A private balance',
        'A coin holding',
        'A compact amount',
        'A repair estimate',
        'A price range',
        'No data',
        'Transactions',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each transaction row spans the column, its amount at the end', (
    tester,
  ) async {
    await _openGallery(tester);

    final amounts = find.byWidgetPredicate(
      (widget) => widget is StratumNumberText && widget.isMono,
    );
    expect(amounts, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      final row = tester.getRect(
        find.ancestor(of: amounts.at(i), matching: find.byType(WrapLayout)),
      );
      expect(
        tester
            .getSize(
              find.ancestor(
                of: amounts.at(i),
                matching: find.byType(WrapLayout),
              ),
            )
            .width,
        376,
        reason: 'row $i',
      );
      expect(
        tester.getRect(amounts.at(i)).right,
        closeTo(row.right, 0.01),
        reason: 'row $i',
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the coin holding shows its digits as the app wrote them', (
    tester,
  ) async {
    await _openGallery(tester);

    final coin = tester.widget<StratumNumberText>(
      find.byWidgetPredicate(
        (widget) => widget is StratumNumberText && widget.suffix == 'BTC',
      ),
    );
    expect(coin.number, '1.234');
    expect(coin.decimal, isNull);
    expect(coin.showSuffixSpace, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the wallet balance alone can be selected', (tester) async {
    await _openGallery(tester);

    final selectable = tester.widgetList<StratumNumberText>(
      find.byWidgetPredicate(
        (widget) => widget is StratumNumberText && widget.isSelectable,
      ),
    );
    expect(selectable.single.value, 1284500.75);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the hidden example shows no digit', (tester) async {
    await _openGallery(tester);

    final hidden = find.byWidgetPredicate(
      (widget) => widget is StratumNumberText && widget.isHidden,
    );
    expect(hidden, findsOneWidget);
    final painted = _painted(tester, hidden);
    expect(painted, contains('••••'));
    expect(painted, isNot(matches(RegExp(r'\d'))));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows the positive and negative '
      'colors with a sign and an arrow', (tester) async {
    await openAccessibilityScenario<StratumNumberText>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    final colored = [
      for (final number in tester.widgetList<StratumNumberText>(
        find.byType(StratumNumberText),
      ))
        if (number.textColor != StratumNumberTextColor.primary) number,
    ];
    expect(
      [for (final number in colored) number.textColor],
      [StratumNumberTextColor.positive, StratumNumberTextColor.negative],
    );
    expect(colored.every((number) => number.showTrend), isTrue);
    expect(
      colored.map((number) => number.signDisplay),
      everyElement(StratumNumberSignDisplay.always),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground refuses no color the knobs can pick', (
    tester,
  ) async {
    for (final knobs in [
      {'textColor': 'positive', 'signDisplay': 'never'},
      {'textColor': 'negative', 'form': 'written', 'sign': 'None'},
      {'textColor': 'positive', 'form': 'range'},
    ]) {
      await openStory<StratumNumberText>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: knobs,
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: '$knobs');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
