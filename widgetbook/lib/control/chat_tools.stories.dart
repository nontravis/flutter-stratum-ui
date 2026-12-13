import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_tools.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import 'chat_tools_knobs.dart';

part 'chat_tools.stories.g.dart';
part 'chat_tools.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumChatTools(
  canSend: true,
  onAttachFilePressed: () {},
  onTakePhotoPressed: () {},
  onAddMediaPressed: () {},
  onAddEmojiPressed: () {},
  onSendPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000243-6610',
  ),
  usage: _$usage,
  dos: [
    'Let the composer drive it: pass canSend from the composer, which owns '
        'the rule for when a message can go.',
    'Pass a callback for each tool the thread supports: a tool shows only '
        'with its show flag on and its callback set.',
    'Pass streaming while a response arrives, so send becomes stop.',
  ],
  donts: [
    'Place it alone in a product screen; build the chat message input '
        'instead.',
    'Read the message field from inside the row; the row stays a dumb row.',
    'Hide send: it always shows, and canSend disables it when no message '
        'can go.',
  ],
  accessibility: [
    'Every control is icon-only, so each reads its label, in English or '
        'Thai, as the name of a button.',
    'Tab moves across file, camera, media, emoji, and send; Enter or Space '
        'presses the focused one.',
    'Each control grows to the platform tap target minimum: 48 on Android, '
        '44 on iOS, 24 on desktop and web.',
    'A disabled row runs no callback, and its labels stay readable.',
    'Send and stop swap at once while the app reduces motion.',
  ],
);

const meta = Meta(StratumChatTools.new, argsType: ChatToolsKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chat tools',
  path: CatalogSection.control.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks.
ChatToolsKnobsArgs _knobs() => ChatToolsKnobsArgs(
  customStyle: presetKnob('customStyle', chatToolsCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChatToolsKnobsArgs _fixedKnobs() =>
    ChatToolsKnobsArgs.fixed(customStyle: chatToolsCustomStylePresets.first);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChatTools _frameChild(BuildContext context, ChatToolsKnobsArgs args) =>
    const StratumChatTools();

/// A row whose callbacks do nothing; the show flags pick the tools it carries.
Widget _row({
  bool showFile = true,
  bool showCamera = true,
  bool showMedia = true,
  bool showEmoji = true,
  bool canSend = true,
  bool streaming = false,
  bool disabled = false,
}) => StratumChatTools(
  showFile: showFile,
  showCamera: showCamera,
  showMedia: showMedia,
  showEmoji: showEmoji,
  canSend: canSend,
  streaming: streaming,
  disabled: disabled,
  onAttachFilePressed: () {},
  onTakePhotoPressed: () {},
  onAddMediaPressed: () {},
  onAddEmojiPressed: () {},
  onSendPressed: () {},
  onStopPressed: () {},
);

/// The Accessibility scenarios' component.
Widget _accessible(BuildContext context) => _row();

/// A response that starts to stream: send becomes stop.
final _morph = MotionTrigger(
  label: const SampleText(th: 'เริ่มสตรีมคำตอบ', en: 'A response starts'),
  build: (context, triggered) => _row(streaming: triggered),
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ส่งได้', en: 'Ready to send'),
    cue: const SampleText(
      th: 'ไอคอนเครื่องบินกระดาษและชื่อปุ่มส่ง',
      en: 'The paper plane glyph and the Send name',
    ),
    build: (context) => _row(),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ส่งไม่ได้', en: 'Cannot send'),
    cue: const SampleText(
      th: 'ปุ่มส่งจางลงและอ่านว่าปิดใช้งาน',
      en: 'Send fades and reads as disabled',
    ),
    build: (context) => _row(canSend: false),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังสตรีม', en: 'Streaming'),
    cue: const SampleText(
      th: 'ไอคอนหยุดและชื่อปุ่มหยุด',
      en: 'The stop glyph and the Stop name',
    ),
    build: (context) => _row(streaming: true),
  ),
];

/// The tools a thread supports, then the send states, then a disabled row.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'tools',
      cells: [
        VariantCell(caption: 'every tool', child: _row()),
        VariantCell(
          caption: 'emoji only',
          child: _row(showFile: false, showCamera: false, showMedia: false),
        ),
        VariantCell(
          caption: 'no tools',
          child: _row(
            showFile: false,
            showCamera: false,
            showMedia: false,
            showEmoji: false,
          ),
        ),
        const VariantCell(
          caption: 'no callbacks',
          child: StratumChatTools(canSend: true, onSendPressed: _noop),
        ),
      ],
    ),
    VariantSection(
      title: 'send',
      cells: [
        VariantCell(caption: 'can send', child: _row()),
        VariantCell(caption: 'cannot send', child: _row(canSend: false)),
        VariantCell(caption: 'streaming', child: _row(streaming: true)),
      ],
    ),
    VariantSection(
      title: 'disabled',
      cells: [VariantCell(caption: 'disabled', child: _row(disabled: true))],
    ),
  ],
);

void _noop() {}

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChatTools(
    showFile: args.showFile,
    showCamera: args.showCamera,
    showMedia: args.showMedia,
    showEmoji: args.showEmoji,
    canSend: args.canSend,
    streaming: args.streaming,
    attachFileLabel: args.attachFileLabel,
    takePhotoLabel: args.takePhotoLabel,
    addMediaLabel: args.addMediaLabel,
    addEmojiLabel: args.addEmojiLabel,
    sendLabel: args.sendLabel,
    stopLabel: args.stopLabel,
    disabled: args.disabled,
    customStyle: args.customStyle.build(context),
    onAttachFilePressed: reportCallback(context, 'onAttachFilePressed'),
    onTakePhotoPressed: reportCallback(context, 'onTakePhotoPressed'),
    onAddMediaPressed: reportCallback(context, 'onAddMediaPressed'),
    onAddEmojiPressed: reportCallback(context, 'onAddEmojiPressed'),
    onSendPressed: reportCallback(context, 'onSendPressed'),
    onStopPressed: reportCallback(context, 'onStopPressed'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _accessible,
    motionTrigger: _morph,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _supportScenario = 'Support - a chat with every tool';
const _messagingScenario = 'Messaging - text and emoji only';
const _assistantScenario = 'Assistant - a response streams';

const _supportText = SampleText(
  th: 'แนบใบเสร็จหรือถ่ายรูปสินค้าได้เลยค่ะ',
  en: 'Attach the receipt or take a photo of the item.',
);
const _messagingText = SampleText(
  th: 'ไปกินข้าวเที่ยงกันไหม',
  en: 'Lunch at noon?',
);
const _assistantText = SampleText(
  th: 'กำลังสรุปรายงานให้คุณ',
  en: 'Summarizing the report for you.',
);

Widget _scene(BuildContext context, SampleText text, Widget tools) =>
    ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xs,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        StratumSlot(name: text.of(context)),
        tools,
      ],
    );

Widget _supportScene(BuildContext context) =>
    _scene(context, _supportText, _row());

Widget _messagingScene(BuildContext context) => _scene(
  context,
  _messagingText,
  _row(showFile: false, showCamera: false, showMedia: false),
);

Widget _assistantScene(BuildContext context) => _scene(
  context,
  _assistantText,
  _row(showFile: false, showCamera: false, showMedia: false, streaming: true),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _supportScenario, scene: _supportScene),
    ExampleScenario(name: _messagingScenario, scene: _messagingScene),
    ExampleScenario(name: _assistantScenario, scene: _assistantScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
