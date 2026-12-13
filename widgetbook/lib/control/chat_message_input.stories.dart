import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message_input/stratum_chat_message_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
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
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'chat_message_input_knobs.dart';

part 'chat_message_input.stories.g.dart';
part 'chat_message_input.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumChatMessageInput(
  thread: 'Support team',
  onSend: (text) {},
  onAttachFilePressed: () {},
  onTakePhotoPressed: () {},
  onAddMediaPressed: () {},
  onAddEmojiPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=56068-102635',
  ),
  usage: _$usage,
  dos: [
    'Pass the name of the thread, so the field reads "Message" and that '
        'name.',
    'Pass uploads with uploading true while a file is on its way: send stays '
        'off until every upload ends.',
    'Pass a callback for each tool the thread supports: a tool shows only '
        'with its callback set.',
    'Put a reply bar in the above slot and call onCancelled on Esc.',
  ],
  donts: [
    'Use it for a thread that is read-only; leave it out or pass disabled.',
    'Send on a touch keyboard Enter: it adds a line, and the send button '
        'sends.',
    'Show the error by color alone: pass errorText, which shows under the '
        'field.',
  ],
  accessibility: [
    'The field reads as a multiline text field named "Message" and the '
        'thread.',
    'Tab moves from the field to the tools, then to the attachment chips; '
        'Enter sends on a hardware keyboard and Shift with Enter adds a '
        'line.',
    'Focus stays in the field after a send.',
    'Each chip reads its file name, with Loading after it while it uploads, '
        'and its remove button reads Remove and the name.',
    'The error text is announced when it appears, with a glyph beside it.',
    'The field grows to five lines, then scrolls, and grows at once while '
        'the app reduces motion.',
  ],
);

const meta = Meta(
  StratumChatMessageInput.new,
  argsType: ChatMessageInputKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Chat message input',
  path: CatalogSection.control.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A composer with the text, uploads, and state a variant or a scene needs,
/// its controller kept in its state and its callbacks doing nothing.
class _ComposerDemo extends StatefulWidget {
  const _ComposerDemo({
    this.text = '',
    this.uploads = const [],
    this.failed = false,
    this.streaming = false,
    this.disabled = false,
    this.above,
  });

  final String text;
  final List<StratumChatUpload> uploads;
  final bool failed;
  final bool streaming;
  final bool disabled;
  final Widget? above;

  @override
  State<_ComposerDemo> createState() => _ComposerDemoState();
}

class _ComposerDemoState extends State<_ComposerDemo> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void didUpdateWidget(_ComposerDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumChatMessageInput(
    controller: _controller,
    thread: chatMessageInputThread(context),
    uploads: widget.uploads,
    above: widget.above,
    errorText: widget.failed ? chatMessageInputErrorText(context) : null,
    streaming: widget.streaming,
    disabled: widget.disabled,
    onSend: (text) {},
    onStopPressed: () {},
    onCancelled: () {},
    onUploadRemoved: (upload) {},
    onAttachFilePressed: () {},
    onTakePhotoPressed: () {},
    onAddMediaPressed: () {},
    onAddEmojiPressed: () {},
  );
}

/// A fresh set of knobs: one per constructor param but the controller, the
/// focus node, and the callbacks.
ChatMessageInputKnobsArgs _knobs() => ChatMessageInputKnobsArgs(
  thread: requiredPresetKnob('thread', chatMessageInputThreadPresets),
  uploads: presetKnob('uploads', chatMessageInputUploadPresets),
  errorText: presetKnob('errorText', chatMessageInputErrorPresets),
  removeUploadLabel: presetKnob(
    'removeUploadLabel',
    chatMessageInputRemoveLabelPresets,
  ),
  uploadingLabel: presetKnob(
    'uploadingLabel',
    chatMessageInputUploadingLabelPresets,
  ),
  customStyle: presetKnob('customStyle', chatMessageInputCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChatMessageInputKnobsArgs _fixedKnobs() => ChatMessageInputKnobsArgs.fixed(
  thread: chatMessageInputThreadPresets.first,
  uploads: chatMessageInputUploadPresets.first,
  errorText: chatMessageInputErrorPresets.first,
  removeUploadLabel: chatMessageInputRemoveLabelPresets.first,
  uploadingLabel: chatMessageInputUploadingLabelPresets.first,
  customStyle: chatMessageInputCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChatMessageInput _frameChild(
  BuildContext context,
  ChatMessageInputKnobsArgs args,
) => const StratumChatMessageInput(thread: '');

/// An empty composer, the Accessibility scenarios' component.
Widget _accessible(BuildContext context) => _ComposerDemo(
  uploads: [sampleFinishedUpload(context), sampleFileUpload(context)],
);

const _typed = SampleText(
  th: 'ขอเปลี่ยนสินค้าชิ้นนี้ได้ไหมคะ',
  en: 'Can I swap this item for another size?',
);
const _longTyped = SampleText(
  th:
      'บรรทัดที่ 1\nบรรทัดที่ 2\nบรรทัดที่ 3\nบรรทัดที่ 4\nบรรทัดที่ 5\n'
      'บรรทัดที่ 6',
  en: 'Line 1\nLine 2\nLine 3\nLine 4\nLine 5\nLine 6',
);

/// A user types lines until the field grows.
final _grow = MotionTrigger(
  label: const SampleText(th: 'พิมพ์หลายบรรทัด', en: 'Type several lines'),
  build: (context, triggered) =>
      _ComposerDemo(text: triggered ? _longTyped.of(context) : ''),
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อความผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความข้อผิดพลาดใต้ช่อง',
      en: 'The ⚠ glyph and the error text under the field',
    ),
    build: (context) => _ComposerDemo(text: _typed.of(context), failed: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังอัปโหลด', en: 'Uploading'),
    cue: const SampleText(
      th: 'ตัวหมุนบนภาพและชื่อไฟล์ตามด้วยกำลังโหลด',
      en: 'A spinner on the chip and the file name read with Loading',
    ),
    build: (context) =>
        _ComposerDemo(uploads: [sampleUploadingUpload(context)]),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ปุ่มและช่องอ่านว่าปิดใช้งาน และชื่อยังอ่านได้',
      en: 'The controls and field read as disabled, and their names stay readable',
    ),
    build: (context) => _ComposerDemo(text: _typed.of(context), disabled: true),
  ),
];

/// The states of the field, then the attachment chips.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'state',
      cells: [
        const VariantCell(caption: 'empty', child: _ComposerDemo()),
        VariantCell(
          caption: 'typed text',
          child: _ComposerDemo(text: _typed.of(context)),
        ),
        VariantCell(
          caption: 'grows to five lines, then scrolls',
          child: _ComposerDemo(text: _longTyped.of(context)),
        ),
        VariantCell(
          caption: 'error',
          child: _ComposerDemo(text: _typed.of(context), failed: true),
        ),
        VariantCell(
          caption: 'streaming',
          child: _ComposerDemo(text: _typed.of(context), streaming: true),
        ),
        VariantCell(
          caption: 'disabled',
          child: _ComposerDemo(text: _typed.of(context), disabled: true),
        ),
      ],
    ),
    VariantSection(
      title: 'attachments',
      cells: [
        VariantCell(
          caption: 'finished',
          child: _ComposerDemo(uploads: [sampleFinishedUpload(context)]),
        ),
        VariantCell(
          caption: 'one still uploading, send off',
          child: _ComposerDemo(
            text: _typed.of(context),
            uploads: [
              sampleFinishedUpload(context),
              sampleUploadingUpload(context),
            ],
          ),
        ),
        VariantCell(
          caption: 'file with no picture',
          child: _ComposerDemo(uploads: [sampleFileUpload(context)]),
        ),
      ],
    ),
    VariantSection(
      title: 'above slot',
      cells: [
        VariantCell(
          caption: 'reply bar',
          child: _ComposerDemo(above: StratumSlot(name: 'reply bar')),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChatMessageInput(
    thread: args.thread.valueOf(context),
    uploads: args.uploads.build(context) ?? const [],
    above: slotFor(context, args.above, name: 'above'),
    placeholder: args.placeholder,
    fieldLabel: args.fieldLabel,
    errorText: args.errorText.build(context),
    attachFileLabel: args.attachFileLabel,
    takePhotoLabel: args.takePhotoLabel,
    addMediaLabel: args.addMediaLabel,
    addEmojiLabel: args.addEmojiLabel,
    sendLabel: args.sendLabel,
    stopLabel: args.stopLabel,
    removeUploadLabel: args.removeUploadLabel.build(context),
    uploadingLabel: args.uploadingLabel.build(context),
    streaming: args.streaming,
    disabled: args.disabled,
    customStyle: args.customStyle.build(context),
    onSend: reportValue(context, 'onSend'),
    onStopPressed: reportCallback(context, 'onStopPressed'),
    onCancelled: reportCallback(context, 'onCancelled'),
    onUploadRemoved: args.removable
        ? reportValue(context, 'onUploadRemoved')
        : null,
    onAttachFilePressed: reportCallback(context, 'onAttachFilePressed'),
    onTakePhotoPressed: reportCallback(context, 'onTakePhotoPressed'),
    onAddMediaPressed: reportCallback(context, 'onAddMediaPressed'),
    onAddEmojiPressed: reportCallback(context, 'onAddEmojiPressed'),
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
    motionTrigger: _grow,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _supportScenario = 'Support - a customer writes to a team';
const _marketScenario = 'Marketplace - a photo is still uploading';
const _assistantScenario = 'Assistant - a response streams';

const _supportHistory = SampleText(
  th: 'สวัสดีค่ะ มีอะไรให้ช่วยไหมคะ',
  en: 'Hi, how can we help?',
);
const _marketHistory = SampleText(
  th: 'ส่งรูปสินค้ามาให้ดูหน่อยได้ไหมครับ',
  en: 'Could you send a photo of the item?',
);
const _assistantHistory = SampleText(
  th: 'ช่วยสรุปรายงานนี้ให้หน่อย',
  en: 'Summarize this report for me.',
);

Widget _scene(BuildContext context, SampleText history, Widget composer) =>
    ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: context.theme.space.xs,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        StratumSlot(name: history.of(context)),
        composer,
      ],
    );

Widget _supportScene(BuildContext context) =>
    _scene(context, _supportHistory, const _ComposerDemo());

Widget _marketScene(BuildContext context) => _scene(
  context,
  _marketHistory,
  _ComposerDemo(
    text: _typed.of(context),
    uploads: [sampleFinishedUpload(context), sampleUploadingUpload(context)],
  ),
);

Widget _assistantScene(BuildContext context) =>
    _scene(context, _assistantHistory, const _ComposerDemo(streaming: true));

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _supportScenario, scene: _supportScene),
    ExampleScenario(name: _marketScenario, scene: _marketScene),
    ExampleScenario(name: _assistantScenario, scene: _assistantScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
