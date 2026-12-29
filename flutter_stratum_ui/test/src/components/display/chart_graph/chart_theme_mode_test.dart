import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_point_label.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

/// One look of a chart, or of its legend entries.
class _Look {
  const new(this.name, this.build, {this.read, this.hasCard = false});

  final String name;

  /// Builds it in the theme mode `own`, null for the app's.
  final Widget Function(StratumChartController controller, ThemeMode? own)
  build;

  /// The item the app sets as read.
  final StratumChartPlace? read;

  /// Whether a card names an item.
  final bool hasCard;
}

final DateTime _from = DateTime(2026);
final DateTime _to = DateTime(2026, 1, 4);
final DateTime _today = DateTime(2026, 1, 3);
const _threshold = StratumChartThreshold(value: 3, label: 'Goal');

/// A line chart with every piece it can draw.
Widget _line(
  StratumChartController controller,
  ThemeMode? own, {
  bool loading = false,
}) => StratumLineChart(
  series: [
    StratumLineSeries(
      points: [
        for (var day = 0; day < 4; day++)
          StratumLinePoint(
            date: DateTime(2026, 1, 1 + day),
            value: day + 1,
            pinnedLabel: day == 2
                ? const StratumChartPointLabel(text: 'Fee')
                : null,
          ),
      ],
      color: ColorEnum.violet,
      showArea: true,
    ),
  ],
  from: _from,
  to: _to,
  showDots: true,
  showDiff: true,
  today: _today,
  threshold: _threshold,
  controller: controller,
  loading: loading,
  themeMode: own,
);

/// A bar chart with every piece it can draw.
Widget _bars(
  StratumChartController controller,
  ThemeMode? own, {
  bool loading = false,
}) => StratumBarChart(
  bars: [
    for (var day = 0; day < 4; day++)
      StratumBar(label: 'b$day', value: day + 1, downValue: 1),
  ],
  from: _from,
  to: _to,
  showBackground: true,
  today: _today,
  threshold: _threshold,
  controller: controller,
  color: ColorEnum.violet,
  loading: loading,
  themeMode: own,
);

Widget _pie(
  StratumChartController controller,
  ThemeMode? own, {
  StratumPieDetail detail = StratumPieDetail.center,
  bool isEmpty = false,
  bool loading = false,
}) => StratumPieChart(
  slices: [
    if (!isEmpty) ...const [
      StratumPieSlice(
        label: 'Food',
        value: 3,
        color: ColorEnum.violet,
        icon: Icon(IconData(0x41)),
      ),
      StratumPieSlice(label: 'Rent', value: 1, color: ColorEnum.blue),
    ],
  ],
  detail: detail,
  center: const StratumPieCenter(label: 'Total', value: 4),
  controller: controller,
  loading: loading,
  themeMode: own,
);

Widget _entry(
  ThemeMode? own, {
  StratumChartController? controller,
  int index = 0,
  bool loading = false,
}) => StratumChartLegend(
  label: 'Food',
  value: '30%',
  controller: controller,
  place: controller == null ? null : StratumChartPlace.bar(index),
  color: ColorEnum.violet,
  loading: loading,
  themeMode: own,
);

const _slice = StratumChartPlace.slice(0);
const _bar = StratumChartPlace.bar(1);

final List<_Look> _looks = [
  _Look(
    'a line chart',
    _line,
    read: StratumChartPlace.date(DateTime(2026, 1, 2)),
    hasCard: true,
  ),
  _Look(
    'a loading line chart',
    (controller, own) => _line(controller, own, loading: true),
  ),
  const _Look('a bar chart', _bars, read: _bar, hasCard: true),
  _Look(
    'a loading bar chart',
    (controller, own) => _bars(controller, own, loading: true),
  ),
  const _Look('a pie at rest', _pie),
  const _Look('a pie that names a slice in its center', _pie, read: _slice),
  _Look(
    'a pie that names a slice in its card',
    (controller, own) =>
        _pie(controller, own, detail: StratumPieDetail.tooltip),
    read: _slice,
    hasCard: true,
  ),
  _Look(
    'a pie with no slice',
    (controller, own) => _pie(controller, own, isEmpty: true),
  ),
  _Look(
    'a loading pie',
    (controller, own) => _pie(controller, own, loading: true),
  ),
  _Look('a legend entry', (_, own) => _entry(own)),
  _Look('a loading legend entry', (_, own) => _entry(own, loading: true)),
  _Look(
    'the faded, read, and selected entries of a chart',
    (controller, own) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _bars(controller, own),
        for (var index = 0; index < 3; index++)
          _entry(own, controller: controller, index: index),
      ],
    ),
    read: _bar,
    hasCard: true,
  ),
];

/// [child] on the one page of an app in [mode], with motion reduced, so each
/// look shows at once.
Widget _app(Widget child, {required ThemeMode mode}) => MediaQuery(
  data: const MediaQueryData(size: Size(800, 600), disableAnimations: true),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    child: WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: ColoredBox(
        color: const Color(0xFF808080),
        child: Center(child: SizedBox(width: 400, child: child)),
      ),
    ),
  ),
);

void main() {
  for (final look in _looks) {
    testWidgets('theme look: ${look.name} in a dark mode of its own draws as '
        'in a dark app', (tester) async {
      final controller = StratumChartController(
        selected: const StratumChartPlace.bar(2),
      )..highlighted = look.read;
      addTearDown(controller.dispose);
      Future<RenderedPixels> drawn(ThemeMode app, [ThemeMode? own]) async {
        await unmountAll(tester);
        final pixels = await renderPixels(
          tester,
          _app(look.build(controller, own), mode: app),
          after: const Duration(seconds: 1),
        );
        expect(
          find.byType(ChartCard),
          look.hasCard ? findsOneWidget : findsNothing,
        );
        return pixels;
      }

      final light = await drawn(ThemeMode.light);
      final dark = await drawn(ThemeMode.dark);
      final own = await drawn(ThemeMode.light, ThemeMode.dark);
      expect(listEquals(light.rgba, dark.rgba), isFalse);
      expect(listEquals(own.rgba, dark.rgba), isTrue);
    });
  }
}
