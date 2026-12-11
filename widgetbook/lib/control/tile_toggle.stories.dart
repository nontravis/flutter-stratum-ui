import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/tile_toggle.dart';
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
import 'tile_toggle_knobs.dart';

part 'tile_toggle.stories.g.dart';
part 'tile_toggle.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumTileToggle(
  value: true,
  label: 'Wi-Fi',
  icon: const Icon(PhosphorIconsRegular.wifiHigh),
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55600-42353',
  ),
  usage: _$usage,
  dos: [
    'Put the setting in label, such as "Wi-Fi": the label is the name a '
        'screen reader reads, and a tap anywhere on the tile switches it.',
    'Lay four or more tiles in a group and give each the same customSize: a '
        'tile is square, and the group wraps them to the next line when a line '
        'is full.',
    'Use it for a setting that takes effect at once, and pass loading while '
        'the change is saved.',
    'Pass null as the value for a master switch when only some settings '
        'below it are on, and set it again from them.',
  ],
  donts: [
    'Use it when a setting needs an icon or a description to be understood; '
        'use CardToggle instead.',
    'Use it for settings that stack in one column; use LeftToggle or '
        'RightToggle instead.',
    'Use it for a choice applied only after the user submits a form; use a '
        'checkbox tile instead.',
    'Use it for one choice among several; use a radio tile instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one switch, on or off, '
        'and enabled or not; a mixed tile reads "Partly on" and a loading one '
        '"Saving", or the mixedLabel and loadingLabel given; the icon reads '
        'nothing.',
    'The whole tile is one Tab stop; Enter and Space run onChanged and the '
        'focus ring draws around the tile; a loading tile keeps its Tab stop '
        'and ignores them.',
    'A tap on the tile, Enter, or Space does what a drag of the knob does.',
    'The tile wraps its label at any text scale and grows taller, and the '
        'track keeps its size.',
    'The knob sits at the end when on, a dash shows when mixed, and the '
        'label reads muted while the tile is off, so nothing rests on color '
        'alone.',
    'The change jumps to its end look and the spinner arc holds still when '
        'motion is reduced.',
  ],
);

const meta = Meta(StratumTileToggle.new, argsType: TileToggleKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Tile toggle',
  path: CatalogFolder.toggle,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma TileToggle set draws.
const _tileSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a tile gets in a story, about a third of a phone's content width.
const _tileWidth = 160.0;

const _wifiLabel = SampleText(th: 'ไวไฟ', en: 'Wi-Fi');
const _bluetoothLabel = SampleText(th: 'บลูทูธ', en: 'Bluetooth');
const _airplaneLabel = SampleText(th: 'โหมดเครื่องบิน', en: 'Airplane mode');
const _longLabel = SampleText(
  th: 'แจ้งเตือนเมื่อมีอุปกรณ์แปลกหน้าเข้าสู่ระบบ',
  en: 'Alert me when an unknown device signs in',
);
const _loginAlertsLabel = SampleText(
  th: 'แจ้งเตือนเข้าระบบ',
  en: 'Login alerts',
);
const _mixedLabels = SampleText(th: 'เปิดบางส่วน', en: 'Some on');
const _savingLabels = SampleText(
  th: 'กำลังบันทึกการตั้งค่า',
  en: 'Saving setting',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _mixedLabelPresets = <Preset<String>>[
  const Preset.none(),
  _sample(_mixedLabels),
];
final _loadingLabelPresets = <Preset<String>>[
  const Preset.none(),
  _sample(_savingLabels),
];

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumToggleCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumToggleCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      knobColor: context.theme.color.icon.color.brand,
      markColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
TileToggleKnobsArgs _knobs() => TileToggleKnobsArgs(
  value: NullableBoolArg(false, name: 'value'),
  mixedLabel: presetKnob('mixedLabel', _mixedLabelPresets),
  loadingLabel: presetKnob('loadingLabel', _loadingLabelPresets),
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _tileSizes),
  customSize: presetKnob('customSize', tileToggleCustomSizePresets),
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
TileToggleKnobsArgs _fixedKnobs() => TileToggleKnobsArgs.fixed(
  mixedLabel: _mixedLabelPresets.first,
  loadingLabel: _loadingLabelPresets.first,
  customSize: tileToggleCustomSizePresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTileToggle _frameChild(BuildContext context, TileToggleKnobsArgs args) =>
    const StratumTileToggle(value: false, label: 'Wi-Fi', onChanged: null);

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

  final bool? initial;
  final Widget Function(
    BuildContext context,
    bool? value,
    ValueChanged<bool?> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late bool? _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The tile with an icon, the Accessibility scenarios' component.
Widget _tile(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => _inCell(
    StratumTileToggle(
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
    name: const SampleText(th: 'เปิด', en: 'On'),
    cue: const SampleText(th: 'ปุ่มกลมอยู่ปลายราง', en: 'The knob at the end'),
    build: (context) => _inCell(
      StratumTileToggle(
        value: true,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.wifiHigh),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิด', en: 'Off'),
    cue: const SampleText(
      th: 'ปุ่มกลมอยู่ต้นราง และป้ายกำกับสีจาง',
      en: 'The knob at the start and the muted label',
    ),
    build: (context) => _inCell(
      StratumTileToggle(
        value: false,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.wifiHigh),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เปิดบางส่วน', en: 'Mixed'),
    cue: const SampleText(
      th: 'เส้นขีดกลางราง',
      en: 'The dash across the track',
    ),
    build: (context) => _inCell(
      StratumTileToggle(
        value: null,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.wifiHigh),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนปุ่มกลม',
      en: 'The spinner arc in place of the knob',
    ),
    build: (context) => _inCell(
      StratumTileToggle(
        value: true,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.wifiHigh),
        loading: true,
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
      StratumTileToggle(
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
      StratumTileToggle(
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
    StratumTileToggle(
      value: triggered,
      label: _wifiLabel.of(context),
      onChanged: (_) {},
    ),
  ),
);

const _gestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(
      th: 'ลากปุ่มกลมบนรางไปอีกด้าน',
      en: 'Drag the knob along the track',
    ),
    alternative: SampleText(
      th: 'แตะที่ไทล์ หรือกด Tab ไปที่ไทล์แล้วกด Enter หรือ Space',
      en: 'Tap the tile, or Tab to it and press Enter or Space',
    ),
  ),
];

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
  bool loading,
  bool readOnly,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'loading',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    loading: true,
    readOnly: false,
  ),
  (
    name: 'read-only',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: true,
  ),
];

/// The values one Variants row draws, with the label beside each.
const _variantValues = <(String, bool?)>[
  ('off', false),
  ('on', true),
  ('mixed', null),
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
              for (final (name, value) in _variantValues)
                VariantCell(
                  caption: '${size.name} $name',
                  child: _inCell(
                    StratumTileToggle(
                      value: value,
                      label: _wifiLabel.of(context),
                      icon: const Icon(PhosphorIconsRegular.wifiHigh),
                      style: style,
                      size: size,
                      state: variant.state,
                      feedbackState: variant.feedbackState,
                      disabled: variant.disabled,
                      loading: variant.loading,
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
                StratumTileToggle(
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
StratumTileToggle _playgroundField(
  BuildContext context,
  TileToggleKnobsArgs args, {
  required bool? value,
  required ValueChanged<bool?> onChanged,
}) => StratumTileToggle(
  value: value,
  label: args.label,
  icon: slotFor(context, args.icon, name: 'icon'),
  mixedLabel: args.mixedLabel.build(context),
  loadingLabel: args.loadingLabel.build(context),
  feedbackState: args.feedbackState,
  style: args.style,
  size: args.size,
  customSize: args.customSize.build(context),
  state: args.state,
  disabled: args.disabled,
  loading: args.loading,
  themeMode: args.themeMode,
  onChanged: onChanged,
  customStyle: args.customStyle.build(context),
);

/// The Playground's stage: a host that keeps the value the user switches to
/// until a knob changes `value`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  TileToggleKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey(args.value),
    initial: args.value,
    builder: (context, value, set) {
      final report = reportValue<bool?>(context, 'onChanged');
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
    gestureAlternatives: _gestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _quickScenario = 'Phone - quick settings';
const _adminScenario = 'Admin - saving a flag';
const _securityScenario = 'Account - a setting that failed to save';

const _quickTitle = SampleText(th: 'การตั้งค่าด่วน', en: 'Quick settings');
const _adminTitle = SampleText(th: 'ฟีเจอร์ทดลอง', en: 'Experiments');
const _securityTitle = SampleText(th: 'ความปลอดภัย', en: 'Security');
const _betaLabel = SampleText(th: 'หน้าชำระเงินใหม่', en: 'New checkout');
const _darkLabel = SampleText(th: 'โหมดมืด', en: 'Dark mode');

Widget _quickScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_quickTitle.of(context)),
    _grid(context, [
      _Live(
        initial: true,
        builder: (context, on, set) => StratumTileToggle(
          value: on,
          label: _wifiLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.wifiHigh),
          onChanged: set,
        ),
      ),
      _Live(
        initial: false,
        builder: (context, on, set) => StratumTileToggle(
          value: on,
          label: _bluetoothLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.bluetooth),
          onChanged: set,
        ),
      ),
      _Live(
        initial: false,
        builder: (context, on, set) => StratumTileToggle(
          value: on,
          label: _airplaneLabel.of(context),
          icon: const Icon(PhosphorIconsRegular.airplane),
          onChanged: set,
        ),
      ),
    ]),
  ],
);

Widget _adminScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_adminTitle.of(context)),
    _grid(context, [
      StratumTileToggle(
        value: true,
        label: _betaLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.sparkle),
        loading: true,
        onChanged: (_) {},
      ),
      StratumTileToggle(
        value: false,
        label: _darkLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.moon),
        onChanged: (_) {},
      ),
    ]),
  ],
);

Widget _securityScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_securityTitle.of(context)),
    _grid(context, [
      StratumTileToggle(
        value: false,
        label: _loginAlertsLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.shieldCheck),
        feedbackState: FeedbackState.negative,
        onChanged: (_) {},
      ),
      StratumTileToggle(
        value: true,
        label: _wifiLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.lock),
        onChanged: (_) {},
      ),
    ]),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _quickScenario, scene: _quickScene),
    ExampleScenario(name: _adminScenario, scene: _adminScene),
    ExampleScenario(name: _securityScenario, scene: _securityScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
