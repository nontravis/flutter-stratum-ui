import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_dot_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'status_indicator_knobs.dart';

part 'status_indicator.stories.g.dart';
part 'status_indicator.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumStatusIndicator(label: 'Online', color: ColorEnum.green);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55651-42509',
  ),
  usage: _$usage,
  dos: [
    'Name the status in one or two words of sentence case, such as `Online` '
        'or `Payment failed`.',
    'Give each status its own word, even when two statuses share a hue.',
    'Pick the hue from one set across the app, so green always means the '
        'same thing.',
  ],
  donts: [
    'Ring an avatar with the signal; the avatar status ring takes that.',
    'Repeat a status that nearby text already names; the status dot takes '
        'that.',
  ],
  accessibility: [
    'A screen reader reads the label; the dot is decorative and hidden, so '
        'the status is not read twice.',
    'The label names the status, so color never carries the meaning alone.',
    'The indicator takes no focus and no tap, so it adds no Tab stop.',
    'A long label wraps at 200% text scale unless `maxLines` limits it.',
  ],
);

const meta = Meta(
  StratumStatusIndicator.new,
  argsType: StatusIndicatorKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Status indicator',
  path: CatalogFolder.badgesAndTags,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _online = SampleText(th: 'ออนไลน์', en: 'Online');
const _away = SampleText(th: 'ไม่อยู่', en: 'Away');
const _offline = SampleText(th: 'ออฟไลน์', en: 'Offline');
const _failed = SampleText(th: 'ชำระเงินไม่สำเร็จ', en: 'Payment failed');
const _long = SampleText(
  th: 'กำลังรอการอนุมัติจากผู้จัดการฝ่ายบัญชีและฝ่ายกฎหมายของบริษัท',
  en: 'Waiting for approval from the accounting and legal managers',
);

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Short', (context) => _online.of(context)),
  RequiredPreset('Two words', (context) => _failed.of(context)),
  RequiredPreset('Long', (context) => _long.of(context)),
];

final _styles = <Preset<StratumChipStyle>>[
  const Preset.none(),
  Preset(
    'Square',
    (context) => StratumChipStyle(
      box: WidgetStyle(
        borderRadius: BorderRadius.circular(context.theme.radius.sm),
      ),
    ),
  ),
  Preset(
    'Brand label',
    (context) =>
        StratumChipStyle(labelColor: context.theme.color.text.color.brand),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
StatusIndicatorKnobsArgs _knobs() => StatusIndicatorKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
  ),
  customHeight: presetKnob('customHeight', statusIndicatorCustomHeightPresets),
  customWidth: presetKnob('customWidth', statusIndicatorCustomWidthPresets),
  metrics: presetKnob('metrics', statusIndicatorMetricsPresets),
  statusDotMetrics: presetKnob(
    'statusDotMetrics',
    statusIndicatorDotMetricsPresets,
  ),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
StatusIndicatorKnobsArgs _fixedKnobs() => StatusIndicatorKnobsArgs.fixed(
  label: _labels.first,
  customHeight: statusIndicatorCustomHeightPresets.first,
  customWidth: statusIndicatorCustomWidthPresets.first,
  metrics: statusIndicatorMetricsPresets.first,
  statusDotMetrics: statusIndicatorDotMetricsPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumStatusIndicator _frameChild(
  BuildContext context,
  StatusIndicatorKnobsArgs args,
) => const StratumStatusIndicator(label: 'Status');

/// The indicator of an Accessibility scenario: a labeled green status.
Widget _labeled(BuildContext context) =>
    StratumStatusIndicator(label: _online.of(context));

/// The sizes the Variants story draws at each dot position.
const _sizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The Variants story: each variant at each dot position and size, then every
/// hue.
Widget _variantsGrid(BuildContext context) {
  final label = _online.of(context);
  return VariantsGrid(
    sections: [
      for (final variant in StratumStatusIndicatorVariant.values)
        for (final position in StratumDotPosition.values)
          VariantSection(
            title: '${variant.name} ${position.name}',
            cells: [
              for (final size in _sizes)
                VariantCell(
                  caption: size.name,
                  child: StratumStatusIndicator(
                    label: label,
                    variant: variant,
                    dotPosition: position,
                    size: size,
                  ),
                ),
            ],
          ),
      VariantSection(
        title: 'color',
        cells: [
          for (final color in ColorEnum.values)
            VariantCell(
              caption: color.name,
              child: StratumStatusIndicator(label: label, color: color),
            ),
        ],
      ),
    ],
  );
}

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumStatusIndicator(
    label: args.label.valueOf(context),
    variant: args.variant,
    color: args.color,
    dotPosition: args.dotPosition,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    maxLines: args.maxLines,
    metrics: args.metrics.build(context),
    statusDotMetrics: args.statusDotMetrics.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _labeled,
    states: [
      AccessibilityState(
        name: _online,
        cue: const SampleText(
          th: 'คำว่าออนไลน์ข้างจุดสีเขียว',
          en: 'The word Online beside a green dot',
        ),
        build: (context) => StratumStatusIndicator(label: _online.of(context)),
      ),
      AccessibilityState(
        name: _away,
        cue: const SampleText(
          th: 'คำว่าไม่อยู่ข้างจุดสีเหลืองอำพัน',
          en: 'The word Away beside an amber dot',
        ),
        build: (context) => StratumStatusIndicator(
          label: _away.of(context),
          color: ColorEnum.amber,
        ),
      ),
      AccessibilityState(
        name: _failed,
        cue: const SampleText(
          th: 'คำว่าชำระเงินไม่สำเร็จข้างจุดสีแดง',
          en: 'The words Payment failed beside a red dot',
        ),
        build: (context) => StratumStatusIndicator(
          label: _failed.of(context),
          color: ColorEnum.red,
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _settingsScenario = 'Settings - connection status';
const _orderScenario = 'Online store - order status';
const _supportScenario = 'Help desk - agent availability';

const _settingsTitle = SampleText(th: 'การเชื่อมต่อ', en: 'Connection');
const _orderOne = SampleText(th: 'คำสั่งซื้อ #1042', en: 'Order #1042');
const _orderTwo = SampleText(th: 'คำสั่งซื้อ #1043', en: 'Order #1043');
const _orderThree = SampleText(th: 'คำสั่งซื้อ #1044', en: 'Order #1044');
const _paid = SampleText(th: 'ชำระเงินแล้ว', en: 'Paid');
const _shipping = SampleText(th: 'กำลังจัดส่ง', en: 'Shipping');
const _supportTitle = SampleText(th: 'ทีมดูแลลูกค้า', en: 'Support team');
const _busy = SampleText(th: 'ไม่ว่าง', en: 'Busy');

/// A surface the scene draws its rows on.
Widget _card(BuildContext context, {required List<Widget> children}) =>
    ContainerLayout(
      style: WidgetStyle(
        backgroundColor: context.theme.color.background.defaults.surface,
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        padding: SpaceDirectional.insetAll(context.theme.space.md),
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: children,
      ),
    );

Widget _settingsScene(BuildContext context) => _card(
  context,
  children: [
    Text(_settingsTitle.of(context)),
    StratumStatusIndicator(label: _online.of(context)),
  ],
);

/// One order and its one status.
Widget _orderRow(
  BuildContext context, {
  required SampleText order,
  required StratumStatusIndicator status,
}) => WrapLayout(
  crossAxisAlignment: WrapCrossAlignment.center,
  gap: 12,
  runGap: 4,
  children: [Text(order.of(context)), status],
);

Widget _orderScene(BuildContext context) => _card(
  context,
  children: [
    _orderRow(
      context,
      order: _orderOne,
      status: StratumStatusIndicator(label: _paid.of(context)),
    ),
    _orderRow(
      context,
      order: _orderTwo,
      status: StratumStatusIndicator(
        label: _shipping.of(context),
        color: ColorEnum.amber,
      ),
    ),
    _orderRow(
      context,
      order: _orderThree,
      status: StratumStatusIndicator(
        label: _failed.of(context),
        color: ColorEnum.red,
      ),
    ),
  ],
);

Widget _supportScene(BuildContext context) => _card(
  context,
  children: [
    Text(_supportTitle.of(context)),
    WrapLayout(
      gap: 8,
      runGap: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        StratumStatusIndicator(
          label: _online.of(context),
          variant: StratumStatusIndicatorVariant.ghost,
        ),
        StratumStatusIndicator(
          label: _busy.of(context),
          variant: StratumStatusIndicatorVariant.ghost,
          color: ColorEnum.red,
        ),
        StratumStatusIndicator(
          label: _offline.of(context),
          variant: StratumStatusIndicatorVariant.ghost,
          color: ColorEnum.gray,
        ),
      ],
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _orderScenario, scene: _orderScene),
    ExampleScenario(name: _supportScenario, scene: _supportScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
