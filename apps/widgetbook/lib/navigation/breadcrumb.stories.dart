import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'breadcrumb_knobs.dart';

part 'breadcrumb.stories.g.dart';
part 'breadcrumb.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumBreadcrumb(
  items: [
    StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
    StratumBreadcrumbItem(label: 'Shop', onPressed: () {}),
    const StratumBreadcrumbItem(label: 'Shoes'),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=927-26340',
  ),
  usage: _$usage,
  dos: [
    'Pass the sections from the root page to the current page, in order.',
    'Give every section a short label that names its page.',
  ],
  donts: [
    'Use a breadcrumb for steps of a task; a stepper takes those.',
    'Pass an empty label, or an icon alone with no semantic label; a debug '
        'build stops on it.',
  ],
  accessibility: [
    'A screen reader reads the row as a navigation region and each earlier '
        'section as a link by its full label.',
    'The semanticsLabel knob names the region; empty reads the built-in label.',
    'The last section is plain text that a screen reader reads as the page '
        'shown; the currentPageLabel knob sets what it adds, and empty reads '
        'the built-in marker.',
    'An item with an icon and no label draws the icon alone; a screen reader '
        'reads its semantic label as the link.',
    'The endsAtParent knob makes the last section a link too, with its own '
        'tap, Tab stop, and no current page marker.',
    'An empty list draws nothing and adds no node.',
  ],
);

const meta = Meta(StratumBreadcrumb.new, argsType: BreadcrumbKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Breadcrumb',
  path: CatalogSection.navigation.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _home = SampleText(th: 'หน้าแรก', en: 'Home');
const _shop = SampleText(th: 'ร้านค้า', en: 'Shop');
const _shoes = SampleText(th: 'รองเท้า', en: 'Shoes');
const _sneakers = SampleText(th: 'รองเท้าผ้าใบ', en: 'Sneakers');

final _items = <RequiredPreset<List<StratumBreadcrumbItem>>>[
  RequiredPreset(
    'Three sections',
    (context) => [
      StratumBreadcrumbItem(
        label: _home.of(context),
        onPressed: reportCallback(context, 'onPressed'),
      ),
      StratumBreadcrumbItem(
        label: _shop.of(context),
        onPressed: reportCallback(context, 'onPressed'),
      ),
      StratumBreadcrumbItem(label: _shoes.of(context)),
    ],
  ),
  RequiredPreset(
    'Four sections',
    (context) => [
      StratumBreadcrumbItem(
        label: _home.of(context),
        onPressed: reportCallback(context, 'onPressed'),
      ),
      StratumBreadcrumbItem(
        label: _shop.of(context),
        onPressed: reportCallback(context, 'onPressed'),
      ),
      StratumBreadcrumbItem(
        label: _shoes.of(context),
        onPressed: reportCallback(context, 'onPressed'),
      ),
      StratumBreadcrumbItem(label: _sneakers.of(context)),
    ],
  ),
  RequiredPreset('Empty', (context) => const []),
];

final _separators = <RequiredPreset<StratumBreadcrumbSeparator>>[
  RequiredPreset(
    'Arrow',
    (context) => const StratumBreadcrumbSeparator.arrow(),
  ),
  RequiredPreset(
    'Slash',
    (context) => const StratumBreadcrumbSeparator.slash(),
  ),
  RequiredPreset(
    'Dot',
    (context) => const StratumBreadcrumbSeparator.text('•'),
  ),
];

/// [items] with the Playground's icon and disabled knobs applied.
List<StratumBreadcrumbItem> _decorated(
  BuildContext context,
  List<StratumBreadcrumbItem> items, {
  required bool endsAtParent,
  required bool showLabel,
  required bool showIcon,
  required bool showDisabled,
}) => [
  for (final (index, item) in items.indexed)
    item.copyWith(
      label: showLabel ? item.label : null,
      semanticLabel: showLabel ? null : item.label,
      icon: showIcon || !showLabel
          ? const Icon(PhosphorIconsRegular.house)
          : null,
      disabled: showDisabled && index == 1,
      onPressed: endsAtParent && index == items.length - 1
          ? reportCallback(context, 'onPressed')
          : item.onPressed,
    ),
];

/// A cleared text knob reads `''`; the widget takes null for the built-in label.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

/// A fresh set of knobs: one per constructor param, in constructor order.
BreadcrumbKnobsArgs _knobs() => BreadcrumbKnobsArgs(
  items: requiredPresetKnob('items', _items),
  separator: requiredPresetKnob('separator', _separators),
  size: NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
  customWidth: presetKnob('customWidth', breadcrumbCustomWidthPresets),
  customHeight: presetKnob('customHeight', breadcrumbCustomHeightPresets),
  metrics: presetKnob('metrics', breadcrumbMetricsPresets),
  endsAtParent: BoolArg(false),
  showLabel: BoolArg(true),
  showIcon: BoolArg(false),
  showDisabled: BoolArg(false),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumBreadcrumb(
    items: _decorated(
      context,
      args.items.valueOf(context),
      endsAtParent: args.endsAtParent,
      showLabel: args.showLabel,
      showIcon: args.showIcon,
      showDisabled: args.showDisabled,
    ),
    separator: args.separator.valueOf(context),
    semanticsLabel: _textOrNull(args.semanticsLabel),
    currentPageLabel: _textOrNull(args.currentPageLabel),
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    metrics: args.metrics.build(context),
    endsAtParent: args.endsAtParent,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BreadcrumbKnobsArgs _fixedKnobs() => BreadcrumbKnobsArgs.fixed(
  items: _items.first,
  separator: _separators.first,
  customWidth: breadcrumbCustomWidthPresets.first,
  customHeight: breadcrumbCustomHeightPresets.first,
  metrics: breadcrumbMetricsPresets.first,
);

/// The component of a story that draws its own layout through `setup`, which
/// drops this child.
StratumBreadcrumb _frameChild(BuildContext context, BreadcrumbKnobsArgs args) =>
    const StratumBreadcrumb(items: []);

/// The sections of a trail from the home page to the shoes page, the last one
/// being the page shown.
List<StratumBreadcrumbItem> _trail(
  BuildContext context, {
  bool icons = false,
  bool disabledMiddle = false,
}) => [
  for (final (index, label) in [_home, _shop, _shoes].indexed)
    StratumBreadcrumbItem(
      label: label.of(context),
      icon: icons ? const Icon(PhosphorIconsRegular.house) : null,
      disabled: disabledMiddle && index == 1,
      onPressed: index == 2 ? null : () {},
    ),
];

/// The sizes the breadcrumb draws.
const _variantSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// Each separator, then the icon, disabled, and page-only looks, at each size.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      for (final (name, separator) in <(String, StratumBreadcrumbSeparator)>[
        ('arrow separator', const StratumBreadcrumbSeparator.arrow()),
        ('slash separator', const StratumBreadcrumbSeparator.slash()),
        ('dot separator', const StratumBreadcrumbSeparator.text('•')),
      ])
        VariantSection(
          title: name,
          cells: [
            for (final size in _variantSizes)
              VariantCell(
                caption: size.name,
                child: StratumBreadcrumb(
                  items: _trail(context),
                  separator: separator,
                  size: size,
                ),
              ),
          ],
        ),
      VariantSection(
        title: 'icon on every section',
        cells: [
          for (final size in _variantSizes)
            VariantCell(
              caption: size.name,
              child: StratumBreadcrumb(
                items: _trail(context, icons: true),
                size: size,
              ),
            ),
        ],
      ),
      VariantSection(
        title: 'disabled middle section',
        cells: [
          for (final size in _variantSizes)
            VariantCell(
              caption: size.name,
              child: StratumBreadcrumb(
                items: _trail(context, disabledMiddle: true),
                size: size,
              ),
            ),
        ],
      ),
      VariantSection(
        title: 'page only',
        cells: [
          VariantCell(
            caption: 'one section, the page shown',
            child: StratumBreadcrumb(
              items: [StratumBreadcrumbItem(label: _home.of(context))],
            ),
          ),
        ],
      ),
    ],
  ),
);

/// The trail the Accessibility scenarios draw.
Widget _breadcrumb(BuildContext context) =>
    StratumBreadcrumb(items: _trail(context));

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'หน้าที่แสดงอยู่', en: 'Page shown'),
    cue: const SampleText(
      th: 'เป็นส่วนสุดท้ายและกดไม่ได้',
      en: 'It is the last section and takes no tap',
    ),
    build: _breadcrumb,
  ),
  AccessibilityState(
    name: const SampleText(th: 'ส่วนที่ปิดใช้งาน', en: 'Disabled section'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) =>
        StratumBreadcrumb(items: _trail(context, disabledMiddle: true)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ส่วนที่มีไอคอน', en: 'Section with an icon'),
    cue: const SampleText(
      th: 'ไอคอนบ้านก่อนชื่อส่วน',
      en: 'The house glyph before the label',
    ),
    build: (context) => StratumBreadcrumb(items: _trail(context, icons: true)),
  ),
];

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _breadcrumb,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _shoppingScenario = 'E-commerce: browsing a product category';
const _bankingScenario = 'Banking: a statement inside an account';
const _learningScenario = 'Learning: a lesson that is not open yet';
const _propertyScenario = 'Real estate: a long trail in a narrow panel';

/// A trail over a heading and a line under it, as a page header places it.
class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.items,
    required this.title,
    required this.note,
    this.width,
  });

  final List<StratumBreadcrumbItem> items;
  final SampleText title;
  final SampleText note;
  final double? width;

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: WidgetStyle(
      width: width,
      padding: EdgeInsets.all(context.theme.space.md),
    ),
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: [
        StratumBreadcrumb(items: items),
        Text(
          title.of(context),
          style: StratumTextStyle.header.s20.build(context),
        ),
        Text(
          note.of(context),
          style: StratumTextStyle.body.s14.colorTertiary.build(context),
        ),
      ],
    ),
  );
}

/// [labels] as a trail whose last section is the page shown; a section in
/// [disabled] cannot be opened.
List<StratumBreadcrumbItem> _path(
  BuildContext context,
  List<SampleText> labels, {
  Set<int> disabled = const {},
  Widget? firstIcon,
}) => [
  for (final (index, label) in labels.indexed)
    StratumBreadcrumbItem(
      label: label.of(context),
      icon: index == 0 ? firstIcon : null,
      disabled: disabled.contains(index),
      onPressed: index == labels.length - 1 ? null : () {},
    ),
];

Widget _shoppingScene(BuildContext context) => _PageHeader(
  items: _path(context, const [
    _home,
    _shop,
    _shoes,
    _sneakers,
  ], firstIcon: const Icon(PhosphorIconsRegular.house)),
  title: const SampleText(th: 'รองเท้าผ้าใบ', en: 'Sneakers'),
  note: const SampleText(
    th: '48 รายการ เริ่มต้น ฿890',
    en: '48 items from ฿890',
  ),
);

Widget _bankingScene(BuildContext context) => _PageHeader(
  items: _path(context, const [
    SampleText(th: 'บัญชี', en: 'Accounts'),
    SampleText(th: 'เงินฝากออมทรัพย์', en: 'Savings'),
    SampleText(th: 'รายการเดินบัญชี', en: 'Statements'),
    SampleText(th: 'มีนาคม', en: 'March'),
  ]),
  title: const SampleText(th: 'รายการเดินบัญชี มีนาคม', en: 'March statement'),
  note: const SampleText(
    th: 'ยอดคงเหลือ ฿42,350.00',
    en: 'Closing balance ฿42,350.00',
  ),
);

Widget _learningScene(BuildContext context) => _PageHeader(
  items: _path(
    context,
    const [
      SampleText(th: 'คอร์สเรียน', en: 'Courses'),
      SampleText(th: 'ทำอาหารไทย', en: 'Thai cooking'),
      SampleText(th: 'บทที่ 3', en: 'Lesson 3'),
    ],
    disabled: const {1},
  ),
  title: const SampleText(th: 'บทที่ 3 ต้มยำกุ้ง', en: 'Lesson 3: Tom yum'),
  note: const SampleText(
    th: 'คอร์สนี้ปิดอยู่จนกว่าจะชำระเงิน',
    en: 'The course stays closed until you pay',
  ),
);

// Aligned, so the stage's own width does not stretch the narrow panel.
Widget _propertyScene(BuildContext context) => Align(
  alignment: AlignmentDirectional.topStart,
  heightFactor: 1,
  child: _PageHeader(
    width: 240,
    items: _path(context, const [
      SampleText(th: 'อสังหาริมทรัพย์', en: 'Properties'),
      SampleText(th: 'กรุงเทพมหานคร', en: 'Bangkok'),
      SampleText(th: 'เขตวัฒนา', en: 'Watthana'),
      SampleText(
        th: 'คอนโดมิเนียมใกล้รถไฟฟ้า',
        en: 'Condominiums near the train',
      ),
    ]),
    title: const SampleText(
      th: 'คอนโดใกล้รถไฟฟ้า',
      en: 'Condos near the train',
    ),
    note: const SampleText(th: '126 รายการ', en: '126 listings'),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _shoppingScenario, scene: _shoppingScene),
    ExampleScenario(name: _bankingScenario, scene: _bankingScene),
    ExampleScenario(name: _learningScenario, scene: _learningScene),
    ExampleScenario(name: _propertyScenario, scene: _propertyScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
