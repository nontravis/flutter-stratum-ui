import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_divider/stratum_chat_divider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_divider.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'chat_divider_knobs.dart';

part 'chat_divider.stories.g.dart';
part 'chat_divider.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumChatDivider(day: DateTime.now());

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000243-11057',
  ),
  usage: _$usage,
  dos: [
    'Pass the day the messages below were sent: the divider words it as '
        'Today, Yesterday, or a short date in the reader\'s language.',
    'Pass now only to pin the clock, such as in a test or a screenshot.',
    'Pass label for a boundary that is not a day, such as a new '
        'conversation.',
  ],
  donts: [
    'Pass a full timestamp as the label; the divider marks where a group '
        'starts, not when each message was sent.',
    'Use it to separate sections outside a chat thread; that takes the '
        'horizontal divider.',
    'Add one when the thread has no grouping to mark.',
  ],
  accessibility: [
    'The label reads as one node in reading order, so a screen reader '
        'announces where the day changes.',
    'The two side lines add no node.',
    'A long label wraps in its badge at any text scale; the lines shrink '
        'and the row grows taller.',
  ],
);

const meta = Meta(StratumChatDivider.new, argsType: ChatDividerKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chat divider',
  path: CatalogFolder.chat,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ChatDividerKnobsArgs _knobs() => ChatDividerKnobsArgs(
  day: RequiredPresetArg(
    chatDividerDayPresets.first,
    name: 'day',
    values: chatDividerDayPresets,
  ),
  now: presetKnob('now', chatDividerNowPresets),
  customStyle: presetKnob('customStyle', chatDividerCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChatDividerKnobsArgs _fixedKnobs() => ChatDividerKnobsArgs.fixed(
  day: chatDividerDayPresets.first,
  now: chatDividerNowPresets.first,
  customStyle: chatDividerCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChatDivider _frameChild(
  BuildContext context,
  ChatDividerKnobsArgs args,
) => StratumChatDivider(day: DateTime.now());

/// The divider the Accessibility scenarios draw.
Widget _divider(BuildContext context) =>
    StratumChatDivider(day: DateTime.now());

const _newChatLabel = SampleText(th: 'แชตใหม่', en: 'New chat');

/// The three ways a day reads, each with its side lines, then the label
/// alone and an own label.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'day',
      cells: [
        for (final preset in chatDividerDayPresets)
          VariantCell(
            caption: preset.name,
            child: StratumChatDivider(day: preset.valueOf(context)),
          ),
      ],
    ),
    VariantSection(
      title: 'show divider',
      cells: [
        VariantCell(
          caption: 'on',
          child: StratumChatDivider(day: DateTime.now()),
        ),
        VariantCell(
          caption: 'off',
          child: StratumChatDivider(day: DateTime.now(), showDivider: false),
        ),
      ],
    ),
    VariantSection(
      title: 'label',
      cells: [
        VariantCell(
          caption: 'own label',
          child: StratumChatDivider(
            day: DateTime.now(),
            label: _newChatLabel.of(context),
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChatDivider(
    day: args.day.valueOf(context),
    now: args.now.build(context),
    showDivider: args.showDivider,
    label: args.label,
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _divider),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _openingScenario = 'Messaging - a thread opens on today';
const _olderScenario = 'Support - an older conversation reads a date';
const _sessionScenario = 'Assistant - a new session starts with its own label';
const _pinnedScenario = 'Team - the day label alone above a pinned message';

Widget _scene(BuildContext context, List<Widget> children) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.xs,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: children,
);

Widget _openingScene(BuildContext context) => _scene(context, [
  const StratumSlot(name: 'Message from yesterday'),
  StratumChatDivider(day: DateTime.now()),
  const StratumSlot(name: 'Message from today'),
]);

Widget _olderScene(BuildContext context) {
  final today = DateTime.now();
  return _scene(context, [
    StratumChatDivider(day: DateTime(today.year, today.month, today.day - 12)),
    const StratumSlot(name: 'Message'),
    StratumChatDivider(day: DateTime(today.year, today.month, today.day - 1)),
    const StratumSlot(name: 'Message'),
  ]);
}

Widget _sessionScene(BuildContext context) => _scene(context, [
  StratumChatDivider(day: DateTime.now(), label: _newChatLabel.of(context)),
  const StratumSlot(name: 'Assistant message'),
]);

Widget _pinnedScene(BuildContext context) => _scene(context, [
  StratumChatDivider(day: DateTime.now(), showDivider: false),
  const StratumSlot(name: 'Pinned message'),
]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _openingScenario, scene: _openingScene),
    ExampleScenario(name: _olderScenario, scene: _olderScene),
    ExampleScenario(name: _sessionScenario, scene: _sessionScene),
    ExampleScenario(name: _pinnedScenario, scene: _pinnedScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
