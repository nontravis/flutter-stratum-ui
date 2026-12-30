import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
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
import 'number_text_knobs.dart';
import 'text_and_number_figma_examples.dart';

part 'number_text.stories.g.dart';
part 'number_text.stories.usage.g.dart';

/// A wallet balance, read with its unit.
@UsageExample.show()
Widget _balance(BuildContext context) => const StratumNumberText(
  12500,
  fontSize: FontSize.s36,
  prefix: '฿',
  unitLabel: 'baht',
);

/// A daily change with its sign and arrow.
@UsageExample.show()
Widget _change(BuildContext context) => const StratumNumberText(
  1.25,
  signDisplay: StratumNumberSignDisplay.always,
  textColor: StratumNumberTextColor.positive,
  suffix: '%',
  showTrend: true,
);

/// A price range, read as one phrase.
@UsageExample.show()
Widget _prices(BuildContext context) =>
    const StratumNumberText.range(10000, 20000, decimals: 0, prefix: '฿');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002796-61250',
  ),
  usage: _$usage,
  dos: [
    'Use it when a number is data the reader compares or acts on, such as a '
        'balance, a price, or a daily change.',
    'Turn `isMono` on for amounts in a column or a live value, and keep one '
        'decimal count per column, aligned right.',
    'Turn `showSuffixSpace` on before a unit in letters, such as `BTC`, and '
        'leave it off before `%`.',
    'Turn `isSelectable` on for an amount people copy, such as a balance; a '
        'number in a `SelectionArea` needs no option.',
  ],
  donts: [
    'Show unread items on an icon or tab; use `StratumCounter` instead.',
    'Turn `isSelectable` on inside a button or another control; the number '
        'takes the press.',
    'Show a wallet address, an account number, or a code with it.',
  ],
  accessibility: [
    'A screen reader reads one node, such as `Up 1.25 percent`, with no role.',
    'A positive or negative color always comes with a sign or an arrow.',
    'A hidden amount reads `Amount hidden` and nothing else.',
    'With `isSelectable` a mouse drag selects a part of it, and a double '
        'click, a triple click, or a touch long press selects all of it; the '
        'reading stays the same.',
    'It takes no Tab stop; a focused parent control opens the full-number '
        'tooltip of a compact number.',
    'With reduced motion the rolling digits jump to the new value.',
  ],
);

const meta = Meta(StratumNumberText.new, argsType: NumberTextKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Number text',
  path: CatalogFolder.textAndNumber,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _bahtUnit = SampleText(th: 'บาท', en: 'baht');
const _ownReading = SampleText(th: 'ยอดคงเหลือของคุณ', en: 'Your balance');
const _ownHidden = SampleText(th: 'ซ่อนยอดอยู่', en: 'Balance hidden');
const _ownNoData = SampleText(th: 'ยังไม่มียอด', en: 'Nothing yet');
const _ownLoading = SampleText(th: 'กำลังดึงยอด', en: 'Fetching');
const _ownMinus = SampleText(th: 'ติดลบ', en: 'Negative');
const _ownPlus = SampleText(th: 'บวก', en: 'Positive');
const _ownUp = SampleText(th: 'เพิ่มขึ้น', en: 'Rose');
const _ownDown = SampleText(th: 'ลดลง', en: 'Fell');
const _ownAbout = SampleText(th: 'ประมาณ', en: 'Around');
const _ownPercent = SampleText(th: 'เปอร์เซ็นต์', en: 'per cent');
const _ownRange = SampleText(th: 'จนถึง', en: 'through');

/// `None`, which reads the built-in word, then a word of the app's own.
List<Preset<String>> _wordPresets(SampleText own) => [
  const Preset.none(),
  Preset('Sample', own.of),
];

final _values = <Preset<num>>[
  Preset('Balance', (context) => 12500.75),
  Preset('Loss', (context) => -1250.5),
  Preset('Zero', (context) => 0),
  Preset('Millions', (context) => 1284500),
  const Preset.none(),
];

final _rangeEnds = <Preset<num>>[
  Preset('20,000', (context) => 20000),
  const Preset.none(),
];

final _prefixes = <Preset<String>>[
  Preset('Baht sign', (context) => '฿'),
  const Preset.none(),
];

final _suffixes = <Preset<String>>[
  const Preset.none(),
  Preset('Percent', (context) => '%'),
  Preset('BTC', (context) => 'BTC'),
];

final _numbers = <Preset<String>>[
  Preset('Exact amount', (context) => '90,071,992,547,409'),
  const Preset.none(),
];

final _decimals = <Preset<String>>[
  Preset('Two places', (context) => '.93'),
  const Preset.none(),
];

final _signs = <Preset<StratumNumberSign>>[
  Preset('Plus', (context) => StratumNumberSign.plus),
  Preset('Minus', (context) => StratumNumberSign.minus),
  const Preset.none(),
];

final _unitLabels = _wordPresets(_bahtUnit);
final _semanticsLabels = _wordPresets(_ownReading);
final _hiddenLabels = _wordPresets(_ownHidden);
final _noDataLabels = _wordPresets(_ownNoData);
final _loadingLabels = _wordPresets(_ownLoading);
final _minusLabels = _wordPresets(_ownMinus);
final _plusLabels = _wordPresets(_ownPlus);
final _upLabels = _wordPresets(_ownUp);
final _downLabels = _wordPresets(_ownDown);
final _aboutLabels = _wordPresets(_ownAbout);
final _percentLabels = _wordPresets(_ownPercent);
final _rangeLabels = _wordPresets(_ownRange);

/// A fresh set of knobs: one per constructor param, in constructor order.
NumberTextKnobsArgs _knobs() => NumberTextKnobsArgs(
  value: presetKnob('value', _values),
  prefix: presetKnob('prefix', _prefixes),
  suffix: presetKnob('suffix', _suffixes),
  unitLabel: presetKnob('unitLabel', _unitLabels),
  semanticsLabel: presetKnob('semanticsLabel', _semanticsLabels),
  hiddenLabel: presetKnob('hiddenLabel', _hiddenLabels),
  noDataLabel: presetKnob('noDataLabel', _noDataLabels),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  minusLabel: presetKnob('minusLabel', _minusLabels),
  plusLabel: presetKnob('plusLabel', _plusLabels),
  upLabel: presetKnob('upLabel', _upLabels),
  downLabel: presetKnob('downLabel', _downLabels),
  aboutLabel: presetKnob('aboutLabel', _aboutLabels),
  percentLabel: presetKnob('percentLabel', _percentLabels),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  rangeEnd: presetKnob('rangeEnd', _rangeEnds),
  number: presetKnob('number', _numbers),
  decimal: presetKnob('decimal', _decimals),
  sign: presetKnob('sign', _signs),
  rangeLabel: presetKnob('rangeLabel', _rangeLabels),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
NumberTextKnobsArgs _fixedKnobs() => NumberTextKnobsArgs.fixed(
  value: _values.first,
  prefix: _prefixes.first,
  suffix: _suffixes.first,
  unitLabel: _unitLabels.first,
  semanticsLabel: _semanticsLabels.first,
  hiddenLabel: _hiddenLabels.first,
  noDataLabel: _noDataLabels.first,
  loadingLabel: _loadingLabels.first,
  minusLabel: _minusLabels.first,
  plusLabel: _plusLabels.first,
  upLabel: _upLabels.first,
  downLabel: _downLabels.first,
  aboutLabel: _aboutLabels.first,
  percentLabel: _percentLabels.first,
  customStyle: widgetStylePresets.first,
  rangeEnd: _rangeEnds.first,
  number: _numbers.first,
  decimal: _decimals.first,
  sign: _signs.first,
  rangeLabel: _rangeLabels.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumNumberText _frameChild(BuildContext context, NumberTextKnobsArgs args) =>
    const StratumNumberText(0);

/// [NumberTextKnobsArgs.textColor], or primary while the number would show a
/// positive or negative color with neither a sign nor an arrow, which the
/// component refuses.
StratumNumberTextColor _colorWithCue(
  BuildContext context,
  NumberTextKnobsArgs args,
) {
  final value = args.value.build(context);
  final rangeEnd = args.rangeEnd.build(context);
  final hasCue = switch (args.form) {
    NumberTextForm.value =>
      value != null &&
          (args.showTrend ||
              args.signDisplay == StratumNumberSignDisplay.always ||
              (args.signDisplay == StratumNumberSignDisplay.negativeOnly &&
                  value < 0)),
    NumberTextForm.written => args.sign.build(context) != null,
    NumberTextForm.range =>
      value != null && rangeEnd != null && (value < 0 || rangeEnd < 0),
  };
  return switch (args.textColor) {
    StratumNumberTextColor.positive || StratumNumberTextColor.negative
        when !hasCue =>
      StratumNumberTextColor.primary,
    final color => color,
  };
}

StratumNumberText _playground(BuildContext context, NumberTextKnobsArgs args) {
  final decimals = math.max(0, args.decimals);
  return switch (args.form) {
    NumberTextForm.value => StratumNumberText(
      args.value.build(context),
      decimals: decimals,
      signDisplay: args.signDisplay,
      isCompact: args.isCompact,
      fontSize: args.fontSize,
      textColor: _colorWithCue(context, args),
      prefix: args.prefix.build(context),
      suffix: args.suffix.build(context),
      showSuffixSpace: args.showSuffixSpace,
      showTrend: args.showTrend,
      isApproximate: args.isApproximate,
      isMono: args.isMono,
      isHidden: args.isHidden,
      isRolling: args.isRolling,
      isSelectable: args.isSelectable,
      unitLabel: args.unitLabel.build(context),
      semanticsLabel: args.semanticsLabel.build(context),
      hiddenLabel: args.hiddenLabel.build(context),
      noDataLabel: args.noDataLabel.build(context),
      loadingLabel: args.loadingLabel.build(context),
      minusLabel: args.minusLabel.build(context),
      plusLabel: args.plusLabel.build(context),
      upLabel: args.upLabel.build(context),
      downLabel: args.downLabel.build(context),
      aboutLabel: args.aboutLabel.build(context),
      percentLabel: args.percentLabel.build(context),
      loading: args.loading,
      themeMode: args.themeMode,
      customStyle: args.customStyle.build(context),
    ),
    NumberTextForm.written => StratumNumberText.formatted(
      number: args.number.build(context),
      decimal: args.decimal.build(context),
      sign: args.sign.build(context),
      fontSize: args.fontSize,
      textColor: _colorWithCue(context, args),
      prefix: args.prefix.build(context),
      suffix: args.suffix.build(context),
      showSuffixSpace: args.showSuffixSpace,
      showTrend: args.showTrend,
      isApproximate: args.isApproximate,
      isMono: args.isMono,
      isHidden: args.isHidden,
      isSelectable: args.isSelectable,
      unitLabel: args.unitLabel.build(context),
      semanticsLabel: args.semanticsLabel.build(context),
      hiddenLabel: args.hiddenLabel.build(context),
      noDataLabel: args.noDataLabel.build(context),
      loadingLabel: args.loadingLabel.build(context),
      minusLabel: args.minusLabel.build(context),
      plusLabel: args.plusLabel.build(context),
      upLabel: args.upLabel.build(context),
      downLabel: args.downLabel.build(context),
      aboutLabel: args.aboutLabel.build(context),
      percentLabel: args.percentLabel.build(context),
      loading: args.loading,
      themeMode: args.themeMode,
      customStyle: args.customStyle.build(context),
    ),
    NumberTextForm.range => StratumNumberText.range(
      args.value.build(context),
      args.rangeEnd.build(context),
      decimals: decimals,
      isCompact: args.isCompact,
      fontSize: args.fontSize,
      textColor: _colorWithCue(context, args),
      prefix: args.prefix.build(context),
      suffix: args.suffix.build(context),
      showSuffixSpace: args.showSuffixSpace,
      isApproximate: args.isApproximate,
      isMono: args.isMono,
      isHidden: args.isHidden,
      isSelectable: args.isSelectable,
      unitLabel: args.unitLabel.build(context),
      semanticsLabel: args.semanticsLabel.build(context),
      hiddenLabel: args.hiddenLabel.build(context),
      noDataLabel: args.noDataLabel.build(context),
      loadingLabel: args.loadingLabel.build(context),
      minusLabel: args.minusLabel.build(context),
      aboutLabel: args.aboutLabel.build(context),
      percentLabel: args.percentLabel.build(context),
      rangeLabel: args.rangeLabel.build(context),
      loading: args.loading,
      themeMode: args.themeMode,
      customStyle: args.customStyle.build(context),
    ),
  };
}

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playground,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => VariantsGrid(sections: numberTextVariantSections()),
);

/// The number of an Accessibility scenario: an amount with its unit.
Widget _amount(BuildContext context) => StratumNumberText(
  -12500,
  fontSize: FontSize.s24,
  prefix: '฿',
  unitLabel: _bahtUnit.of(context),
);

const _hiddenState = SampleText(th: 'ซ่อนยอด', en: 'Hidden');
const _missingState = SampleText(th: 'ไม่มีข้อมูล', en: 'Missing');
const _loadingState = SampleText(th: 'กำลังโหลด', en: 'Loading');
const _gainState = SampleText(th: 'กำไร', en: 'Gain');
const _lossState = SampleText(th: 'ขาดทุน', en: 'Loss');
const _newBalance = SampleText(th: 'รับเงินเข้า', en: 'Receive money');

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _amount,
    motionTrigger: MotionTrigger(
      label: _newBalance,
      build: (context, triggered) => StratumNumberText(
        triggered ? 12990 : 12500,
        fontSize: FontSize.s36,
        prefix: '฿',
        isRolling: true,
      ),
    ),
    states: [
      AccessibilityState(
        name: _hiddenState,
        cue: const SampleText(
          th: 'จุดสี่จุดแทนตัวเลข',
          en: 'Four dots in place of the digits',
        ),
        build: (context) =>
            const StratumNumberText(12500, prefix: '฿', isHidden: true),
      ),
      AccessibilityState(
        name: _missingState,
        cue: const SampleText(th: 'ขีดสองขีด "--"', en: 'Two dashes, "--"'),
        build: (context) => const StratumNumberText(null),
      ),
      AccessibilityState(
        name: _loadingState,
        cue: const SampleText(
          th: 'แท่งโครงร่างแทนตัวเลข',
          en: 'A skeleton bar in place of the number',
        ),
        build: (context) => const StratumNumberText(12500, loading: true),
      ),
      AccessibilityState(
        name: _gainState,
        cue: const SampleText(
          th: 'เครื่องหมายบวกและลูกศรขึ้น',
          en: 'A plus sign and an up arrow',
        ),
        build: (context) => const StratumNumberText(
          1.25,
          signDisplay: StratumNumberSignDisplay.always,
          textColor: StratumNumberTextColor.positive,
          suffix: '%',
          showTrend: true,
        ),
      ),
      AccessibilityState(
        name: _lossState,
        cue: const SampleText(
          th: 'เครื่องหมายลบและลูกศรลง',
          en: 'A minus sign and a down arrow',
        ),
        build: (context) => const StratumNumberText(
          -1.25,
          signDisplay: StratumNumberSignDisplay.always,
          textColor: StratumNumberTextColor.negative,
          suffix: '%',
          showTrend: true,
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: numberTextFigmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
