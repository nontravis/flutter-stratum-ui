import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_tile.dart';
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
import 'radio_tile_knobs.dart';

part 'radio_tile.stories.g.dart';
part 'radio_tile.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => RadioGroup<String>(
  groupValue: 'car',
  onChanged: (value) {},
  child: const RowLayout(
    gap: 12,
    children: [
      Expanded(
        child: StratumRadioTile<String>(
          value: 'car',
          label: 'Car',
          icon: Icon(PhosphorIconsRegular.car),
        ),
      ),
      Expanded(
        child: StratumRadioTile<String>(
          value: 'bus',
          label: 'Bus',
          icon: Icon(PhosphorIconsRegular.bus),
        ),
      ),
    ],
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55596-51475',
  ),
  usage: _$usage,
  dos: [
    'Wrap the tiles of one question in one RadioGroup of the same value type, '
        'at least two tiles; the group holds the pick and reports a change.',
    'Put the option in label, such as "Car": the label is the name a screen '
        'reader reads, and a tap anywhere on the tile picks it.',
    'Lay the tiles in a group and give each the same customSize: a tile is '
        'square, and the group wraps them to the next line when a line is '
        'full.',
    'Give every tile of a set an icon, or none of them, so the set reads as '
        'equals.',
  ],
  donts: [
    'Use it outside a RadioGroup: a debug build asserts.',
    'Use it when an option needs a description to be understood; use '
        'RadioCard instead.',
    'Use it for options that read as a vertical list; use a radio row '
        'instead.',
    'Use it when several answers may hold at once; use a checkbox tile '
        'instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one node, with selected '
        'or not in a mutually exclusive group, and enabled or not, whether '
        'or not the badge shows; the icon reads nothing.',
    'Tab enters the group on the selected tile, else the first enabled one; '
        'the arrow keys move the pick and Space picks the focused tile, with '
        'the focus ring around the tile.',
    'The tile wraps its label at any text scale and grows taller, and the '
        'badge keeps its size.',
    'A picked tile draws a badge with an inner dot and a thicker border, so '
        'nothing rests on color alone.',
    'The change jumps to its end look when motion is reduced.',
  ],
);

const meta = Meta(StratumRadioTile.new, argsType: RadioTileKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Radio tile',
  path: CatalogFolder.radio,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma RadioTile set draws.
const _tileSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a tile gets in a story, about a third of a phone's content width.
const _tileWidth = 160.0;

/// The width of a row of two tiles and the gap between them.
const _pairWidth = 2 * _tileWidth + 12;

const _carLabel = SampleText(th: 'รถยนต์', en: 'Car');
const _busLabel = SampleText(th: 'รถบัส', en: 'Bus');
const _trainLabel = SampleText(th: 'รถไฟ', en: 'Train');
const _longLabel = SampleText(
  th: 'รถรับส่งสำหรับผู้ใช้รถเข็นและมีทางลาด',
  en: 'Shuttle with a ramp for wheelchair users',
);

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumRadioCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumRadioCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      knobColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
RadioTileKnobsArgs _knobs() => RadioTileKnobsArgs(
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _tileSizes),
  customSize: presetKnob('customSize', radioTileCustomSizePresets),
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
RadioTileKnobsArgs _fixedKnobs() => RadioTileKnobsArgs.fixed(
  customSize: radioTileCustomSizePresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRadioTile<String> _frameChild(
  BuildContext context,
  RadioTileKnobsArgs args,
) => const StratumRadioTile<String>(value: 'car', label: 'Car');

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

/// Holds the group value a story's tiles share and sets it on each pick, so a
/// tile answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({
    super.key,
    required this.initial,
    this.onChanged,
    required this.builder,
  });

  final String? initial;
  final ValueChanged<String?>? onChanged;
  final Widget Function(BuildContext context, String? group) builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late String? _group = widget.initial;

  @override
  Widget build(BuildContext context) => RadioGroup<String>(
    groupValue: _group,
    onChanged: (next) {
      widget.onChanged?.call(next);
      setState(() => _group = next);
    },
    child: Builder(builder: (context) => widget.builder(context, _group)),
  );
}

/// The tile [value] with its icon.
StratumRadioTile<String> _mode(
  BuildContext context,
  String value,
  SampleText label,
  IconData icon,
) => StratumRadioTile<String>(
  value: value,
  label: label.of(context),
  icon: Icon(icon),
);

/// Two tiles of one group, the first picked: the Accessibility scenarios'
/// component, so the keyboard scene has a group to move through.
Widget _pair(BuildContext context) => _Live(
  initial: 'car',
  builder: (context, group) => _inCell(
    width: _pairWidth,
    _grid(context, [
      _mode(context, 'car', _carLabel, PhosphorIconsRegular.car),
      _mode(context, 'bus', _busLabel, PhosphorIconsRegular.bus),
    ]),
  ),
);

/// One tile in a group of its own, picked or not.
Widget _single({
  required bool picked,
  required String label,
  FeedbackState? feedbackState,
  bool disabled = false,
}) => RadioGroup<String>(
  groupValue: picked ? 'only' : null,
  onChanged: (_) {},
  child: _inCell(
    StratumRadioTile<String>(
      value: 'only',
      label: label,
      icon: const Icon(PhosphorIconsRegular.car),
      feedbackState: feedbackState,
      disabled: disabled,
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เลือกแล้ว', en: 'Selected'),
    cue: const SampleText(
      th: 'ป้ายจุดตรงกลางที่มุมและเส้นขอบที่หนาขึ้น',
      en: 'The dot badge in the corner and a thicker border',
    ),
    build: (context) => _single(picked: true, label: _carLabel.of(context)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'เส้นขอบสีแสดงข้อผิดพลาดที่หนาขึ้น',
      en: 'A thicker negative border',
    ),
    build: (context) => _single(
      picked: false,
      label: _carLabel.of(context),
      feedbackState: FeedbackState.negative,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'สีจางและไม่มีวงโฟกัส',
      en: 'Faded colors and no focus ring',
    ),
    build: (context) =>
        _single(picked: true, label: _carLabel.of(context), disabled: true),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่ไทล์', en: 'Press the tile'),
  build: (context, triggered) =>
      _single(picked: triggered, label: _carLabel.of(context)),
);

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
  ),
];

/// The label shapes one Variants section draws, with the caption beside each.
typedef _Labels = ({String name, bool icon, bool long});

const _labels = <_Labels>[
  (name: 'label only', icon: false, long: false),
  (name: 'icon', icon: true, long: false),
  (name: 'long label wraps', icon: true, long: true),
];

/// Every style at every size and pick, one section per style and state, then
/// one section per style of the label shapes.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _tileSizes)
              for (final (name, picked) in const [('off', false), ('on', true)])
                VariantCell(
                  caption: '${size.name} $name',
                  child: RadioGroup<String>(
                    groupValue: picked ? 'only' : null,
                    onChanged: (_) {},
                    child: _inCell(
                      StratumRadioTile<String>(
                        value: 'only',
                        label: _carLabel.of(context),
                        icon: const Icon(PhosphorIconsRegular.car),
                        style: style,
                        size: size,
                        state: variant.state,
                        feedbackState: variant.feedbackState,
                        disabled: variant.disabled,
                      ),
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
              child: RadioGroup<String>(
                groupValue: 'only',
                onChanged: (_) {},
                child: _inCell(
                  StratumRadioTile<String>(
                    value: 'only',
                    label: (labels.long ? _longLabel : _carLabel).of(context),
                    icon: labels.icon
                        ? const Icon(PhosphorIconsRegular.car)
                        : null,
                    style: style,
                  ),
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The Playground's tiles, drawn from [args]: the tile under test and a
/// sibling of the same group.
Widget _playgroundField(BuildContext context, RadioTileKnobsArgs args) =>
    _inCell(
      width: _pairWidth,
      _grid(context, [
        StratumRadioTile<String>(
          value: args.value,
          label: args.label,
          icon: slotFor(context, args.icon, name: 'icon'),
          feedbackState: args.feedbackState,
          style: args.style,
          size: args.size,
          customSize: args.customSize.build(context),
          state: args.state,
          disabled: args.disabled,
          themeMode: args.themeMode,
          customStyle: args.customStyle.build(context),
        ),
        StratumRadioTile<String>(
          value: '${args.value} sibling',
          label: _busLabel.of(context),
          icon: slotFor(context, args.icon, name: 'icon'),
          style: args.style,
          size: args.size,
          customSize: args.customSize.build(context),
          themeMode: args.themeMode,
          customStyle: args.customStyle.build(context),
        ),
      ]),
    );

/// The Playground's stage: a group that keeps the pick the user makes until a
/// knob changes `value` or `selected`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RadioTileKnobsArgs args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => _Live(
      key: ValueKey((args.value, args.selected)),
      initial: args.selected ? args.value : null,
      onChanged: reportValue<String?>(context, 'onChanged'),
      builder: (context, group) => _playgroundField(context, args),
    ),
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: _frameChild,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _pair,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _commuteScenario = 'Commute - choosing how to travel';
const _shuttleScenario = 'Airport - transfer with one unavailable';
const _surveyScenario = 'Survey - an unanswered question';

const _commuteTitle = SampleText(
  th: 'คุณเดินทางอย่างไร',
  en: 'How do you travel?',
);
const _transferTitle = SampleText(
  th: 'รถรับส่งสนามบิน',
  en: 'Airport transfer',
);
const _taxiLabel = SampleText(th: 'แท็กซี่', en: 'Taxi');
const _shuttleLabel = SampleText(th: 'รถรับส่ง', en: 'Shuttle bus');
const _surveyTitle = SampleText(
  th: 'คุณมักเดินทางด้วยอะไร',
  en: 'What do you usually take?',
);

Widget _commuteScene(BuildContext context) => _Live(
  initial: 'bus',
  builder: (context, group) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_commuteTitle.of(context)),
      _grid(context, [
        _mode(context, 'car', _carLabel, PhosphorIconsRegular.car),
        _mode(context, 'bus', _busLabel, PhosphorIconsRegular.bus),
        _mode(context, 'train', _trainLabel, PhosphorIconsRegular.train),
      ]),
    ],
  ),
);

Widget _shuttleScene(BuildContext context) => _Live(
  initial: 'taxi',
  builder: (context, group) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_transferTitle.of(context)),
      _grid(context, [
        _mode(context, 'taxi', _taxiLabel, PhosphorIconsRegular.car),
        StratumRadioTile<String>(
          value: 'shuttle',
          label: _shuttleLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.bus),
          disabled: true,
        ),
      ]),
    ],
  ),
);

Widget _surveyScene(BuildContext context) => _Live(
  initial: null,
  builder: (context, group) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_surveyTitle.of(context)),
      _grid(context, [
        StratumRadioTile<String>(
          value: 'car',
          label: _carLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.car),
          feedbackState: FeedbackState.negative,
        ),
        StratumRadioTile<String>(
          value: 'train',
          label: _trainLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.train),
          feedbackState: FeedbackState.negative,
        ),
      ]),
    ],
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _commuteScenario, scene: _commuteScene),
    ExampleScenario(name: _shuttleScenario, scene: _shuttleScene),
    ExampleScenario(name: _surveyScenario, scene: _surveyScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
