import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_tile.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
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
import 'checkbox_tile_knobs.dart';

part 'checkbox_tile.stories.g.dart';
part 'checkbox_tile.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCheckboxTile(
  value: true,
  label: 'Wi-Fi',
  icon: const Icon(PhosphorIconsRegular.wifiHigh),
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55596-52104',
  ),
  usage: _$usage,
  dos: [
    'Put the option in label, such as "Wi-Fi": the label is the name a screen '
        'reader reads, and a tap anywhere on the tile ticks it.',
    'Lay several tiles in a group and give each the same customSize: a tile '
        'is square, and the group wraps them to the next line when a line is '
        'full.',
    'Give every tile of a set an icon, or none of them, so the set reads as '
        'equals.',
    'Pass null as onChanged for a tile the user may see but not change.',
  ],
  donts: [
    'Use it when an option needs a description to be understood; use '
        'CheckboxCard instead.',
    'Use it for options that read as a vertical list; use a checkbox row '
        'instead.',
    'Use it for one choice among several; use a radio tile instead.',
    'Use it for a setting that applies at once; use a tile toggle instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one node, with checked '
        'or unchecked, and enabled or not, whether or not the badge shows; '
        'the icon reads nothing.',
    'The whole tile is one Tab stop; Enter and Space run onChanged and the '
        'focus ring draws around the tile.',
    'The tile wraps its label at any text scale and grows taller, and the '
        'badge keeps its size.',
    'A ticked tile draws a badge with a checkmark and a thicker border, so '
        'nothing rests on color alone.',
    'The change jumps to its end look when motion is reduced.',
  ],
);

const meta = Meta(StratumCheckboxTile.new, argsType: CheckboxTileKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Checkbox tile',
  path: CatalogFolder.checkbox,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma CheckboxTile set draws.
const _tileSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a tile gets in a story, about a third of a phone's content width.
const _tileWidth = 160.0;

const _wifiLabel = SampleText(th: 'ไวไฟ', en: 'Wi-Fi');
const _parkingLabel = SampleText(th: 'ที่จอดรถ', en: 'Parking');
const _breakfastLabel = SampleText(th: 'อาหารเช้า', en: 'Breakfast');
const _longLabel = SampleText(
  th: 'ทางเข้าสำหรับรถเข็นและไม่มีขั้นบันได',
  en: 'Step-free entrance for wheelchair users',
);

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumCheckboxCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumCheckboxCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      markColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
CheckboxTileKnobsArgs _knobs() => CheckboxTileKnobsArgs(
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _tileSizes),
  customSize: presetKnob('customSize', checkboxTileCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CheckboxTileKnobsArgs _fixedKnobs() => CheckboxTileKnobsArgs.fixed(
  customSize: checkboxTileCustomSizePresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCheckboxTile _frameChild(
  BuildContext context,
  CheckboxTileKnobsArgs args,
) => const StratumCheckboxTile(value: false, label: 'Wi-Fi', onChanged: null);

/// Gives [child] one grid cell; a tile stays square inside it.
Widget _inCell(Widget child, {double width = _tileWidth}) => ContainerLayout(
  style: WidgetStyle(width: width),
  child: child,
);

/// The tiles of [tiles] side by side, wrapping to the next line when a line is
/// full, as a group lays them.
Widget _grid(BuildContext context, List<Widget> tiles) => WrapLayout(
  gap: context.theme.space.sm,
  runGap: context.theme.space.sm,
  children: tiles,
);

/// Holds the value a tile shows and sets it on each change, so a story's tile
/// answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({super.key, required this.initial, required this.builder});

  final bool initial;
  final Widget Function(
    BuildContext context,
    bool value,
    ValueChanged<bool> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late bool _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The tile with an icon, the Accessibility scenarios' component.
Widget _tile(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => _inCell(
    StratumCheckboxTile(
      value: value,
      label: _wifiLabel.of(context),
      icon: const Icon(PhosphorIconsRegular.wifiHigh),
      onChanged: set,
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ติ๊กแล้ว', en: 'Checked'),
    cue: const SampleText(
      th: 'ป้ายเครื่องหมายถูกที่มุมและเส้นขอบที่หนาขึ้น',
      en: 'The checkmark badge in the corner and a thicker border',
    ),
    build: (context) => _inCell(
      StratumCheckboxTile(
        value: true,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.wifiHigh),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'เส้นขอบสีแสดงข้อผิดพลาดที่หนาขึ้น',
      en: 'A thicker negative border',
    ),
    build: (context) => _inCell(
      StratumCheckboxTile(
        value: false,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.wifiHigh),
        feedbackState: FeedbackState.negative,
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'สีจางและไม่มีวงโฟกัส',
      en: 'Faded colors and no focus ring',
    ),
    build: (context) => _inCell(
      StratumCheckboxTile(
        value: true,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.wifiHigh),
        disabled: true,
        onChanged: (_) {},
      ),
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่ไทล์', en: 'Press the tile'),
  build: (context, triggered) => _inCell(
    StratumCheckboxTile(
      value: triggered,
      label: _wifiLabel.of(context),
      onChanged: (_) {},
    ),
  ),
);

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
  bool readOnly,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
    readOnly: false,
  ),
  (
    name: 'read-only',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    readOnly: true,
  ),
];

/// The label shapes one Variants section draws, with the caption beside each.
typedef _Labels = ({String name, bool icon, bool long});

const _labels = <_Labels>[
  (name: 'label only', icon: false, long: false),
  (name: 'icon', icon: true, long: false),
  (name: 'long label wraps', icon: true, long: true),
];

/// Every style at every size and value, one section per style and state, then
/// one section per style of the label shapes.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _tileSizes)
              for (final (name, value) in const [('off', false), ('on', true)])
                VariantCell(
                  caption: '${size.name} $name',
                  child: _inCell(
                    StratumCheckboxTile(
                      value: value,
                      label: _wifiLabel.of(context),
                      icon: const Icon(PhosphorIconsRegular.wifiHigh),
                      style: style,
                      size: size,
                      state: variant.state,
                      feedbackState: variant.feedbackState,
                      disabled: variant.disabled,
                      onChanged: variant.readOnly ? null : (_) {},
                    ),
                  ),
                ),
          ],
        ),
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: '${style.name} labels',
        cells: [
          for (final labels in _labels)
            VariantCell(
              caption: labels.name,
              child: _inCell(
                StratumCheckboxTile(
                  value: true,
                  label: (labels.long ? _longLabel : _wifiLabel).of(context),
                  icon: labels.icon
                      ? const Icon(PhosphorIconsRegular.wifiHigh)
                      : null,
                  style: style,
                  onChanged: (_) {},
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The Playground's tile, drawn from [args] at [value].
StratumCheckboxTile _playgroundField(
  BuildContext context,
  CheckboxTileKnobsArgs args, {
  required bool value,
  required ValueChanged<bool> onChanged,
}) => StratumCheckboxTile(
  value: value,
  label: args.label,
  icon: slotFor(context, args.icon, name: 'icon'),
  feedbackState: args.feedbackState,
  style: args.style,
  size: args.size,
  customSize: args.customSize.build(context),
  state: args.state,
  disabled: args.disabled,
  themeMode: args.themeMode,
  onChanged: onChanged,
  customStyle: args.customStyle.build(context),
);

/// The Playground's stage: a host that keeps the value the user ticks until a
/// knob changes `value`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  CheckboxTileKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey(args.value),
    initial: args.value,
    builder: (context, value, set) {
      final report = reportValue<bool>(context, 'onChanged');
      return _inCell(
        _playgroundField(
          context,
          args,
          value: value,
          onChanged: (next) {
            report(next);
            set(next);
          },
        ),
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) =>
      _playgroundField(context, args, value: args.value, onChanged: (_) {}),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _tile,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _amenitiesScenario = 'Hotel - filtering by amenities';
const _eventScenario = 'Event - perks with one unavailable';
const _signupScenario = 'Sign-up - a required choice left empty';

const _amenitiesTitle = SampleText(th: 'สิ่งอำนวยความสะดวก', en: 'Amenities');
const _perksTitle = SampleText(th: 'สิทธิพิเศษ', en: 'Perks');
const _requiredTitle = SampleText(
  th: 'เลือกอย่างน้อยหนึ่งอย่าง',
  en: 'Pick at least one',
);
const _lunchLabel = SampleText(th: 'อาหารกลางวัน', en: 'Lunch');
const _shuttleLabel = SampleText(th: 'รถรับส่ง', en: 'Shuttle');
const _merchLabel = SampleText(th: 'ของที่ระลึก', en: 'Merch');
const _digestLabel = SampleText(th: 'สรุปรายสัปดาห์', en: 'Weekly digest');

Widget _amenitiesScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_amenitiesTitle.of(context)),
    _grid(context, [
      _Live(
        initial: true,
        builder: (context, on, set) => StratumCheckboxTile(
          value: on,
          label: _wifiLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.wifiHigh),
          onChanged: set,
        ),
      ),
      _Live(
        initial: false,
        builder: (context, on, set) => StratumCheckboxTile(
          value: on,
          label: _parkingLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.car),
          onChanged: set,
        ),
      ),
      _Live(
        initial: false,
        builder: (context, on, set) => StratumCheckboxTile(
          value: on,
          label: _breakfastLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.storefront),
          onChanged: set,
        ),
      ),
    ]),
  ],
);

Widget _eventScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_perksTitle.of(context)),
    _grid(context, [
      _Live(
        initial: true,
        builder: (context, on, set) => StratumCheckboxTile(
          value: on,
          label: _lunchLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.storefront),
          onChanged: set,
        ),
      ),
      StratumCheckboxTile(
        value: false,
        label: _shuttleLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.bus),
        disabled: true,
        onChanged: (_) {},
      ),
    ]),
  ],
);

Widget _signupScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_requiredTitle.of(context)),
    _grid(context, [
      StratumCheckboxTile(
        value: false,
        label: _merchLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.tag),
        feedbackState: FeedbackState.negative,
        onChanged: (_) {},
      ),
      StratumCheckboxTile(
        value: false,
        label: _digestLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.users),
        feedbackState: FeedbackState.negative,
        onChanged: (_) {},
      ),
    ]),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _amenitiesScenario, scene: _amenitiesScene),
    ExampleScenario(name: _eventScenario, scene: _eventScene),
    ExampleScenario(name: _signupScenario, scene: _signupScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
