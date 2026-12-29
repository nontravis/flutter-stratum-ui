import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'badge_knobs.dart';

part 'badge.stories.g.dart';
part 'badge.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumBadge(
  label: 'In review',
  variant: StratumBadgeVariant.subtle,
  color: StratumBadgeColor.amber,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55646-40568',
  ),
  usage: _$usage,
  dos: [
    'Keep the label to one or two words in sentence case, such as '
        '`In review`.',
    'Keep one color per meaning across the product, such as red only for '
        'blocked or failed.',
    'Set `customStyle` to a label color that passes where the gray outline, '
        'subtle, or ghost text, or the primary-on-color text of a filled hue, '
        'falls under 4.5:1.',
  ],
  donts: [
    'Show a status by color alone; the label carries the meaning.',
    'Show a number in a badge; the counter takes numbers.',
    'Show a value the user picked or typed; the tag takes those.',
  ],
  accessibility: [
    'A screen reader reads the label in full; the icon is decorative and '
        'hidden.',
    'The close button reads `Remove {label}` or your `removeLabel`; it is the '
        "badge's one Tab stop, and Enter, Space, Delete, and Backspace remove.",
    'A removal announces `Removed {label}` first, then calls `onRemove`.',
    'The close button offers a 24 x 24 px target on chips up to 32 px tall '
        'and at every `customHeight`.',
    'A long label wraps at 200% text scale unless `maxLines` limits it.',
  ],
);

const meta = Meta(StratumBadge.new, argsType: BadgeKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Badge',
  path: CatalogFolder.badgesAndTags,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _inReview = SampleText(th: 'รอตรวจสอบ', en: 'In review');
const _done = SampleText(th: 'เสร็จสิ้น', en: 'Done');
const _blocked = SampleText(th: 'ติดขัด', en: 'Blocked');
const _longStatus = SampleText(
  th: 'รอการตรวจสอบจากผู้อนุมัติฝ่ายการเงินและฝ่ายกฎหมาย',
  en: 'Waiting for review by the finance and legal approvers',
);
const _clearFilter = SampleText(th: 'ล้างตัวกรอง', en: 'Clear filter');

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Status', (context) => _inReview.of(context)),
  RequiredPreset('Long', (context) => _longStatus.of(context)),
  RequiredPreset('Done', (context) => _done.of(context)),
];

final _removeLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _clearFilter.of(context)),
];

final _styles = <Preset<StratumChipStyle>>[
  const Preset.none(),
  Preset(
    'Dark text',
    (context) => StratumChipStyle(
      labelColor: context.theme.color.text.defaults.primary,
      iconColor: context.theme.color.text.defaults.primary,
    ),
  ),
  Preset(
    'Pill',
    (context) => StratumChipStyle(
      box: WidgetStyle(
        borderRadius: BorderRadius.circular(context.theme.radius.full),
      ),
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
BadgeKnobsArgs _knobs() => BadgeKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
      WidgetSize.huge,
    ],
  ),
  customHeight: presetKnob('customHeight', badgeCustomHeightPresets),
  customWidth: presetKnob('customWidth', badgeCustomWidthPresets),
  removeLabel: presetKnob('removeLabel', _removeLabels),
  metrics: presetKnob('metrics', badgeMetricsPresets),
  closeButtonMetrics: presetKnob(
    'closeButtonMetrics',
    badgeCloseButtonMetricsPresets,
  ),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BadgeKnobsArgs _fixedKnobs() => BadgeKnobsArgs.fixed(
  label: _labels.first,
  customHeight: badgeCustomHeightPresets.first,
  customWidth: badgeCustomWidthPresets.first,
  removeLabel: _removeLabels.first,
  metrics: badgeMetricsPresets.first,
  closeButtonMetrics: badgeCloseButtonMetricsPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBadge _frameChild(BuildContext context, BadgeKnobsArgs args) =>
    const StratumBadge(label: 'Badge');

/// The badge of an Accessibility scenario: removable, so the close button
/// shows with its name, its target, and its focus ring.
Widget _removable(BuildContext context) => StratumBadge(
  label: _inReview.of(context),
  variant: StratumBadgeVariant.outline,
  onRemove: () {},
);

/// Whether a badge of [color] and [variant] is a white light look, which paints
/// for a dark or colored surface.
bool _paintsOnColor(StratumBadgeColor color, StratumBadgeVariant variant) =>
    color == StratumBadgeColor.white && variant != StratumBadgeVariant.filled;

/// The badges of one variant: every hue, black, and white, then each size.
List<VariantSection> _variantSections(
  BuildContext context,
  StratumBadgeVariant variant,
) {
  final label = _inReview.of(context);
  return [
    VariantSection(
      title: '${variant.name} color',
      cells: [
        for (final color in StratumBadgeColor.values)
          VariantCell(
            caption: color.name,
            onColor: _paintsOnColor(color, variant),
            child: StratumBadge(label: label, variant: variant, color: color),
          ),
      ],
    ),
    VariantSection(
      title: '${variant.name} size',
      cells: [
        for (final size in const [
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
          WidgetSize.huge,
        ])
          VariantCell(
            caption: size.name,
            child: StratumBadge(label: label, variant: variant, size: size),
          ),
      ],
    ),
  ];
}

/// The icon, the close button, and the disabled look of each variant.
VariantSection _statesSection(BuildContext context) {
  final label = _inReview.of(context);
  return VariantSection(
    title: 'icon, removable, disabled',
    cells: [
      for (final variant in StratumBadgeVariant.values) ...[
        VariantCell(
          caption: '${variant.name} icon',
          child: StratumBadge(
            label: label,
            variant: variant,
            icon: const Icon(PhosphorIconsRegular.star),
          ),
        ),
        VariantCell(
          caption: '${variant.name} removable',
          child: StratumBadge(label: label, variant: variant, onRemove: () {}),
        ),
        VariantCell(
          caption: '${variant.name} disabled',
          child: StratumBadge(
            label: label,
            variant: variant,
            onRemove: () {},
            disabled: true,
          ),
        ),
      ],
    ],
  );
}

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final variant in StratumBadgeVariant.values)
      ..._variantSections(context, variant),
    _statesSection(context),
  ],
);

/// The Playground's setup: [playgroundSetup] with a white badge of a light look
/// on the brand surface. It reads the knobs, for [child] is Widgetbook's own
/// builder, not the badge.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  BadgeKnobsArgs args,
) => playgroundSetup(
  context,
  _paintsOnColor(args.color, args.variant)
      ? onBrandSurface(context, child)
      : child,
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumBadge(
    label: args.label.valueOf(context),
    variant: args.variant,
    color: args.color,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    icon: slotFor(context, args.icon, name: 'icon'),
    maxLines: args.maxLines,
    onRemove: args.removable ? reportCallback(context, 'onRemove') : null,
    removeLabel: args.removeLabel.build(context),
    metrics: args.metrics.build(context),
    closeButtonMetrics: args.closeButtonMetrics.build(context),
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
    build: _removable,
    gestureAlternatives: const [
      GestureAlternative(
        gesture: SampleText(
          th: 'แตะปุ่มปิดของป้าย',
          en: "Tap the badge's close button",
        ),
        alternative: SampleText(
          th: 'กด Tab ไปที่ปุ่มปิด แล้วกด Enter, Space, Delete หรือ Backspace',
          en:
              'Tab to the close button, then press Enter, Space, Delete, or '
              'Backspace',
        ),
      ),
    ],
    states: [
      AccessibilityState(
        name: _blocked,
        cue: const SampleText(
          th: 'ข้อความ "ติดขัด" ในป้ายสีแดง',
          en: 'The word "Blocked" in a red badge',
        ),
        build: (context) => StratumBadge(
          label: _blocked.of(context),
          color: StratumBadgeColor.red,
        ),
      ),
      AccessibilityState(
        name: _inReview,
        cue: const SampleText(
          th: 'ข้อความ "รอตรวจสอบ" และเส้นขอบของป้ายแบบเส้นขอบ',
          en: 'The words "In review" and the outline of the badge',
        ),
        build: (context) => StratumBadge(
          label: _inReview.of(context),
          variant: StratumBadgeVariant.outline,
          color: StratumBadgeColor.amber,
        ),
      ),
      AccessibilityState(
        name: _clearFilter,
        cue: const SampleText(
          th: 'เครื่องหมาย × ที่ปลายป้าย',
          en: 'A × glyph at the end of the badge',
        ),
        build: (context) => StratumBadge(
          label: _clearFilter.of(context),
          variant: StratumBadgeVariant.subtle,
          onRemove: () {},
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _trackerScenario = 'Project tracker - task status';
const _deliveryScenario = 'Food delivery - order progress';
const _shopScenario = 'Online store - order status';

const _taskDesign = SampleText(th: 'ออกแบบหน้าชำระเงิน', en: 'Design checkout');
const _taskApi = SampleText(th: 'เชื่อมต่อ API สต็อก', en: 'Connect stock API');
const _taskTest = SampleText(th: 'ทดสอบบนมือถือ', en: 'Test on phones');
const _tasksTitle = SampleText(th: 'งานสปรินต์นี้', en: 'This sprint');

const _orderShop = SampleText(
  th: 'ร้านข้าวมันไก่เจ๊อ้อย',
  en: 'Auntie Oi Chicken Rice',
);
const _orderLine = SampleText(
  th: 'ข้าวมันไก่ 2 ชุด ฿120',
  en: '2 chicken rice sets ฿120',
);
const _orderEta = SampleText(th: 'ถึงใน 12 นาที', en: 'Arrives in 12 min');
const _onTheWay = SampleText(th: 'กำลังจัดส่ง', en: 'On the way');
const _paid = SampleText(th: 'ชำระแล้ว', en: 'Paid');

const _orderNumber = SampleText(th: 'คำสั่งซื้อ #2041', en: 'Order #2041');
const _orderTotal = SampleText(th: 'รวม ฿1,290', en: 'Total ฿1,290');
const _promoTitle = SampleText(th: 'โปรโมชันวันนี้', en: 'Today only');
const _newMenu = SampleText(th: 'เมนูใหม่', en: 'New');
const _limited = SampleText(th: 'จำนวนจำกัด', en: 'Limited');
const _paymentPending = SampleText(th: 'รอชำระเงิน', en: 'Payment pending');
const _freeShipping = SampleText(th: 'ส่งฟรี', en: 'Free shipping');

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

/// One task: its title, and its status beside it, wrapping under it when the
/// row is narrow.
Widget _task(BuildContext context, SampleText title, Widget status) =>
    WrapLayout(
      gap: 8,
      runGap: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [Text(title.of(context)), status],
    );

Widget _trackerScene(BuildContext context) => _card(
  context,
  children: [
    Text(_tasksTitle.of(context)),
    _task(
      context,
      _taskDesign,
      StratumBadge(
        label: _done.of(context),
        color: StratumBadgeColor.green,
        icon: const Icon(PhosphorIconsRegular.star),
      ),
    ),
    _task(
      context,
      _taskApi,
      StratumBadge(
        label: _inReview.of(context),
        variant: StratumBadgeVariant.subtle,
        color: StratumBadgeColor.amber,
      ),
    ),
    _task(
      context,
      _taskTest,
      StratumBadge(
        label: _blocked.of(context),
        variant: StratumBadgeVariant.outline,
        color: StratumBadgeColor.red,
      ),
    ),
  ],
);

Widget _deliveryScene(BuildContext context) => _card(
  context,
  children: [
    Text(_orderShop.of(context)),
    Text(_orderLine.of(context)),
    WrapLayout(
      gap: 8,
      runGap: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        StratumBadge(
          label: _onTheWay.of(context),
          color: StratumBadgeColor.orange,
        ),
        StratumBadge(
          label: _paid.of(context),
          variant: StratumBadgeVariant.ghost,
          color: StratumBadgeColor.green,
        ),
        Text(_orderEta.of(context)),
      ],
    ),
    onBrandSurface(
      context,
      WrapLayout(
        gap: 8,
        runGap: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            _promoTitle.of(context),
            style: StratumTextStyle.body.colorPrimaryOnColor.build(context),
          ),
          StratumBadge(
            label: _newMenu.of(context),
            variant: StratumBadgeVariant.subtle,
            color: StratumBadgeColor.white,
          ),
          StratumBadge(
            label: _freeShipping.of(context),
            variant: StratumBadgeVariant.outline,
            color: StratumBadgeColor.white,
          ),
          StratumBadge(
            label: _limited.of(context),
            variant: StratumBadgeVariant.ghost,
            color: StratumBadgeColor.white,
          ),
        ],
      ),
    ),
  ],
);

/// The pending-payment badge of the shop scene, gone once its close button
/// is pressed.
class _PendingBadge extends StatefulWidget {
  const new();

  @override
  State<_PendingBadge> createState() => _PendingBadgeState();
}

class _PendingBadgeState extends State<_PendingBadge> {
  bool _removed = false;

  @override
  Widget build(BuildContext context) => _removed
      ? const SizedBox.shrink()
      : StratumBadge(
          label: _paymentPending.of(context),
          variant: StratumBadgeVariant.subtle,
          color: StratumBadgeColor.amber,
          onRemove: () => setState(() => _removed = true),
        );
}

Widget _shopScene(BuildContext context) => _card(
  context,
  children: [
    Text(_orderNumber.of(context)),
    Text(_orderTotal.of(context)),
    WrapLayout(
      gap: 8,
      runGap: 8,
      children: [
        const _PendingBadge(),
        StratumBadge(
          label: _freeShipping.of(context),
          variant: StratumBadgeVariant.ghost,
          color: StratumBadgeColor.green,
        ),
      ],
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _trackerScenario, scene: _trackerScene),
    ExampleScenario(name: _deliveryScenario, scene: _deliveryScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
