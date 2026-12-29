import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import '../kit/story_set.dart' show fixedBox;
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'slot_knobs.dart';

part 'slot.stories.g.dart';
part 'slot.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumSlot(name: 'Avatar', width: 64, height: 64);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000310-9233',
  ),
  usage: _$usage,
  dos: [
    'Name the slot after the content that belongs in it.',
    'Give it the width and height the real content will take.',
  ],
  donts: [
    'Ship a slot to end users; swap it for real content first.',
    'Use it as a loading or empty state.',
  ],
  accessibility: [
    'The slot is a dev-only placeholder: an app that never turns '
        'StratumSlot.alwaysVisible on never shows it to its end users, and a '
        'Developer tool that turns it on, such as this catalog, shows it as a '
        'debug build does. So screen reader, keyboard and focus, pointer, '
        'reduced motion, text scale, target size, contrast, color-only '
        'meaning, and customization do not apply to it.',
    'Loading, empty, error, and disabled states and the UX best-practice '
        'checks do not apply for the same reason.',
    'While StratumSlot.alwaysVisible is off, a release build keeps the size '
        'the slot takes in a debug build, paints no outline or label, and adds '
        'nothing to the semantics tree. Turning it on makes a release build '
        'draw, read, and select the slot as a debug build does.',
  ],
);

const meta = Meta(StratumSlot.new, argsType: SlotKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Slot',
  path: CatalogSection.utility.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SlotKnobsArgs _knobs() =>
    SlotKnobsArgs(padding: presetKnob('padding', _paddings));

final _paddings = <Preset<EdgeInsets>>[
  const Preset.none(),
  Preset(
    'space.md all sides',
    (context) => EdgeInsets.all(context.theme.space.md),
  ),
];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SlotKnobsArgs _fixedKnobs() => SlotKnobsArgs.fixed(padding: _paddings.first);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSlot _frameChild(BuildContext context, SlotKnobsArgs args) =>
    const StratumSlot();

/// The box a slot fills when its width or height knob is unset: a slot has no
/// size of its own, so the frame would stretch it over the whole stage.
const _unsetBox = (width: 240.0, height: 120.0);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => PlaygroundFrame(
    child: fixedBox(
      width: args.width ?? _unsetBox.width,
      height: args.height ?? _unsetBox.height,
      child: Story.defaultSetup(context, child, args),
    ),
  ),
  builder: (context, args) => StratumSlot(
    height: args.height,
    width: args.width,
    padding: args.padding.build(context),
    name: args.name,
  ),
);

/// A slot in the box it fills when its width and height are unset: it has no
/// size of its own.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'size',
      cells: [
        VariantCell(
          caption: 'unset',
          child: fixedBox(
            width: _unsetBox.width,
            height: _unsetBox.height,
            child: const StratumSlot(),
          ),
        ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: (context) => const StratumSlot()),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _chatScenario = 'Chat: contact list with avatars still to build';
const _homeScenario = 'Real estate: listing with the photo still to build';
const _musicScenario = 'Music streaming: player with album art still to build';

const _avatarPart = 'avatar';
const _photoPart = 'listing photo';
const _coverPart = 'album cover';

const _contacts = [
  (
    name: SampleText(th: 'คุณสมศรี ใจดี', en: 'Somsri Jaidee'),
    message: SampleText(th: 'ถึงร้านแล้วนะคะ', en: 'I am at the shop'),
  ),
  (
    name: SampleText(th: 'พี่แดง', en: 'Daeng'),
    message: SampleText(th: 'ประมาณ 14:30 ครับ', en: 'Around 14:30'),
  ),
  (
    name: SampleText(th: 'ป้านิ่ม', en: 'Auntie Nim'),
    message: SampleText(th: 'ขอบคุณจ้ะ', en: 'Thank you'),
  ),
];

const _listingPrice = SampleText(th: '฿3,250,000', en: '฿3,250,000');
const _listingTitle = SampleText(
  th: 'คอนโด 2 ห้องนอน ใกล้รถไฟฟ้า',
  en: '2-bedroom condo near the skytrain',
);
const _listingSize = SampleText(
  th: '58 ตร.ม. · ชั้น 12',
  en: '58 sq m · 12th floor',
);

const _trackTitle = SampleText(th: 'รอยยิ้มในสายฝน', en: 'Smile in the Rain');
const _trackArtist = SampleText(th: 'วงสายลมเหนือ', en: 'Sai Lom Nuea');
const _trackTime = SampleText(th: '01:42 / 03:35', en: '01:42 / 03:35');

Widget _chatScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: space.md,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      for (final contact in _contacts)
        RowLayout(
          gap: space.md,
          children: [
            const StratumSlot(name: _avatarPart, width: 56, height: 56),
            Flexible(
              child: ColumnLayout(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(contact.name.of(context)),
                  Text(contact.message.of(context)),
                ],
              ),
            ),
          ],
        ),
    ],
  );
}

Widget _homeScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      const StratumSlot(name: _photoPart, height: 180),
      Text(_listingPrice.of(context)),
      Text(_listingTitle.of(context)),
      Text(_listingSize.of(context)),
    ],
  );
}

Widget _musicScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      const StratumSlot(name: _coverPart, width: 220, height: 220),
      Text(_trackTitle.of(context)),
      Text(_trackArtist.of(context)),
      Text(_trackTime.of(context)),
    ],
  );
}

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _homeScenario, scene: _homeScene),
    ExampleScenario(name: _musicScenario, scene: _musicScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
