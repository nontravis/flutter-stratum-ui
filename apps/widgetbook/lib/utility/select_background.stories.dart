import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_background/stratum_select_background_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/select_background.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show Content;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'select_background_knobs.dart';

part 'select_background.stories.g.dart';
part 'select_background.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumSelectBackground(isSelected: true, child: Content());

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=4008-2566',
  ),
  usage: _$usage,
  dos: [
    'Put it around the content of a row, tile, or segment, and pass the '
        'chosen state as `isSelected`.',
    'Pick `brand` for a chosen item that carries the brand, and `gray` on a '
        'surface that keeps the brand for its actions.',
    'Pick the `outline` style when the chosen item needs a shape cue beside '
        'its fill.',
    'Add a second cue yourself, such as a check icon, so the chosen state '
        'does not rest on color alone.',
  ],
  donts: [
    'Use it for a standalone action with its own pressed look; use a button.',
    'Use it to show keyboard focus or pointer hover; use a focus border.',
    'Pass a color other than `brand` or `gray`; a debug build fails an '
        'assertion and a release build draws brand.',
  ],
  accessibility: [
    'The surface marks its content selected for a screen reader while '
        '`isSelected` is true, so the chosen state is announced with the item.',
    'It adds no Tab stop and binds no key; the item that holds it takes focus '
        'and input.',
    'The fill alone is color-only meaning; the holding component adds a '
        'second cue such as a check icon.',
    'The surface fades with the theme motion and changes at once when the '
        'reader reduces motion.',
    'It follows its content, so larger text grows the surface with it.',
  ],
);

const meta = Meta(
  StratumSelectBackground.new,
  argsType: SelectBackgroundKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'SelectBackground',
  path: CatalogSection.utility.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _colors = [
  RequiredPreset<ColorEnum>('Brand', _brand),
  RequiredPreset<ColorEnum>('Gray', _gray),
];

ColorEnum _brand(BuildContext context) => ColorEnum.brand;
ColorEnum _gray(BuildContext context) => ColorEnum.gray;

final _customStyles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset(
    'Orange fill',
    (context) => WidgetStyle(
      backgroundColor: context.theme.color.background.subtle.orange,
    ),
  ),
  Preset(
    'Large radius',
    (context) => WidgetStyle(
      borderRadius: BorderRadius.circular(context.theme.radius.xl),
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
SelectBackgroundKnobsArgs _knobs() => SelectBackgroundKnobsArgs(
  customStyle: presetKnob('customStyle', _customStyles),
  color: requiredPresetKnob('color', _colors),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SelectBackgroundKnobsArgs _fixedKnobs() => SelectBackgroundKnobsArgs.fixed(
  customStyle: _customStyles.first,
  color: _colors.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSelectBackground _frameChild(
  BuildContext context,
  SelectBackgroundKnobsArgs args,
) => const StratumSelectBackground(isSelected: false, child: SizedBox());

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumSelectBackground(
    isSelected: args.isSelected,
    style: args.style,
    customStyle: args.customStyle.build(context),
    color: args.color.valueOf(context),
    themeMode: args.themeMode,
    child: slotFor(context, args.child, name: 'item') ?? const SizedBox(),
  ),
);

const _planName = SampleText(th: 'แพ็กเกจรายเดือน', en: 'Monthly plan');

/// A row of text with a check icon at its end while it is chosen, the
/// second cue beside the surface's fill.
Widget _rowContent(
  BuildContext context,
  String label, {
  required bool isSelected,
}) {
  final space = context.theme.space;
  return ContainerLayout(
    style: WidgetStyle(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: space.md,
        vertical: space.sm,
      ),
    ),
    child: RowLayout(
      gap: space.sm,
      children: [
        Flexible(child: Text(label)),
        if (isSelected) const Icon(PhosphorIconsRegular.check),
      ],
    ),
  );
}

/// One row of the stories: [label] on a surface of [style] and [color].
Widget _row(
  BuildContext context, {
  required bool isSelected,
  String? label,
  StratumSelectBackgroundStyle style = StratumSelectBackgroundStyle.solid,
  ColorEnum? color,
}) => StratumSelectBackground(
  isSelected: isSelected,
  style: style,
  color: color,
  child: _rowContent(
    context,
    label ?? _planName.of(context),
    isSelected: isSelected,
  ),
);

/// Every style and color, chosen and not chosen.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumSelectBackgroundStyle.values)
      for (final color in const [ColorEnum.brand, ColorEnum.gray])
        VariantSection(
          title: '${style.name} ${color.name}',
          cells: [
            for (final isSelected in const [true, false])
              VariantCell(
                caption: isSelected ? 'selected' : 'not selected',
                child: SizedBox(
                  width: 240,
                  child: _row(
                    context,
                    isSelected: isSelected,
                    style: style,
                    color: color,
                  ),
                ),
              ),
          ],
        ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

const _selectRow = SampleText(th: 'เลือกแถว', en: 'Choose the row');
const _solidState = SampleText(th: 'เลือก แบบทึบ', en: 'Selected, solid');
const _solidCue = SampleText(
  th: 'สถานะเลือกที่โปรแกรมอ่านหน้าจออ่าน และไอคอนเครื่องหมายถูก',
  en: 'The selected state a screen reader says, and the check icon',
);
const _outlineState = SampleText(
  th: 'เลือก แบบเส้นขอบ',
  en: 'Selected, outline',
);
const _outlineCue = SampleText(
  th: 'สถานะเลือกที่โปรแกรมอ่านหน้าจออ่าน และเส้นขอบสีหลักด้านนอก',
  en: 'The selected state a screen reader says, and the brand outline border',
);

Widget _sample(BuildContext context) =>
    SizedBox(width: 280, child: _row(context, isSelected: true));

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _sample,
    motionTrigger: MotionTrigger(
      label: _selectRow,
      build: (context, triggered) =>
          SizedBox(width: 280, child: _row(context, isSelected: triggered)),
    ),
    states: [
      AccessibilityState(name: _solidState, cue: _solidCue, build: _sample),
      AccessibilityState(
        name: _outlineState,
        cue: _outlineCue,
        build: (context) => SizedBox(
          width: 280,
          child: _row(
            context,
            isSelected: true,
            style: StratumSelectBackgroundStyle.outline,
          ),
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _planScenario = 'Subscriptions: choose a plan';
const _gridScenario = 'Photo picker: choose a cover photo';
const _menuScenario = 'Settings: a side menu on a neutral surface';

const _plans = [
  SampleText(th: 'รายเดือน ฿199', en: 'Monthly ฿199'),
  SampleText(th: 'รายปี ฿1,990', en: 'Yearly ฿1,990'),
  SampleText(th: 'ตลอดชีพ ฿4,990', en: 'Lifetime ฿4,990'),
];
const _photos = [
  SampleText(th: 'ชายหาด', en: 'Beach'),
  SampleText(th: 'ภูเขา', en: 'Mountain'),
  SampleText(th: 'เมือง', en: 'City'),
];
const _menuItems = [
  SampleText(th: 'บัญชี', en: 'Account'),
  SampleText(th: 'การแจ้งเตือน', en: 'Notifications'),
  SampleText(th: 'ความเป็นส่วนตัว', en: 'Privacy'),
  SampleText(th: 'ความช่วยเหลือ', en: 'Help'),
];

/// A group of items where one is chosen, the first at the start; a tap
/// chooses another. Each item sits on a surface of [style] and [color] and
/// shows a check icon while chosen.
class _SingleSelect extends StatefulWidget {
  const _SingleSelect({
    required this.items,
    required this.style,
    this.color,
    this.axis = Axis.vertical,
  });

  final List<SampleText> items;
  final StratumSelectBackgroundStyle style;
  final ColorEnum? color;
  final Axis axis;

  @override
  State<_SingleSelect> createState() => _SingleSelectState();
}

class _SingleSelectState extends State<_SingleSelect> {
  var _chosen = 0;

  @override
  Widget build(BuildContext context) {
    final space = context.theme.space;
    final items = [
      for (var index = 0; index < widget.items.length; index++)
        _item(context, index),
    ];
    return switch (widget.axis) {
      Axis.vertical => ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: space.xs,
        style: WidgetStyle(padding: EdgeInsets.all(space.md)),
        children: items,
      ),
      Axis.horizontal => RowLayout(
        gap: space.sm,
        style: WidgetStyle(padding: EdgeInsets.all(space.md)),
        children: [for (final item in items) Expanded(child: item)],
      ),
    };
  }

  Widget _item(BuildContext context, int index) {
    final label = widget.items[index].of(context);
    final isSelected = index == _chosen;
    return StratumSelectBackground(
      isSelected: isSelected,
      style: widget.style,
      color: widget.color,
      child: StratumInkWell(
        onTap: () => setState(() => _chosen = index),
        semantics: SemanticsProperties(button: true, label: label),
        child: ExcludeSemantics(
          child: _rowContent(context, label, isSelected: isSelected),
        ),
      ),
    );
  }
}

Widget _planScene(BuildContext context) =>
    _SingleSelect(items: _plans, style: StratumSelectBackgroundStyle.solid);

Widget _gridScene(BuildContext context) => _SingleSelect(
  items: _photos,
  style: StratumSelectBackgroundStyle.outline,
  axis: Axis.horizontal,
);

Widget _menuScene(BuildContext context) => _SingleSelect(
  items: _menuItems,
  style: StratumSelectBackgroundStyle.solid,
  color: ColorEnum.gray,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _planScenario, scene: _planScene),
    ExampleScenario(name: _gridScenario, scene: _gridScene),
    ExampleScenario(name: _menuScenario, scene: _menuScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
