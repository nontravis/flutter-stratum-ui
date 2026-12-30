import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/sparkline.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:stratum_ui_widgetbook/display/sparkline.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumSparklineComponent;
final _catalog = [_page];

StratumSparkline _sparklineOf(WidgetTester tester) =>
    tester.widget<StratumSparkline>(find.byType(StratumSparkline));

void main() {
  testWidgets('the Variants story draws the 18 Figma variants', (tester) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells, hasLength(18));
    expect(
      cells.first.caption,
      '📐 size=MEDIUM, ➡️ direction=UP, 🌈 color=POSITIVE · 40002796:68664',
    );
    expect(
      cells.last.caption,
      '📐 size=SMALL, ➡️ direction=STABLE, 🌈 color=NEUTRAL · 40002796:68698',
    );
    for (final cell in cells) {
      final values = variantValues(cell);
      final line = cell.child as StratumSparkline;
      expect(line.size?.name, values['size']!.toLowerCase());
      expect(line.trendColor.name, values['color']!.toLowerCase());
      final move = line.values.last - line.values.first;
      switch (values['direction']) {
        case 'UP':
          expect(move, greaterThan(0), reason: cell.caption);
        case 'DOWN':
          expect(move, lessThan(0), reason: cell.caption);
        default:
          expect(move.abs(), lessThan(3), reason: cell.caption);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes every knob to the sparkline', (
    tester,
  ) async {
    await openStory<StratumSparkline>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {
        'values': 'Falling',
        'semanticsLabel': 'Sample word',
        'trendColor': 'negative',
        'size': 'small',
        'customWidth': '96',
        'themeMode': 'dark',
        'customStyle': 'Blue',
      },
      catalog: _catalog,
    );

    final line = _sparklineOf(tester);
    expect(line.values.last, lessThan(line.values.first));
    expect(line.semanticsLabel, 'Sales, rising over 30 days');
    expect(line.trendColor, StratumTrendColor.negative);
    expect(line.size, WidgetSize.small);
    expect(line.customWidth, 96);
    expect(line.themeMode?.name, 'dark');
    expect(line.customStyle?.foregroundColor, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example story shows a table column of small lines, each '
      'with its label', (tester) async {
    await openScenario<StratumSparkline>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Shop - sales of each product',
      catalog: _catalog,
    );

    final lines = tester.widgetList<StratumSparkline>(
      find.byType(StratumSparkline),
    );
    expect(lines.length, greaterThanOrEqualTo(3));
    for (final line in lines) {
      expect(line.size, WidgetSize.small);
      expect(line.semanticsLabel, isNotNull);
    }
    final ends = {
      for (var i = 0; i < 3; i++)
        tester.getTopRight(find.byType(StratumSparkline).at(i)).dx,
    };
    expect(ends, hasLength(1), reason: 'the lines stand in one column');
    await tester.pumpWidget(const SizedBox());
  });
}
