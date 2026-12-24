import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_horizontal_slider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'horizontal_slider_knobs.dart';
import 'slider_presets.dart';

part 'horizontal_slider.stories.g.dart';
part 'horizontal_slider.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumHorizontalSlider(label: 'Volume', value: 40, onChanged: (value) {});

@UsageExample.show()
Widget _rangeExample(BuildContext context) => StratumHorizontalSlider.range(
  label: 'Price',
  startValue: 50,
  endValue: 300,
  maximum: 500,
  onChanged: (values) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55748-53950',
  ),
  usage: _$usage,
  dos: [
    'Use it when the place on a scale says more than the number, such as volume, price, or an age.',
    'Use the range form to set a lower and an upper limit together.',
    'Write the label as a short noun phrase in sentence case, and the boundary labels as the real limits with units.',
    'Keep the helper text to one line on what the setting changes, not on how '
        'to drag.',
  ],
  donts: [
    'Use it when people know the exact number; use a number field, alone or beside the slider.',
    'Use it for a top to bottom scale; use the vertical slider.',
    'Put it in a player or another control with its own text; use the horizontal track.',
  ],
  accessibility: [
    'The label names the slider; `semanticLabel` replaces it, and one of the two is required.',
    'Ticks and tick labels are skipped by a screen reader.',
    'Each handle is one slider with a name, a value, and actions to raise '
        'and lower it.',
    'Tab reaches each handle as one stop, the start handle first; the arrow '
        'keys move it by a step, Page Up and Page Down by ten, and Home and '
        'End to the ends.',
    'A tap on the rail moves the nearest handle there, so a drag is never '
        'the only way; the touch area reaches past the drawn track.',
    'A disabled slider fades as a whole, takes no input and no Tab stop, '
        'and shows the forbidden cursor.',
    'The glide to a new value jumps when motion is reduced.',
  ],
);

const meta = Meta(
  StratumHorizontalSlider.new,
  argsType: HorizontalSliderKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Horizontal slider',
  path: CatalogFolder.sliderAndRange,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// helpers that switch them and the range form.
HorizontalSliderKnobsArgs _knobs() => HorizontalSliderKnobsArgs(
  label: presetKnob('label', sliderLabels),
  helperText: presetKnob('helperText', sliderHelperTexts),
  minLabel: presetKnob('minLabel', sliderMinLabels),
  maxLabel: presetKnob('maxLabel', sliderMaxLabels),
  tickLabels: presetKnob('tickLabels', sliderTickLabels),
  value: handleArg('value', 50),
  valueText: presetKnob('valueText', sliderValueTexts),
  semanticLabel: presetKnob('semanticLabel', sliderSemanticLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: sliderSizes),
  customWidth: presetKnob('customWidth', sliderLengthPresets),
  customHeight: presetKnob('customHeight', sliderThicknessPresets),
  customStyle: presetKnob('customStyle', horizontalSliderCustomStylePresets),
  metrics: presetKnob('metrics', sliderMetricsPresets),
  startValue: handleArg('startValue', 25),
  endValue: handleArg('endValue', 75),
  minimumName: presetKnob('minimumName', sliderMinimumNames),
  maximumName: presetKnob('maximumName', sliderMaximumNames),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
HorizontalSliderKnobsArgs _fixedKnobs() => HorizontalSliderKnobsArgs.fixed(
  label: sliderLabels.first,
  helperText: sliderHelperTexts.first,
  minLabel: sliderMinLabels.first,
  maxLabel: sliderMaxLabels.first,
  tickLabels: sliderTickLabels.first,
  valueText: sliderValueTexts.first,
  semanticLabel: sliderSemanticLabels.first,
  customWidth: sliderLengthPresets.first,
  customHeight: sliderThicknessPresets.first,
  customStyle: horizontalSliderCustomStylePresets.first,
  metrics: sliderMetricsPresets.first,
  minimumName: sliderMinimumNames.first,
  maximumName: sliderMaximumNames.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumHorizontalSlider _frameChild(
  BuildContext context,
  HorizontalSliderKnobsArgs args,
) => const StratumHorizontalSlider(value: 50, semanticLabel: 'Volume');

/// The Playground's slider for the knobs in [args], at [values]; with no
/// callbacks it only shows them.
StratumHorizontalSlider _playgroundSlider(
  BuildContext context,
  HorizontalSliderKnobsArgs args, {
  required RangeValues values,
  required ValueChanged<RangeValues>? onChanged,
  required ValueChanged<RangeValues>? onChangeEnd,
}) {
  final scale = SliderKnobScale(args.minimum, args.maximum, args.step);
  final label = args.label.build(context);
  final semantic = args.semanticLabel.build(context);
  final name = semantic ?? (label == null ? sliderName.of(context) : null);
  if (args.range) {
    final held = scale.holdRange(values);
    return StratumHorizontalSlider.range(
      label: label,
      helperText: args.helperText.build(context),
      minLabel: args.minLabel.build(context),
      maxLabel: args.maxLabel.build(context),
      minMaxPosition: args.minMaxPosition,
      showTickMark: args.showTickMark,
      tickLabels: args.tickLabels.build(context),
      startValue: held.start,
      endValue: held.end,
      minimum: scale.minimum,
      maximum: scale.maximum,
      step: scale.step,
      colored: args.colored,
      valueText: args.valueText.build(context),
      minimumName: args.minimumName.build(context),
      maximumName: args.maximumName.build(context),
      showTooltip: args.showTooltip,
      semanticLabel: name,
      size: args.size,
      customWidth: args.customWidth.build(context),
      customHeight: args.customHeight.build(context),
      disabled: args.disabled,
      themeMode: args.themeMode,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      customStyle: args.customStyle.build(context),
      metrics: args.metrics.build(context),
    );
  }
  return StratumHorizontalSlider(
    label: label,
    helperText: args.helperText.build(context),
    minLabel: args.minLabel.build(context),
    maxLabel: args.maxLabel.build(context),
    minMaxPosition: args.minMaxPosition,
    showTickMark: args.showTickMark,
    tickLabels: args.tickLabels.build(context),
    value: scale.hold(values.end),
    minimum: scale.minimum,
    maximum: scale.maximum,
    step: scale.step,
    colored: args.colored,
    valueText: args.valueText.build(context),
    showTooltip: args.showTooltip,
    semanticLabel: name,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    onChanged: onChanged == null
        ? null
        : (value) => onChanged(RangeValues(values.start, value)),
    onChangeEnd: onChangeEnd == null
        ? null
        : (value) => onChangeEnd(RangeValues(values.start, value)),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  );
}

/// The values the knobs ask the story to start at.
RangeValues _asked(HorizontalSliderKnobsArgs args) => args.range
    ? RangeValues(args.startValue, args.endValue)
    : RangeValues(args.startValue, args.value);

/// The Playground's stage: a host that keeps the values the user picks until a
/// knob changes them, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  HorizontalSliderKnobsArgs args,
) => playgroundSetup(
  context,
  SliderHeld(
    initial: _asked(args),
    builder: (context, values, hold) {
      final changed = reportValue<RangeValues>(context, 'onChanged');
      final ended = reportValue<RangeValues>(context, 'onChangeEnd');
      return _playgroundSlider(
        context,
        args,
        values: values,
        onChanged: args.selectable
            ? (next) {
                hold(next);
                changed(next);
              }
            : null,
        onChangeEnd: args.selectable ? ended : null,
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundSlider(
    context,
    args,
    values: _asked(args),
    onChanged: null,
    onChangeEnd: null,
  ),
);

/// The variants of the Figma set, in its order.
const _variants = [
  SliderVariant(
    '55748:53940',
    WidgetSize.large,
    position: StratumSliderMinMaxPosition.none,
  ),
  SliderVariant(
    '55748:55263',
    WidgetSize.large,
    disabled: true,
    position: StratumSliderMinMaxPosition.none,
  ),
  SliderVariant(
    '55748:54648',
    WidgetSize.medium,
    position: StratumSliderMinMaxPosition.none,
  ),
  SliderVariant(
    '55748:55281',
    WidgetSize.medium,
    disabled: true,
    position: StratumSliderMinMaxPosition.none,
  ),
  SliderVariant(
    '55748:54878',
    WidgetSize.small,
    position: StratumSliderMinMaxPosition.none,
  ),
  SliderVariant(
    '55748:55299',
    WidgetSize.small,
    disabled: true,
    position: StratumSliderMinMaxPosition.none,
  ),
  SliderVariant(
    '55748:53951',
    WidgetSize.large,
    position: StratumSliderMinMaxPosition.top,
  ),
  SliderVariant(
    '55748:55317',
    WidgetSize.large,
    disabled: true,
    position: StratumSliderMinMaxPosition.top,
  ),
  SliderVariant(
    '55748:54666',
    WidgetSize.medium,
    position: StratumSliderMinMaxPosition.top,
  ),
  SliderVariant(
    '55748:55338',
    WidgetSize.medium,
    disabled: true,
    position: StratumSliderMinMaxPosition.top,
  ),
  SliderVariant(
    '55748:54896',
    WidgetSize.small,
    position: StratumSliderMinMaxPosition.top,
  ),
  SliderVariant(
    '55748:55359',
    WidgetSize.small,
    disabled: true,
    position: StratumSliderMinMaxPosition.top,
  ),
  SliderVariant(
    '55748:54263',
    WidgetSize.large,
    position: StratumSliderMinMaxPosition.bottom,
  ),
  SliderVariant(
    '55748:55380',
    WidgetSize.large,
    disabled: true,
    position: StratumSliderMinMaxPosition.bottom,
  ),
  SliderVariant(
    '55748:54687',
    WidgetSize.medium,
    position: StratumSliderMinMaxPosition.bottom,
  ),
  SliderVariant(
    '55748:55401',
    WidgetSize.medium,
    disabled: true,
    position: StratumSliderMinMaxPosition.bottom,
  ),
  SliderVariant(
    '55748:54917',
    WidgetSize.small,
    position: StratumSliderMinMaxPosition.bottom,
  ),
  SliderVariant(
    '55748:55422',
    WidgetSize.small,
    disabled: true,
    position: StratumSliderMinMaxPosition.bottom,
  ),
  SliderVariant(
    '55748:54041',
    WidgetSize.large,
    position: StratumSliderMinMaxPosition.leftRight,
  ),
  SliderVariant(
    '55748:55443',
    WidgetSize.large,
    disabled: true,
    position: StratumSliderMinMaxPosition.leftRight,
  ),
  SliderVariant(
    '55748:54708',
    WidgetSize.medium,
    position: StratumSliderMinMaxPosition.leftRight,
  ),
  SliderVariant(
    '55748:55465',
    WidgetSize.medium,
    disabled: true,
    position: StratumSliderMinMaxPosition.leftRight,
  ),
  SliderVariant(
    '55748:54938',
    WidgetSize.small,
    position: StratumSliderMinMaxPosition.leftRight,
  ),
  SliderVariant(
    '55748:55487',
    WidgetSize.small,
    disabled: true,
    position: StratumSliderMinMaxPosition.leftRight,
  ),
];

/// The frame widths of the set: the labels beside the track make it wider.
const _frameWidth = 280.0;
const _sideLabelFrameWidth = 431.0;

/// The slider of [variant] with the content its default instance shows.
Widget _drawn(SliderVariant variant) => StratumHorizontalSlider(
  label: 'Label',
  helperText: 'Hint is a helpful description',
  minLabel: 'Min value',
  maxLabel: 'Max value',
  minMaxPosition: variant.position!,
  value: 50,
  size: variant.size,
  disabled: variant.disabled,
);

/// One cell of [variant], at its frame width; one wider than the window
/// scrolls inside its section.
VariantCell _cell(SliderVariant variant) {
  final side = variant.position == StratumSliderMinMaxPosition.leftRight;
  final sized = ContainerLayout(
    style: WidgetStyle(width: side ? _sideLabelFrameWidth : _frameWidth),
    child: _drawn(variant),
  );
  return VariantCell(
    caption: variant.caption,
    child: side ? RowLayout(scroll: const Scroll(), children: [sized]) : sized,
  );
}

/// Every variant of the set, one section per boundary label position.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final position in StratumSliderMinMaxPosition.values)
      VariantSection(
        title: position.name,
        cells: [
          for (final variant in _variants)
            if (variant.position == position) _cell(variant),
        ],
      ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The component at its defaults that moves, for the Accessibility
/// scenarios.
Widget _interactive(BuildContext context) => heldSlider(
  50,
  (context, value, onChanged) => StratumHorizontalSlider(
    value: value,
    label: sliderName.of(context),
    showTooltip: true,
    onChanged: onChanged,
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีจุดหยุดของ Tab',
      en: 'Half opacity and no Tab stop',
    ),
    build: (context) => StratumHorizontalSlider(
      value: 50,
      label: sliderName.of(context),
      disabled: true,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ช่วงค่า', en: 'Range'),
    cue: const SampleText(
      th: 'ปุ่มเลื่อนสองปุ่ม และแถบเติมอยู่ระหว่างกลาง',
      en: 'Two handles with the fill between them',
    ),
    build: (context) => StratumHorizontalSlider.range(
      startValue: 25,
      endValue: 75,
      label: sliderName.of(context),
    ),
  ),
];

final _valueTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เปลี่ยนค่าเป็น 75',
    en: 'Change the value to 75',
  ),
  build: (context, triggered) => StratumHorizontalSlider(
    value: triggered ? 75 : 25,
    label: sliderName.of(context),
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _interactive,
    motionTrigger: _valueTrigger,
    states: _contrastStates,
    gestureAlternatives: const [railAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _weight = SampleText(th: 'น้ำหนัก', en: 'Weight');
const _pounds = SampleText(th: 'ปอนด์', en: 'lbs');
const _weightHelp = SampleText(
  th: 'น้ำหนักพัสดุของคุณ',
  en: 'Your package weight.',
);
const _subscribers = SampleText(
  th: 'ผู้ติดตามทั้งหมด',
  en: 'Total subscribers',
);
const _frequencyName = SampleText(th: 'ความถี่', en: 'Frequency');
const _frequencyWords = [
  SampleText(th: 'ทุกวัน', en: 'Daily'),
  SampleText(th: 'ทุกสัปดาห์', en: 'Weekly'),
  SampleText(th: 'ทุกเดือน', en: 'Monthly'),
  SampleText(th: 'ไม่เคย', en: 'Never'),
];
const _tip = SampleText(th: 'ทิปบริการ Stratum', en: 'Tip Stratum services');
const _price = SampleText(th: 'ราคา', en: 'Price');

/// What one percent of a tip costs.
const _dollarsPerTipPercent = 0.05;

/// The thousands separators of [value], such as `8,000`.
String _grouped(double value) => value.round().toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+$)'),
  (match) => ',',
);

/// The five Figma examples, in the order of the component's examples table.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'A package weight',
    build: (context) => heldSlider(
      75,
      (context, value, onChanged) => StratumHorizontalSlider(
        label:
            '${_weight.of(context)}: ${value.round()} ${_pounds.of(context)}',
        helperText: _weightHelp.of(context),
        value: value,
        showTooltip: true,
        valueText: (value) => '${value.round()} ${_pounds.of(context)}',
        onChanged: onChanged,
      ),
    ),
  ),
  (
    caption: 'Subscribers of a plan',
    build: (context) => heldSlider(
      8000,
      (context, value, onChanged) => StratumHorizontalSlider(
        label: '${_subscribers.of(context)}: ${_grouped(value)}',
        minLabel: '100',
        maxLabel: '10,000',
        minMaxPosition: StratumSliderMinMaxPosition.leftRight,
        value: value,
        minimum: 100,
        maximum: 10000,
        showTickMark: false,
        onChanged: onChanged,
      ),
    ),
  ),
  (
    caption: 'How often to send',
    build: (context) => heldSlider(
      1,
      (context, value, onChanged) => StratumHorizontalSlider(
        tickLabels: [for (final word in _frequencyWords) word.of(context)],
        value: value,
        maximum: 3,
        step: 1,
        colored: false,
        semanticLabel: _frequencyName.of(context),
        valueText: (value) => _frequencyWords[value.round()].of(context),
        onChanged: onChanged,
      ),
    ),
  ),
  (
    caption: 'A tip',
    build: (context) => heldSlider(
      15,
      (context, value, onChanged) => StratumHorizontalSlider(
        label: _tip.of(context),
        minLabel: '0%',
        maxLabel: '30%',
        minMaxPosition: StratumSliderMinMaxPosition.bottom,
        value: value,
        maximum: 30,
        showTooltip: true,
        valueText: (value) =>
            '\$${(value * _dollarsPerTipPercent).toStringAsFixed(2)}',
        showTickMark: false,
        onChanged: onChanged,
      ),
    ),
  ),
  (
    caption: 'A price range',
    build: (context) => SliderHeld(
      initial: const RangeValues(50, 300),
      builder: (context, values, hold) => StratumHorizontalSlider.range(
        label: _price.of(context),
        minLabel: r'$0',
        maxLabel: r'$500',
        minMaxPosition: StratumSliderMinMaxPosition.bottom,
        startValue: values.start,
        endValue: values.end,
        maximum: 500,
        showTickMark: false,
        onChanged: hold,
      ),
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
