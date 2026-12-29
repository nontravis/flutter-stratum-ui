import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_mark.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/trend_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'chart_figma_examples.dart';
import 'trend_text_knobs.dart';

part 'trend_text.stories.g.dart';
part 'trend_text.stories.usage.g.dart';

/// Costs that rose, which is bad news.
@UsageExample.show()
Widget _costsRose(BuildContext context) => const StratumTrendText(
  number: StratumNumberText(8, suffix: '%', decimals: 0),
  values: [32, 41, 39, 47, 56],
  note: 'vs last month',
  trendColor: StratumTrendColor.negative,
);

/// The one change that must stand out, with an arrow in its badge.
@UsageExample.show()
Widget _standsOut(BuildContext context) => const StratumTrendText(
  number: StratumNumberText(10, suffix: '%', decimals: 0),
  mark: StratumTrendMark.arrow,
  note: 'vs last month',
  trendColor: StratumTrendColor.positive,
  style: StratumTrendTextStyle.filled,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002796-68857',
  ),
  usage: _$usage,
  dos: [
    'Put it under or beside a main number, when the reader asks whether it is '
        'better than before.',
    'Set the color by what the change means: costs that rise are negative.',
    'Name the period compared with in `note`, such as `vs last month`.',
    'Use `subtle` on a card, `ghost` in lists and tables, and `filled` for the '
        'one change that must stand out.',
  ],
  donts: [
    'Use it when only the shape matters, such as in a table column; use '
        '`StratumSparkline`.',
    'Write `0%` for a missing earlier period, since zero means nothing '
        'changed; give no number.',
  ],
  accessibility: [
    'A screen reader reads one phrase, such as `Up 10 percent, vs last '
        'month`; the mark and the badge are silent.',
    'The sign tells a rise from a fall without the color; a zero is neutral.',
    'The line takes no focus, pointer, or key.',
    'The note wraps when large text leaves it no room.',
    'With reduced motion the loading shimmer stops.',
  ],
);

const meta = Meta(StratumTrendText.new, argsType: TrendTextKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Trend text',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _gain = StratumNumberText(10, decimals: 0, suffix: '%');
const _loss = StratumNumberText(-10, decimals: 0, suffix: '%');
const _zero = StratumNumberText(0, decimals: 0, suffix: '%');
const _missing = StratumNumberText(null);

final _numbers = <RequiredPreset<StratumNumberText>>[
  RequiredPreset('Gain', (context) => _gain),
  RequiredPreset('Loss', (context) => _loss),
  RequiredPreset('Zero', (context) => _zero),
  RequiredPreset(
    'Written by the app',
    (context) => const StratumNumberText.formatted(
      number: '1,250',
      decimal: '.75',
      sign: StratumNumberSign.plus,
      prefix: '฿',
    ),
  ),
  RequiredPreset(
    'Hidden',
    (context) => const StratumNumberText(1250, prefix: '฿', isHidden: true),
  ),
  RequiredPreset('No data', (context) => _missing),
];

final _values = <RequiredPreset<List<num>>>[
  RequiredPreset('Rising', (context) => risingValues),
  RequiredPreset('Falling', (context) => fallingValues),
  RequiredPreset('Steady', (context) => steadyValues),
  RequiredPreset('No value', (context) => const []),
];

final _notes = <Preset<String>>[
  Preset('Last month', vsLastMonth.of),
  Preset(
    'Long',
    const SampleText(
      th: 'เทียบกับช่วงเดียวกันของปีก่อน',
      en: 'vs the same period of last year',
    ).of,
  ),
  const Preset.none(),
];

final _semanticsLabels = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    const SampleText(
      th: 'ดีกว่าเดือนก่อน 10 เปอร์เซ็นต์',
      en: '10 percent better than last month',
    ).of,
  ),
];

final _fontSizes = <RequiredPreset<FontSize>>[
  RequiredPreset('14', (context) => FontSize.s14),
  RequiredPreset('12', (context) => FontSize.s12),
  RequiredPreset('10', (context) => FontSize.s10),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
TrendTextKnobsArgs _knobs() => TrendTextKnobsArgs(
  number: requiredPresetKnob('number', _numbers),
  values: requiredPresetKnob('values', _values),
  note: presetKnob('note', _notes),
  semanticsLabel: presetKnob('semanticsLabel', _semanticsLabels),
  fontSize: requiredPresetKnob('fontSize', _fontSizes),
  customStyle: presetKnob('customStyle', widgetStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TrendTextKnobsArgs _fixedKnobs() => TrendTextKnobsArgs.fixed(
  number: _numbers.first,
  values: _values.first,
  note: _notes.first,
  semanticsLabel: _semanticsLabels.first,
  fontSize: _fontSizes.first,
  customStyle: widgetStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTrendText _frameChild(BuildContext context, TrendTextKnobsArgs args) =>
    const StratumTrendText(number: _gain);

/// What the Figma `state` property of a variant says.
enum _State {
  normal('NORMAL'),
  noData('NO_DATA'),
  loading('LOADING');

  const _State(this.figmaName);

  final String figmaName;
}

/// One variant of the Figma `TrendText` set.
class _Variant {
  const _Variant(this.style, this.size, this.color, this.state, this.nodeId);

  final StratumTrendTextStyle style;
  final FontSize size;
  final StratumTrendColor color;
  final _State state;
  final String nodeId;

  /// The frame hugs its content in Figma, so the cell does too: at a fixed
  /// width the larger text of a wide window would wrap the note.
  VariantCell cell() => VariantCell(
    caption:
        '🕶️ style=${style.name.toUpperCase()}, '
        '📐 size=${size.value.toInt()}, '
        '🌈 color=${color.name.toUpperCase()}, '
        '🚦 state=${state.figmaName} · $nodeId',
    child: RowLayout(
      scroll: const Scroll(),
      children: [
        Builder(
          builder: (context) => StratumTrendText(
            number: switch (color) {
              _ when state == _State.noData => _missing,
              StratumTrendColor.positive => _gain,
              StratumTrendColor.negative => _loss,
              StratumTrendColor.neutral => _zero,
            },
            values: switch (color) {
              StratumTrendColor.positive => risingValues,
              StratumTrendColor.negative => fallingValues,
              StratumTrendColor.neutral => steadyValues,
            },
            note: vsLastMonth.of(context),
            trendColor: color,
            fontSize: size,
            style: style,
            loading: state == _State.loading,
          ),
        ),
      ],
    ),
  );
}

const _variants = <_Variant>[
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s14,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:68701',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s14,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:68717',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s14,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:68733',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s14,
    StratumTrendColor.neutral,
    _State.noData,
    '40002796:68745',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s14,
    StratumTrendColor.positive,
    _State.loading,
    '40002796:68750',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s12,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:68753',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s12,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:68769',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s12,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:68785',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s12,
    StratumTrendColor.neutral,
    _State.noData,
    '40002796:68797',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s12,
    StratumTrendColor.positive,
    _State.loading,
    '40002796:68802',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s10,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:68805',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s10,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:68821',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s10,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:68837',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s10,
    StratumTrendColor.neutral,
    _State.noData,
    '40002796:68849',
  ),
  _Variant(
    StratumTrendTextStyle.ghost,
    FontSize.s10,
    StratumTrendColor.positive,
    _State.loading,
    '40002796:68854',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s14,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:74149',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s14,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:74175',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s14,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:74201',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s14,
    StratumTrendColor.neutral,
    _State.noData,
    '40002796:74125',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s14,
    StratumTrendColor.positive,
    _State.loading,
    '40002796:74130',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s12,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:74227',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s12,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:74253',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s12,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:74279',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s12,
    StratumTrendColor.neutral,
    _State.noData,
    '40002796:74133',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s12,
    StratumTrendColor.positive,
    _State.loading,
    '40002796:74138',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s10,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:74305',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s10,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:74331',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s10,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:74357',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s10,
    StratumTrendColor.neutral,
    _State.noData,
    '40002796:74141',
  ),
  _Variant(
    StratumTrendTextStyle.subtle,
    FontSize.s10,
    StratumTrendColor.positive,
    _State.loading,
    '40002796:74146',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s14,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:72549',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s14,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:72577',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s14,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:72605',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s14,
    StratumTrendColor.neutral,
    _State.noData,
    '40002802:25155',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s14,
    StratumTrendColor.positive,
    _State.loading,
    '40002802:25179',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s12,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:72629',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s12,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:72657',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s12,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:72685',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s12,
    StratumTrendColor.neutral,
    _State.noData,
    '40002802:25159',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s12,
    StratumTrendColor.positive,
    _State.loading,
    '40002802:25181',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s10,
    StratumTrendColor.positive,
    _State.normal,
    '40002796:72709',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s10,
    StratumTrendColor.negative,
    _State.normal,
    '40002796:72737',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s10,
    StratumTrendColor.neutral,
    _State.normal,
    '40002796:72765',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s10,
    StratumTrendColor.neutral,
    _State.noData,
    '40002802:25163',
  ),
  _Variant(
    StratumTrendTextStyle.filled,
    FontSize.s10,
    StratumTrendColor.positive,
    _State.loading,
    '40002802:25183',
  ),
];

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumTrendText(
    number: args.number.valueOf(context),
    values: args.values.valueOf(context),
    mark: args.mark,
    note: args.note.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    trendColor: args.trendColor,
    fontSize: args.fontSize.valueOf(context),
    style: args.style,
    loading: args.loading,
    themeMode: args.themeMode,
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => VariantsGrid(
    sections: [
      for (final style in StratumTrendTextStyle.values)
        VariantSection(
          title: style.name.toUpperCase(),
          cells: [
            for (final variant in _variants)
              if (variant.style == style) variant.cell(),
          ],
        ),
    ],
  ),
);

/// The trend of an Accessibility scenario: a gain with its line and note.
Widget _gained(BuildContext context) => StratumTrendText(
  number: _gain,
  values: risingValues,
  note: vsLastMonth.of(context),
  trendColor: StratumTrendColor.positive,
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _gained,
    states: [
      AccessibilityState(
        name: const SampleText(th: 'เพิ่มขึ้น', en: 'Rise'),
        cue: const SampleText(th: 'เครื่องหมายบวก', en: 'A plus sign'),
        build: _gained,
      ),
      AccessibilityState(
        name: const SampleText(th: 'ลดลง', en: 'Fall'),
        cue: const SampleText(
          th: 'เครื่องหมายลบและลูกศรลง',
          en: 'A minus sign and a down arrow',
        ),
        build: (context) => StratumTrendText(
          number: _loss,
          mark: StratumTrendMark.arrow,
          note: vsLastMonth.of(context),
          trendColor: StratumTrendColor.negative,
          style: StratumTrendTextStyle.subtle,
        ),
      ),
      AccessibilityState(
        name: const SampleText(th: 'ไม่มีข้อมูล', en: 'Missing'),
        cue: const SampleText(th: 'ขีดสองขีด "--"', en: 'Two dashes, "--"'),
        build: (context) =>
            StratumTrendText(number: _missing, note: vsLastMonth.of(context)),
      ),
      AccessibilityState(
        name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
        cue: const SampleText(
          th: 'แท่งโครงร่างแทนทั้งบรรทัด',
          en: 'A skeleton bar in place of the line',
        ),
        build: (context) =>
            const StratumTrendText(number: _gain, loading: true),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: trendTextExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
