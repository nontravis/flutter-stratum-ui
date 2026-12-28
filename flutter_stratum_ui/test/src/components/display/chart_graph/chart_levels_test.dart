import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

const _travel = ChartCategory(
  label: 'Travel',
  value: 7200,
  color: ColorEnum.teal,
  parts: [
    StratumChartPart(label: 'Fuel', value: 4320),
    StratumChartPart(label: 'Train', value: 2880),
  ],
);

const _bills = ChartCategory(
  label: 'Bills',
  value: 4800,
  color: ColorEnum.violet,
  parts: [
    StratumChartPart(label: 'Rent', value: 2880),
    StratumChartPart(label: 'Phone', value: 1920),
  ],
);

/// A month of spending, where [eatingOut] is what Eating out is made of.
List<ChartCategory> _spending({List<StratumChartPart> eatingOut = const []}) =>
    [
      ChartCategory(
        label: 'Food',
        value: 12000,
        color: ColorEnum.blue,
        parts: [
          const StratumChartPart(label: 'Groceries', value: 6000),
          StratumChartPart(label: 'Eating out', value: 4080, parts: eatingOut),
          const StratumChartPart(label: 'Coffee', value: 1920),
        ],
      ),
      _travel,
      _bills,
    ];

final _threeLevels = ChartLevels.of(
  _spending(
    eatingOut: const [
      StratumChartPart(label: 'Restaurants', value: 2400),
      StratumChartPart(label: 'Delivery', value: 1680),
    ],
  ),
);

final _oneLevel = ChartLevels.of(const [
  ChartCategory(label: 'Food', value: 5, color: ColorEnum.blue),
  ChartCategory(label: 'Travel', value: 3, color: ColorEnum.teal),
  ChartCategory(label: 'Bills', value: 2, color: ColorEnum.violet),
]);

/// One category of value 10 made of [parts].
List<ChartCategory> _madeOf(List<StratumChartPart> parts, {num value = 10}) => [
  ChartCategory(
    label: 'Food',
    value: value,
    color: ColorEnum.blue,
    parts: parts,
  ),
];

extension on ChartLevels {
  List<String> get labels => [for (final item in items) item.names.last];

  int at(String label) => labels.indexOf(label);

  ChartLevelItem item(String label) => items[at(label)];

  List<String> on(int level) => [
    for (final index in itemsOn(level)) labels[index],
  ];

  Set<String> lit(String label) => {
    for (final index in litBy(at(label))) labels[index],
  };

  /// The label [step] leads to from [from], null for nothing read.
  String? after(String? from, ChartReadStep step) {
    final index = this.step(from == null ? null : at(from), step);
    return index == null ? null : labels[index];
  }
}

void main() {
  group('depth', () {
    test('the depth is that of the deepest part drawn', () {
      expect(_oneLevel.depth, 1);
      expect(ChartLevels.of(_spending()).depth, 2);
      expect(_threeLevels.depth, 3);
      expect(
        ChartLevels.of(
          _spending(
            eatingOut: const [StratumChartPart(label: 'None', value: 0)],
          ),
        ).depth,
        2,
      );
    });

    test(
      'a fourth level stops a debug build, and a release build drops it',
      () {
        final categories = _madeOf(const [
          StratumChartPart(
            label: 'Eating out',
            value: 10,
            parts: [
              StratumChartPart(
                label: 'Restaurants',
                value: 10,
                parts: [StratumChartPart(label: 'Pizza', value: 10)],
              ),
            ],
          ),
        ]);

        expect(() => ChartLevels.of(categories), throwsAssertionError);
        final released = ChartLevels.unchecked(categories);
        expect(released.labels, ['Food', 'Eating out', 'Restaurants']);
        expect(released.depth, 3);
        expect(released.item('Restaurants').children, isEmpty);
      },
    );
  });

  group('items', () {
    test('the items stand in outline order, each level along its row', () {
      expect(_threeLevels.labels, [
        'Food',
        'Groceries',
        'Eating out',
        'Restaurants',
        'Delivery',
        'Coffee',
        'Travel',
        'Fuel',
        'Train',
        'Bills',
        'Rent',
        'Phone',
      ]);
      expect(_threeLevels.on(0), ['Food', 'Travel', 'Bills']);
      expect(_threeLevels.on(2), ['Restaurants', 'Delivery']);
    });

    test('a part carries its path, its own value, and its share of the whole '
        'chart', () {
      final delivery = _threeLevels.item('Delivery');

      expect(delivery.names, ['Food', 'Eating out', 'Delivery']);
      expect(delivery.value, 1680);
      expect(delivery.share, closeTo(0.07, 1e-9));
      expect(delivery.drawn, closeTo(1680 / 4080, 1e-9));
      expect(delivery.color, ColorEnum.blue);
      expect(_threeLevels.item('Food').drawn, closeTo(0.5, 1e-9));
    });

    test("parts keep the app's order, and places keep the app's indexes past "
        'a dropped part', () {
      final levels = ChartLevels.of(const [
        ChartCategory(label: 'Gone', value: 0, color: ColorEnum.red),
        ChartCategory(
          label: 'Food',
          value: 10,
          color: ColorEnum.blue,
          parts: [
            StratumChartPart(label: 'Small', value: 2),
            StratumChartPart(label: 'Zero', value: 0),
            StratumChartPart(
              label: 'Large',
              value: 8,
              parts: [
                StratumChartPart(label: 'Lost', value: double.nan),
                StratumChartPart(label: 'Rest', value: 8),
              ],
            ),
          ],
        ),
      ]);

      expect(levels.labels, ['Food', 'Small', 'Large', 'Rest']);
      expect(
        [for (final item in levels.items) item.place],
        const [
          StratumChartPlace.slice(1),
          StratumChartPlace.slice(1, part: 0),
          StratumChartPlace.slice(1, part: 2),
          StratumChartPlace.slice(1, part: 2, subpart: 1),
        ],
      );
      expect(levels.item('Food').color, ColorEnum.blue);
    });

    test('a value at zero, below zero, or not finite is no item, and an item '
        'left with no parts has none', () {
      const lost = [0, -1, double.nan, double.infinity];

      expect(
        ChartLevels.of([
          for (final value in lost)
            ChartCategory(label: '$value', value: value, color: ColorEnum.red),
        ]).items,
        isEmpty,
      );
      final levels = ChartLevels.of(
        _madeOf([
          for (final value in lost)
            StratumChartPart(label: '$value', value: value),
        ]),
      );
      expect(levels.labels, ['Food']);
      expect(levels.item('Food').children, isEmpty);
      expect(levels.depth, 1);
    });

    test('categories whose sum overflows are no items', () {
      final levels = ChartLevels.of(const [
        ChartCategory(label: 'A', value: 1e308, color: ColorEnum.red),
        ChartCategory(label: 'B', value: 1e308, color: ColorEnum.blue),
      ]);

      expect(levels.items, isEmpty);
      expect(levels.depth, 1);
    });
  });

  group('the split', () {
    test("parts that miss their item's value by more than a millionth stop a "
        "debug build, and a release build splits the item by the parts' own "
        'shares', () {
      final categories = _madeOf(const [
        StratumChartPart(label: 'Groceries', value: 6),
        StratumChartPart(label: 'Coffee', value: 2),
      ]);

      expect(() => ChartLevels.of(categories), throwsAssertionError);
      final released = ChartLevels.unchecked(categories);
      expect(released.item('Groceries').drawn, closeTo(0.75, 1e-9));
      expect(released.item('Coffee').drawn, closeTo(0.25, 1e-9));
      expect(released.item('Groceries').value, 6);
      expect(released.item('Groceries').share, closeTo(0.6, 1e-9));
    });

    test('a debug build stops on the parts of a part as well', () {
      expect(
        () => ChartLevels.of(
          _spending(
            eatingOut: const [
              StratumChartPart(label: 'Restaurants', value: 2400),
            ],
          ),
        ),
        throwsAssertionError,
      );
    });

    test('parts whose sum overflows stop a debug build, and a release build '
        'drops them', () {
      final categories = _madeOf(const [
        StratumChartPart(label: 'A', value: 1e308),
        StratumChartPart(label: 'B', value: 1e308),
      ], value: 1e308);

      expect(() => ChartLevels.of(categories), throwsAssertionError);
      expect(ChartLevels.unchecked(categories).labels, ['Food']);
    });

    test('a miss of up to a millionth passes', () {
      List<ChartCategory> missingBy(double miss) => _madeOf([
        StratumChartPart(label: 'Groceries', value: 1000000 - miss),
      ], value: 1000000);

      expect(ChartLevels.of(missingBy(0.9)).labels, ['Food', 'Groceries']);
      expect(() => ChartLevels.of(missingBy(1.1)), throwsAssertionError);
      expect(
        ChartLevels.of(
          _madeOf([
            for (final label in ['A', 'B', 'C'])
              StratumChartPart(label: label, value: 0.1),
          ], value: 0.3),
        ).on(1),
        ['A', 'B', 'C'],
      );
    });
  });

  test('reading an item lights it, every one above, and every one below', () {
    expect(_threeLevels.lit('Eating out'), {
      'Food',
      'Eating out',
      'Restaurants',
      'Delivery',
    });
    expect(_threeLevels.lit('Food'), {
      'Food',
      'Groceries',
      'Eating out',
      'Restaurants',
      'Delivery',
      'Coffee',
    });
    expect(_threeLevels.lit('Restaurants'), {
      'Food',
      'Eating out',
      'Restaurants',
    });
  });

  group('step', () {
    test(
      "left and right move along one level over a gap to the next category's "
      'parts',
      () {
        final gap = ChartLevels.of([
          ..._spending(),
          const ChartCategory(label: 'Other', value: 10, color: ColorEnum.pink),
          const ChartCategory(
            label: 'Fun',
            value: 10,
            color: ColorEnum.red,
            parts: [StratumChartPart(label: 'Games', value: 10)],
          ),
        ]);

        expect(gap.after('Coffee', ChartReadStep.right), 'Fuel');
        expect(gap.after('Phone', ChartReadStep.right), 'Games');
        expect(gap.after('Games', ChartReadStep.left), 'Phone');
        expect(gap.after('Games', ChartReadStep.right), 'Games');
      },
    );

    test('down goes to the first part and up to the item it belongs to', () {
      expect(_threeLevels.after('Food', ChartReadStep.down), 'Groceries');
      expect(
        _threeLevels.after('Eating out', ChartReadStep.down),
        'Restaurants',
      );
      expect(_threeLevels.after('Delivery', ChartReadStep.up), 'Eating out');
      expect(_threeLevels.after('Coffee', ChartReadStep.up), 'Food');
    });

    test('with none there the item stays and the key is used', () {
      expect(_threeLevels.after('Coffee', ChartReadStep.down), 'Coffee');
      expect(_threeLevels.after('Travel', ChartReadStep.up), 'Travel');
    });

    test('with nothing read every key starts on the first level', () {
      for (final (step, label) in [
        (ChartReadStep.right, 'Food'),
        (ChartReadStep.up, 'Food'),
        (ChartReadStep.down, 'Food'),
        (ChartReadStep.first, 'Food'),
        (ChartReadStep.left, 'Bills'),
        (ChartReadStep.last, 'Bills'),
      ]) {
        expect(_threeLevels.after(null, step), label, reason: step.name);
      }
    });

    test("home and end stay on the reader's level", () {
      expect(_threeLevels.after('Fuel', ChartReadStep.first), 'Groceries');
      expect(_threeLevels.after('Fuel', ChartReadStep.last), 'Phone');
      expect(
        _threeLevels.after('Delivery', ChartReadStep.first),
        'Restaurants',
      );
    });

    test('on one level, up and down give null', () {
      for (final from in [null, 'Travel']) {
        expect(_oneLevel.after(from, ChartReadStep.up), isNull);
        expect(_oneLevel.after(from, ChartReadStep.down), isNull);
      }
      expect(_oneLevel.after('Travel', ChartReadStep.right), 'Bills');
    });

    test('next and previous follow the outline order', () {
      expect(
        _threeLevels.after('Eating out', ChartReadStep.next),
        'Restaurants',
      );
      expect(_threeLevels.after('Delivery', ChartReadStep.next), 'Coffee');
      expect(_threeLevels.after('Travel', ChartReadStep.previous), 'Coffee');
      expect(_threeLevels.after('Phone', ChartReadStep.next), 'Phone');
    });

    test('with no item every step gives null', () {
      final empty = ChartLevels.of(const []);

      for (final step in ChartReadStep.values) {
        expect(empty.step(null, step), isNull, reason: step.name);
      }
    });
  });
}
