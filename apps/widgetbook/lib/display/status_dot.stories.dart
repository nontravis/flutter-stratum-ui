import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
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
import 'status_dot_knobs.dart';

part 'status_dot.stories.g.dart';
part 'status_dot.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumStatusDot(color: ColorEnum.green, semanticsLabel: 'Online');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55651-42478',
  ),
  usage: _$usage,
  dos: [
    'Give `semanticsLabel` the status in words, such as `Online`, or use the '
        'decorative form beside text that already says it.',
    'Pick the hue from one set across the app, so green always means the same '
        'thing.',
  ],
  donts: [
    'Show a dot that must be understood on its own; the status indicator '
        'takes a label.',
    'Ring an avatar with the signal; the avatar status ring takes that.',
    'Show a count in a dot; the counter takes numbers.',
  ],
  accessibility: [
    'A screen reader reads `semanticsLabel` as one node; the decorative form '
        'adds no node.',
    'The dot takes no focus and no tap, so it adds no Tab stop.',
    'Color never carries the meaning alone: nearby text or `semanticsLabel` '
        'says it.',
    'The dot keeps its side at 200% text scale.',
    'Figma draws the dot at one side, so `size` changes nothing.',
  ],
);

const meta = Meta(StratumStatusDot.new, argsType: StatusDotKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Status dot',
  path: CatalogFolder.badgesAndTags,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _onlineLabel = SampleText(th: 'ออนไลน์', en: 'Online');

final _semanticsLabels = <RequiredPreset<String>>[
  RequiredPreset('Online', (context) => _onlineLabel.of(context)),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset(
    'Ring',
    (context) => WidgetStyle(
      border: Border.all(
        color: context.theme.color.border.defaults.contrast,
        width: context.theme.border.sm,
      ),
    ),
  ),
  Preset(
    'Purple',
    (context) => WidgetStyle(
      backgroundColor: context.theme.color.background.color.purple,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
StatusDotKnobsArgs _knobs() => StatusDotKnobsArgs(
  size: NullableEnumArg<WidgetSize>(null, values: const [WidgetSize.medium]),
  customSize: presetKnob('customSize', statusDotCustomSizePresets),
  semanticsLabel: requiredPresetKnob('semanticsLabel', _semanticsLabels),
  metrics: presetKnob('metrics', statusDotMetricsPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
StatusDotKnobsArgs _fixedKnobs() => StatusDotKnobsArgs.fixed(
  customSize: statusDotCustomSizePresets.first,
  semanticsLabel: _semanticsLabels.first,
  metrics: statusDotMetricsPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumStatusDot _frameChild(BuildContext context, StatusDotKnobsArgs args) =>
    const StratumStatusDot.decorative();

/// The dot of an Accessibility scenario: a labeled green dot.
Widget _labeled(BuildContext context) => StratumStatusDot(
  color: ColorEnum.green,
  semanticsLabel: _onlineLabel.of(context),
);

/// The Variants story: every hue.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: color.name,
            child: StratumStatusDot.decorative(color: color),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => args.decorative
      ? StratumStatusDot.decorative(
          color: args.color,
          size: args.size,
          customSize: args.customSize.build(context),
          metrics: args.metrics.build(context),
          customStyle: args.customStyle.build(context),
        )
      : StratumStatusDot(
          color: args.color,
          size: args.size,
          customSize: args.customSize.build(context),
          semanticsLabel: args.semanticsLabel.valueOf(context),
          metrics: args.metrics.build(context),
          customStyle: args.customStyle.build(context),
        ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _away = SampleText(th: 'ไม่อยู่', en: 'Away');
const _offline = SampleText(th: 'ออฟไลน์', en: 'Offline');

/// A dot with the word that says its meaning beside it.
Widget _dotWithText(
  BuildContext context, {
  required ColorEnum color,
  required SampleText text,
}) => RowLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: 8,
  children: [
    StratumStatusDot.decorative(color: color),
    Text(text.of(context)),
  ],
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _labeled,
    states: [
      AccessibilityState(
        name: _onlineLabel,
        cue: const SampleText(
          th: 'คำว่าออนไลน์ข้างจุดสีเขียว',
          en: 'The word Online beside a green dot',
        ),
        build: (context) =>
            _dotWithText(context, color: ColorEnum.green, text: _onlineLabel),
      ),
      AccessibilityState(
        name: _away,
        cue: const SampleText(
          th: 'คำว่าไม่อยู่ข้างจุดสีเหลืองอำพัน',
          en: 'The word Away beside an amber dot',
        ),
        build: (context) =>
            _dotWithText(context, color: ColorEnum.amber, text: _away),
      ),
      AccessibilityState(
        name: _offline,
        cue: const SampleText(
          th: 'คำว่าออฟไลน์ข้างจุดสีเทา',
          en: 'The word Offline beside a gray dot',
        ),
        build: (context) =>
            _dotWithText(context, color: ColorEnum.gray, text: _offline),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _chatScenario = 'Chat - who is online';
const _deliveryScenario = 'Food delivery - riders near the shop';
const _supportScenario = 'Help desk - agents on shift';

const _chatTitle = SampleText(th: 'รายชื่อเพื่อน', en: 'Friends');
const _chatFriendOne = SampleText(th: 'สมชาย', en: 'Somchai');
const _chatFriendTwo = SampleText(th: 'มาลี', en: 'Malee');
const _chatFriendThree = SampleText(th: 'วิชัย', en: 'Wichai');

const _deliveryTitle = SampleText(th: 'ไรเดอร์ใกล้ร้าน', en: 'Nearby riders');
const _riderOne = SampleText(th: 'ไรเดอร์ ณัฐ', en: 'Rider Nat');
const _riderTwo = SampleText(th: 'ไรเดอร์ แป้ง', en: 'Rider Pang');

const _supportTitle = SampleText(th: 'ทีมดูแลลูกค้า', en: 'Support team');
const _agentOne = SampleText(th: 'อรทัย', en: 'Orathai');
const _agentTwo = SampleText(th: 'ธนา', en: 'Thana');
const _agentThree = SampleText(th: 'พิมพ์ใจ', en: 'Pimjai');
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

/// One row: a presence dot, then [name] and the visible word [status], so the
/// hue never carries the meaning alone.
Widget _row(
  BuildContext context, {
  required SampleText name,
  required ColorEnum color,
  required SampleText status,
}) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: 8,
  children: [
    StratumStatusDot.decorative(color: color),
    Flexible(child: Text('${name.of(context)}, ${status.of(context)}')),
  ],
);

Widget _chatScene(BuildContext context) => _card(
  context,
  children: [
    Text(_chatTitle.of(context)),
    _row(
      context,
      name: _chatFriendOne,
      color: ColorEnum.green,
      status: _onlineLabel,
    ),
    _row(context, name: _chatFriendTwo, color: ColorEnum.amber, status: _away),
    _row(
      context,
      name: _chatFriendThree,
      color: ColorEnum.gray,
      status: _offline,
    ),
  ],
);

Widget _deliveryScene(BuildContext context) => _card(
  context,
  children: [
    Text(_deliveryTitle.of(context)),
    _row(
      context,
      name: _riderOne,
      color: ColorEnum.green,
      status: _onlineLabel,
    ),
    _row(context, name: _riderTwo, color: ColorEnum.red, status: _busy),
  ],
);

Widget _supportScene(BuildContext context) => _card(
  context,
  children: [
    Text(_supportTitle.of(context)),
    _row(
      context,
      name: _agentOne,
      color: ColorEnum.green,
      status: _onlineLabel,
    ),
    _row(context, name: _agentTwo, color: ColorEnum.red, status: _busy),
    _row(context, name: _agentThree, color: ColorEnum.gray, status: _offline),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _deliveryScenario, scene: _deliveryScene),
    ExampleScenario(name: _supportScenario, scene: _supportScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
