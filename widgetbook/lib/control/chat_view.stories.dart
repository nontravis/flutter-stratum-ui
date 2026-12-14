import 'dart:async' show Timer;

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_view/stratum_chat_view_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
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
import 'chat_message_input_knobs.dart';
import 'chat_view_knobs.dart';

part 'chat_view.stories.g.dart';
part 'chat_view.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => StratumChatView(
  messages: const [],
  currentUser: const StratumChatUser(id: 'me', name: 'Me'),
  thread: 'Support team',
  onSend: (text) {},
);

final _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Pass messages oldest first, each with its own unique id, and pass a '
        'new list on each change: the view compares by id.',
    'Answer onLoadOlder by passing a longer list, or set hasOlder false when '
        'no older message is left: the spinner row shows until then.',
    'Put the message the reader sends in the list yourself with the status '
        'sending, then sent, read, or failed.',
    'Report the first load with firstLoad, and pass onLoadRetryPressed so a '
        'failed one can recover.',
    'Pass a callback for each tool the thread supports: a tool shows only '
        'with its callback set.',
  ],
  donts: [
    'Fetch, store, or send inside the view; the app owns the data and the '
        'view only asks.',
    'Reuse a message id for another message, or change the id of one.',
    'Use it for one message or for replies under a post; use the chat '
        'message or the comments block.',
  ],
  accessibility: [
    'Each message reads as one node, with its pictures, files, time, and '
        'status after it.',
    'The unread pill reads "3 new messages" as text, and a tap on it jumps to '
        'the first unread message; the jump button names itself "Jump to '
        'latest".',
    'Tab reaches the messages and their controls, the jump button, then the '
        'composer.',
    'The loading skeleton reads as one busy node, and the failed first load '
        'announces its error text.',
    'The list scrolls and the buttons pop in at once while the app reduces '
        'motion.',
  ],
);

const meta = Meta(StratumChatView.new, argsType: ChatViewKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chat view',
  path: CatalogFolder.chat,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The height a view takes where its stage gives none.
const double _stageHeight = 520;

/// A view with the sample thread and callbacks that do nothing.
Widget _view(
  BuildContext context, {
  List<StratumChatMessageData>? messages,
  StratumChatFirstLoad firstLoad = StratumChatFirstLoad.done,
  List<StratumChatUpload> uploads = const [],
  String? errorText,
}) => SizedBox(
  height: _stageHeight,
  child: StratumChatView(
    messages: messages ?? sampleChatThread(context, 40),
    currentUser: sampleChatMe(context),
    thread: chatMessageInputThread(context),
    uploads: uploads,
    firstLoad: firstLoad,
    now: sampleChatNow,
    errorText: errorText,
    onSend: (text) {},
    onLoadRetryPressed: () {},
    onRetryPressed: (message) {},
    onDiscardPressed: (message) {},
    onMediaPressed: (media) {},
    onFilePressed: (file) {},
    onUploadRemoved: (upload) {},
    onAttachFilePressed: () {},
    onTakePhotoPressed: () {},
    onAddMediaPressed: () {},
    onAddEmojiPressed: () {},
  ),
);

/// A view that answers the reader as an app does: a sent message goes from
/// sending to sent, older messages arrive after a load, and a failed first
/// load or message recovers on Retry.
class _LiveChat extends StatefulWidget {
  const _LiveChat({
    required this.initial,
    this.hasOlder = false,
    this.firstLoad = StratumChatFirstLoad.done,
  });

  final List<StratumChatMessageData> Function(BuildContext context) initial;
  final bool hasOlder;
  final StratumChatFirstLoad firstLoad;

  @override
  State<_LiveChat> createState() => _LiveChatState();
}

class _LiveChatState extends State<_LiveChat> {
  static const _delay = Duration(milliseconds: 800);
  static const _batch = 10;
  static const _batches = 3;

  late List<StratumChatMessageData> _messages = widget.initial(context);
  late bool _hasOlder = widget.hasOlder;
  late StratumChatFirstLoad _firstLoad = widget.firstLoad;
  final List<Timer> _timers = [];
  int _loads = 0;
  int _sent = 0;

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  void _later(VoidCallback action) => _timers.add(
    Timer(_delay, () {
      if (mounted) setState(action);
    }),
  );

  void _send(String text) {
    final id = 'sent${_sent++}';
    final message = StratumChatMessageData(
      id: id,
      author: sampleChatMe(context),
      time: DateTime.now(),
      text: text,
      status: StratumChatSendStatus.sending,
    );
    setState(() => _messages = [..._messages, message]);
    _later(() => _setStatus(id, StratumChatSendStatus.sent));
  }

  void _setStatus(String id, StratumChatSendStatus status) {
    _messages = [
      for (final message in _messages)
        if (message.id == id) message.copyWith(status: status) else message,
    ];
  }

  void _retry(StratumChatMessageData message) {
    setState(() => _setStatus(message.id, StratumChatSendStatus.sending));
    _later(() => _setStatus(message.id, StratumChatSendStatus.sent));
  }

  void _discard(StratumChatMessageData message) => setState(
    () => _messages = [
      for (final other in _messages)
        if (other.id != message.id) other,
    ],
  );

  void _loadOlder() => _later(() {
    final first = sampleChatFirstNumber - _batch * (_loads + 1);
    _loads++;
    _messages = [
      ...sampleChatThread(context, _batch, first: first),
      ..._messages,
    ];
    _hasOlder = _loads < _batches;
  });

  void _retryFirstLoad() {
    setState(() => _firstLoad = StratumChatFirstLoad.loading);
    _later(() {
      _messages = widget.initial(context);
      _firstLoad = StratumChatFirstLoad.done;
    });
  }

  @override
  Widget build(BuildContext context) => StratumChatView(
    messages: _messages,
    currentUser: sampleChatMe(context),
    thread: chatMessageInputThread(context),
    firstLoad: _firstLoad,
    hasOlder: _hasOlder,
    onSend: _send,
    onLoadOlder: _loadOlder,
    onLoadRetryPressed: _retryFirstLoad,
    onRetryPressed: _retry,
    onDiscardPressed: _discard,
  );
}

/// A fresh set of knobs: one per constructor param but the callbacks.
ChatViewKnobsArgs _knobs() => ChatViewKnobsArgs(
  messages: requiredPresetKnob('messages', chatViewMessagePresets),
  currentUser: requiredPresetKnob('currentUser', chatViewUserPresets),
  thread: requiredPresetKnob('thread', chatMessageInputThreadPresets),
  uploads: presetKnob('uploads', chatMessageInputUploadPresets),
  typingUsers: presetKnob('typingUsers', chatViewTypingUsersPresets),
  editing: presetKnob('editing', chatViewEditingPresets),
  now: presetKnob('now', chatViewNowPresets),
  errorText: presetKnob('errorText', chatMessageInputErrorPresets),
  newMessagesLabel: presetKnob(
    'newMessagesLabel',
    chatViewNewMessagesLabelPresets,
  ),
  typingLabel: presetKnob('typingLabel', chatViewTypingLabelPresets),
  replyToLabel: presetKnob('replyToLabel', chatViewReplyToLabelPresets),
  customStyle: presetKnob('customStyle', chatViewCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChatViewKnobsArgs _fixedKnobs() => ChatViewKnobsArgs.fixed(
  messages: chatViewMessagePresets.first,
  currentUser: chatViewUserPresets.first,
  thread: chatMessageInputThreadPresets.first,
  uploads: chatMessageInputUploadPresets.first,
  typingUsers: chatViewTypingUsersPresets.first,
  editing: chatViewEditingPresets.first,
  now: chatViewNowPresets.first,
  errorText: chatMessageInputErrorPresets.first,
  newMessagesLabel: chatViewNewMessagesLabelPresets.first,
  typingLabel: chatViewTypingLabelPresets.first,
  replyToLabel: chatViewReplyToLabelPresets.first,
  customStyle: chatViewCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChatView _frameChild(BuildContext context, ChatViewKnobsArgs args) =>
    const StratumChatView(
      messages: [],
      currentUser: StratumChatUser(id: 'me', name: 'Me'),
      thread: '',
    );

/// A thread, the Accessibility scenarios' component.
Widget _accessible(BuildContext context) => _view(context);

/// A message arrives while the list sits at the bottom.
final _arrive = MotionTrigger(
  label: const SampleText(th: 'ข้อความใหม่เข้ามา', en: 'A message arrives'),
  build: (context, triggered) => _view(
    context,
    messages: [
      ...sampleChatThread(context, 40),
      if (triggered) sampleChatMessage(context, sampleChatFirstNumber + 41),
    ],
  ),
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(
      th: 'โหลดครั้งแรกไม่สำเร็จ',
      en: 'Failed first load',
    ),
    cue: const SampleText(
      th: 'ข้อความข้อผิดพลาดและปุ่มลองอีกครั้ง',
      en: 'The error text and a Retry button',
    ),
    build: (context) => _view(
      context,
      messages: const [],
      firstLoad: StratumChatFirstLoad.failed,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลดครั้งแรก', en: 'First load'),
    cue: const SampleText(
      th: 'โครงข้อความและป้ายกำลังโหลดสำหรับโปรแกรมอ่านหน้าจอ',
      en: 'A skeleton of messages that reads as Loading',
    ),
    build: (context) => _view(
      context,
      messages: const [],
      firstLoad: StratumChatFirstLoad.loading,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ส่งข้อความไม่สำเร็จ', en: 'Failed send'),
    cue: const SampleText(
      th: 'ข้อความ ลองอีกครั้ง และไอคอน ไม่ใช่สีอย่างเดียว',
      en: 'The Retry text and an icon, never color alone',
    ),
    build: (context) => _view(
      context,
      messages: [
        ...sampleChatThread(context, 5),
        sampleChatMessage(
          context,
          sampleChatFirstNumber + 5,
          status: StratumChatSendStatus.failed,
        ),
      ],
    ),
  ),
];

/// The first-load states, then the thread and its composer.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'first load',
      cells: [
        VariantCell(
          caption: 'loading',
          child: _cell(
            _view(
              context,
              messages: const [],
              firstLoad: StratumChatFirstLoad.loading,
            ),
          ),
        ),
        VariantCell(
          caption: 'failed',
          child: _cell(
            _view(
              context,
              messages: const [],
              firstLoad: StratumChatFirstLoad.failed,
            ),
          ),
        ),
        VariantCell(
          caption: 'empty',
          child: _cell(_view(context, messages: const [])),
        ),
      ],
    ),
    VariantSection(
      title: 'thread',
      cells: [
        VariantCell(
          caption: 'messages, opened at the newest',
          child: _cell(_view(context)),
        ),
        VariantCell(
          caption: 'a failed send offers Retry',
          child: _cell(
            _view(
              context,
              messages: [
                ...sampleChatThread(context, 5),
                sampleChatMessage(
                  context,
                  sampleChatFirstNumber + 5,
                  status: StratumChatSendStatus.failed,
                ),
              ],
            ),
          ),
        ),
        VariantCell(
          caption: 'a composer with an error',
          child: _cell(
            _view(
              context,
              messages: sampleChatThread(context, 5),
              errorText: chatMessageInputErrorText(context),
            ),
          ),
        ),
      ],
    ),
  ],
);

Widget _cell(Widget child) => SizedBox(width: 360, child: child);

/// What the Playground's assistant answers with, in turn: plain words, then
/// a markdown answer, then two more plain ones.
const _replies = [
  SampleText(
    th: 'ได้เลยค่ะ ขอตรวจสอบสักครู่นะคะ แล้วจะแจ้งผลให้ทราบ',
    en: 'Sure. Give me a moment to check, and I will tell you what I find.',
  ),
  SampleText(
    th:
        'นี่คือขั้นตอนที่แนะนำ:\n\n- อ่าน**เลขที่คำสั่งซื้อ**\n- ตรวจสอบสต็อก\n'
        '- ยืนยันกับลูกค้า\n\n```dart\nprint(order);\n```',
    en:
        'Here is the plan I suggest:\n\n- Read the **order number**\n'
        '- Check the stock\n- Confirm with the customer\n\n'
        '```dart\nprint(order);\n```',
  ),
  SampleText(
    th: 'เข้าใจแล้วค่ะ ต้องการให้ช่วยอะไรเพิ่มเติมไหมคะ',
    en: 'Got it. Is there anything else I can help with?',
  ),
  SampleText(
    th: 'ขอบคุณที่แจ้งนะคะ เรื่องนี้ **จัดการเรียบร้อย** แล้วค่ะ',
    en: 'Thanks for telling me. That one is **all taken care of** now.',
  ),
];

/// A view the reader can type into: a sent message goes from sending to sent
/// to read, then an assistant shows typing and streams one of [_replies].
class _PlaygroundChat extends StatefulWidget {
  const _PlaygroundChat({super.key, required this.args});

  final ChatViewKnobsArgs args;

  @override
  State<_PlaygroundChat> createState() => _PlaygroundChatState();
}

class _PlaygroundChatState extends State<_PlaygroundChat> {
  static const _sentAfter = Duration(milliseconds: 400);
  static const _readAfter = Duration(seconds: 1);
  static const _typingAfter = Duration(seconds: 1);
  static const _streamAfter = Duration(seconds: 2);
  static const _streamTick = Duration(milliseconds: 100);
  static const _streamTicks = 20;
  static const _assistant = StratumChatUser(id: 'assistant', name: 'Assistant');
  static const _resetLabel = SampleText(
    th: 'เริ่มบทสนทนาใหม่',
    en: 'Reset conversation',
  );

  late List<StratumChatMessageData> _messages = widget.args.messages.valueOf(
    context,
  );
  final List<Timer> _timers = [];
  final List<Timer> _streams = [];
  int _typing = 0;
  int _sent = 0;

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _cancelStreams();
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  void _cancelStreams() {
    for (final timer in _streams) {
      timer.cancel();
    }
    _streams.clear();
  }

  void _later(Duration delay, VoidCallback action) => _timers.add(
    Timer(delay, () {
      if (mounted) setState(action);
    }),
  );

  void _send(String text) {
    reportValue<String>(context, 'onSend')(text);
    final id = 'sent$_sent';
    final reply = _replies[_sent % _replies.length].of(context);
    _sent++;
    final message = StratumChatMessageData(
      id: id,
      author: sampleChatMe(context),
      time: DateTime.now(),
      text: text,
      status: StratumChatSendStatus.sending,
    );
    setState(() => _messages = [..._messages, message]);
    _later(_sentAfter, () => _setStatus(id, StratumChatSendStatus.sent));
    _later(_readAfter, () => _setStatus(id, StratumChatSendStatus.read));
    _later(_typingAfter, () => _typing++);
    _later(_streamAfter, () => _startReply('reply$id', reply));
  }

  void _setStatus(String id, StratumChatSendStatus status) {
    _messages = [
      for (final message in _messages)
        if (message.id == id) message.copyWith(status: status) else message,
    ];
  }

  void _startReply(String id, String reply) {
    _typing--;
    final step = (reply.length / _streamTicks).ceil();
    _messages = [..._messages, _replyMessage(id, reply.substring(0, step))];
    var shown = step;
    _streams.add(
      Timer.periodic(_streamTick, (timer) {
        shown += step;
        final done = shown >= reply.length;
        if (done) timer.cancel();
        if (!mounted) return;
        setState(
          () => _messages = [
            for (final message in _messages)
              if (message.id == id)
                _replyMessage(
                  id,
                  reply.substring(0, done ? reply.length : shown),
                  streaming: !done,
                )
              else
                message,
          ],
        );
      }),
    );
  }

  StratumChatMessageData _replyMessage(
    String id,
    String text, {
    bool streaming = true,
  }) => StratumChatMessageData(
    id: id,
    author: _assistant,
    time: DateTime.now(),
    text: text,
    streaming: streaming,
    isAssistant: true,
  );

  void _stop() => setState(() {
    _cancelStreams();
    _messages = [
      for (final message in _messages)
        if (message.streaming) message.copyWith(streaming: false) else message,
    ];
  });

  void _reset() => setState(() {
    _cancelTimers();
    _typing = 0;
    _sent = 0;
    _messages = widget.args.messages.valueOf(context);
  });

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: StratumButton(
              label: _resetLabel.of(context),
              style: StratumButtonStyle.outline,
              onPressed: _reset,
            ),
          ),
        ),
        Expanded(
          child: StratumChatView(
            messages: _messages,
            currentUser: args.currentUser.valueOf(context),
            thread: args.thread.valueOf(context),
            uploads: args.uploads.build(context) ?? const [],
            typingUsers: _typing > 0
                ? const [_assistant]
                : args.typingUsers.build(context) ?? const [],
            editing: args.editing.build(context),
            firstLoad: args.firstLoad,
            hasOlder: args.hasOlder,
            now: args.now.build(context),
            errorText: args.errorText.build(context),
            placeholder: args.placeholder,
            fieldLabel: args.fieldLabel,
            emptyLabel: args.emptyLabel,
            loadErrorText: args.loadErrorText,
            retryLabel: args.retryLabel,
            jumpToLatestLabel: args.jumpToLatestLabel,
            newMessagesLabel: args.newMessagesLabel.build(context),
            typingLabel: args.typingLabel.build(context),
            replyLabel: args.replyLabel,
            editedLabel: args.editedLabel,
            deletedLabel: args.deletedLabel,
            replyToLabel: args.replyToLabel.build(context),
            closeLabel: args.closeLabel,
            originalMessageLabel: args.originalMessageLabel,
            messageOptionsLabel: args.messageOptionsLabel,
            stopLabel: args.stopLabel,
            copyLabel: args.copyLabel,
            regenerateLabel: args.regenerateLabel,
            alertNoteLabel: args.alertNoteLabel,
            alertTipLabel: args.alertTipLabel,
            alertImportantLabel: args.alertImportantLabel,
            alertWarningLabel: args.alertWarningLabel,
            alertCautionLabel: args.alertCautionLabel,
            onSend: _send,
            onLoadOlder: reportCallback(context, 'onLoadOlder'),
            onLoadRetryPressed: reportCallback(context, 'onLoadRetryPressed'),
            onJumpToUnreadPressed: reportCallback(
              context,
              'onJumpToUnreadPressed',
            ),
            onRetryPressed: args.pressable
                ? reportValue(context, 'onRetryPressed')
                : null,
            onDiscardPressed: args.pressable
                ? reportValue(context, 'onDiscardPressed')
                : null,
            onReply: args.pressable ? reportValue(context, 'onReply') : null,
            onReactionPressed: args.pressable
                ? (message, _) => reportCallback(context, 'onReactionPressed')()
                : null,
            onEditSubmitted: reportValue(context, 'onEditSubmitted'),
            onEditCancelled: reportCallback(context, 'onEditCancelled'),
            onQuotedMessageRequested: reportValue(
              context,
              'onQuotedMessageRequested',
            ),
            onStopPressed: _stop,
            onCopyPressed: args.pressable
                ? reportValue(context, 'onCopyPressed')
                : null,
            onRegeneratePressed: args.pressable
                ? reportValue(context, 'onRegeneratePressed')
                : null,
            onCodeCopyPressed: reportValue(context, 'onCodeCopyPressed'),
            onLinkOpened: reportValue(context, 'onLinkOpened'),
            onLongPress: args.pressable
                ? (message, _) => reportCallback(context, 'onLongPress')()
                : null,
            onSecondaryTap: args.pressable
                ? (message, _) => reportCallback(context, 'onSecondaryTap')()
                : null,
            onMediaPressed: args.pressable
                ? reportValue(context, 'onMediaPressed')
                : null,
            onFilePressed: args.pressable
                ? reportValue(context, 'onFilePressed')
                : null,
            onUploadRemoved: reportValue(context, 'onUploadRemoved'),
            onAttachFilePressed: reportCallback(context, 'onAttachFilePressed'),
            onTakePhotoPressed: reportCallback(context, 'onTakePhotoPressed'),
            onAddMediaPressed: reportCallback(context, 'onAddMediaPressed'),
            onAddEmojiPressed: reportCallback(context, 'onAddEmojiPressed'),
            customStyle: args.customStyle.build(context),
          ),
        ),
      ],
    );
  }
}

final $Playground = _Story(
  args: _knobs(),
  setup: (context, _, args) => CallbackReport(
    pinned: true,
    child: PlaygroundFrame(
      fill: true,
      child: _PlaygroundChat(key: ValueKey(args.messages.name), args: args),
    ),
  ),
  builder: _frameChild,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _accessible,
    motionTrigger: _arrive,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _supportScenario = 'Support - a customer writes and loads older messages';
const _marketScenario = 'Marketplace - the first load fails and recovers';
const _orderScenario = 'Orders - a message fails to send';

Widget _supportScene(BuildContext context) => _LiveChat(
  initial: (context) => sampleChatThread(context, 12),
  hasOlder: true,
);

Widget _marketScene(BuildContext context) => _LiveChat(
  initial: (context) => sampleChatThread(context, 12),
  firstLoad: StratumChatFirstLoad.failed,
);

Widget _orderScene(BuildContext context) => _LiveChat(
  initial: (context) => [
    ...sampleChatThread(context, 5),
    sampleChatMessage(
      context,
      sampleChatFirstNumber + 5,
      status: StratumChatSendStatus.failed,
    ),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _supportScenario, scene: _supportScene),
    ExampleScenario(name: _marketScenario, scene: _marketScene),
    ExampleScenario(name: _orderScenario, scene: _orderScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
