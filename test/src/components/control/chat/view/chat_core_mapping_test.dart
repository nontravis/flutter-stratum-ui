import 'package:flutter/widgets.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' as core;
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_core_mapping.dart';
import 'package:flutter_test/flutter_test.dart';

const _anna = StratumChatUser(id: 'anna', name: 'Anna');
final _time = DateTime.utc(2026, 12, 12, 9);

StratumChatMessageData _message(
  String id, {
  String? text,
  List<StratumChatAttachment> attachments = const [],
  bool deleted = false,
  bool streaming = false,
  bool isAssistant = false,
  StratumChatSendStatus? status,
  String? replyTo,
  DateTime? editedAt,
  List<StratumChatReaction> reactions = const [],
}) => StratumChatMessageData(
  id: id,
  author: _anna,
  time: _time,
  text: text,
  attachments: attachments,
  deleted: deleted,
  streaming: streaming,
  isAssistant: isAssistant,
  status: status,
  replyTo: replyTo,
  editedAt: editedAt,
  reactions: reactions,
);

const _media = StratumChatAttachment.media(
  id: 'm1',
  image: _NoImage(),
  aspectRatio: 1.5,
);
const _file = StratumChatAttachment.file(id: 'f1', name: 'Report.pdf');
const _reaction = StratumChatReaction(emoji: 'x', count: 2, mine: true);
final _edited = DateTime.utc(2026, 12, 12, 10);

void main() {
  final kinds = <String, StratumChatMessageData>{
    'text': _message('text', text: 'Hello'),
    'media': _message('media', text: 'Look', attachments: const [_media]),
    'file': _message('file', attachments: const [_file]),
    'deleted': _message('deleted', text: 'gone', deleted: true),
    'streaming': _message('streaming', text: 'Typing', streaming: true),
    'assistant': _message('assistant', text: 'Sure', isAssistant: true),
  };

  group(
    'each Stratum chat message maps to a chat core message and back by id',
    () {
      for (final entry in kinds.entries) {
        test(entry.key, () {
          final base = entry.value;
          final data = base.copyWith(
            replyTo: 'parent',
            status: StratumChatSendStatus.read,
            reactions: const [_reaction],
            editedAt: _edited,
          );
          final mapped = toChatCoreMessage(data);

          expect(mapped.id, data.id);
          expect(mapped.authorId, 'anna');
          expect(mapped.createdAt, _time);
          expect(mapped.replyToMessageId, 'parent');
          expect(mapped.status, core.MessageStatus.seen);
          expect(mapped.deletedAt, data.deleted ? _time : isNull);
          expect(mapped.metadata?['revision'], data.hashCode);
          expect(findChatMessage(indexChatMessages([data]), mapped.id), data);

          switch (mapped) {
            case core.ImageMessage():
              expect(entry.key, 'media');
              expect(mapped.source, 'm1');
              expect(mapped.text, 'Look');
              expect(mapped.width, 1.5);
              expect(mapped.height, 1);
              expect(mapped.updatedAt, _edited);
            case core.FileMessage():
              expect(entry.key, 'file');
              expect(mapped.source, 'f1');
              expect(mapped.name, 'Report.pdf');
              expect(mapped.updatedAt, _edited);
            case core.TextStreamMessage():
              expect(entry.key, 'streaming');
              expect(mapped.streamId, data.id);
              expect(mapped.updatedAt, _edited);
            case core.TextMessage():
              expect(mapped.text, data.text);
              expect(mapped.editedAt, _edited);
            default:
              fail('unexpected ${mapped.runtimeType}');
          }
        });
      }
    },
  );

  test('a deleted message of every kind carries the time it was deleted', () {
    for (final data in [
      _message('m', attachments: const [_media], deleted: true),
      _message('f', attachments: const [_file], deleted: true),
      _message('s', text: 'a', streaming: true, deleted: true),
    ]) {
      expect(toChatCoreMessage(data).deletedAt, _time, reason: data.id);
    }
  });

  test('two equal messages built apart map to equal chat core messages', () {
    StratumChatMessageData build() => _message(
      'a',
      text: 'Hi',
      attachments: const [
        StratumChatAttachment.media(
          id: 'm1',
          image: AssetImage('a.png'),
          aspectRatio: 1.5,
        ),
      ],
      reactions: const [_reaction],
    );
    expect(toChatCoreMessage(build()), toChatCoreMessage(build()));
  });

  test('each send status maps to a chat core status', () {
    core.MessageStatus? of(StratumChatSendStatus s) =>
        toChatCoreMessage(_message('s', text: 'a', status: s)).status;
    expect(of(StratumChatSendStatus.sending), core.MessageStatus.sending);
    expect(of(StratumChatSendStatus.sent), core.MessageStatus.sent);
    expect(of(StratumChatSendStatus.read), core.MessageStatus.seen);
    expect(of(StratumChatSendStatus.failed), core.MessageStatus.error);
    expect(toChatCoreMessage(_message('s', text: 'a')).status, isNull);
  });

  test('a change the core fields drop still makes an unequal core message', () {
    final base = _message('a', text: 'Hi', attachments: const [_media]);
    final changes = <StratumChatMessageData>[
      base.copyWith(
        attachments: const [
          _media,
          StratumChatAttachment.file(id: 'f2', name: 'b.pdf'),
        ],
      ),
      base.copyWith(
        author: const StratumChatUser(id: 'anna', name: 'Ann'),
      ),
      base.copyWith(
        attachments: const [
          StratumChatAttachment.media(
            id: 'm1',
            image: _NoImage(),
            aspectRatio: 1.5,
            caption: 'new',
          ),
        ],
      ),
      _message('s', text: 'a', streaming: true).copyWith(text: 'ab'),
    ];
    expect(toChatCoreMessage(changes[0]), isNot(toChatCoreMessage(base)));
    expect(toChatCoreMessage(changes[1]), isNot(toChatCoreMessage(base)));
    expect(toChatCoreMessage(changes[2]), isNot(toChatCoreMessage(base)));
    expect(
      toChatCoreMessage(changes[3]),
      isNot(toChatCoreMessage(_message('s', text: 'a', streaming: true))),
    );
  });
}

class _NoImage extends ImageProvider<_NoImage> {
  const new();

  @override
  Future<_NoImage> obtainKey(ImageConfiguration configuration) =>
      Future.syncValue(this);
}
