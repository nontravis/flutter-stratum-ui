import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const double _hostWidth = 400;
const double _hostHeight = 700;

final DateTime _now = DateTime(2026, 12, 12, 10);

const StratumChatUser _me = StratumChatUser(id: 'me', name: 'Me');
const StratumChatUser _anna = StratumChatUser(id: 'anna', name: 'Anna');

StratumChatMessageData _message(
  int number, {
  StratumChatUser author = _anna,
  StratumChatSendStatus? status,
  List<StratumChatAttachment> attachments = const [],
  String? text,
}) => StratumChatMessageData(
  id: 'm$number',
  author: author,
  time: _now.subtract(Duration(minutes: 600 - number)),
  text: text ?? 'Message $number',
  status: status,
  attachments: attachments,
);

StratumChatView _view(
  List<StratumChatMessageData> messages, {
  List<StratumChatUpload> uploads = const [],
  String? errorText,
  String? placeholder,
  String? fieldLabel,
  ValueChanged<String>? onSend,
  ValueChanged<StratumChatMessageData>? onRetryPressed,
  ValueChanged<StratumChatMessageData>? onDiscardPressed,
  ValueChanged<StratumChatAttachmentMedia>? onMediaPressed,
  ValueChanged<StratumChatAttachmentFile>? onFilePressed,
  ValueChanged<StratumChatUpload>? onUploadRemoved,
  VoidCallback? onAttachFilePressed,
  VoidCallback? onTakePhotoPressed,
  VoidCallback? onAddMediaPressed,
  VoidCallback? onAddEmojiPressed,
}) => StratumChatView(
  messages: messages,
  currentUser: _me,
  thread: 'Support',
  now: _now,
  uploads: uploads,
  errorText: errorText,
  placeholder: placeholder,
  fieldLabel: fieldLabel,
  onSend: onSend,
  onRetryPressed: onRetryPressed,
  onDiscardPressed: onDiscardPressed,
  onMediaPressed: onMediaPressed,
  onFilePressed: onFilePressed,
  onUploadRemoved: onUploadRemoved,
  onAttachFilePressed: onAttachFilePressed,
  onTakePhotoPressed: onTakePhotoPressed,
  onAddMediaPressed: onAddMediaPressed,
  onAddEmojiPressed: onAddEmojiPressed,
);

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: themedHost(
    Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: {
          ...WidgetsApp.defaultActions,
          DismissIntent: DoNothingAction(),
        },
        child: DefaultTextEditingShortcuts(
          child: FocusScope(
            autofocus: true,
            child: Overlay.wrap(
              child: ColoredBox(
                color: fakeTheme.color.background.defaults.normal,
                child: SizedBox(
                  width: _hostWidth,
                  height: _hostHeight,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<StratumChatAttachmentMedia> _picture(WidgetTester tester) async {
  final decoded = await pictureOf(tester, width: 6, height: 4);
  return StratumChatAttachmentMedia(
    id: 'p0',
    image: ReadyPicture(decoded),
    aspectRatio: 1.5,
    caption: 'Photo 0',
  );
}

final Finder _editable = find.descendant(
  of: find.byType(StratumTextAreaEditor),
  matching: find.byType(EditableText),
);

void main() {
  group('StratumChatView reports the message the reader acts on', () {
    testWidgets('the Retry of a failed message reports that message', (
      tester,
    ) async {
      final failed = _message(
        2,
        author: _me,
        status: StratumChatSendStatus.failed,
      );
      final reported = <StratumChatMessageData>[];
      await tester.pumpWidget(
        _host(_view([_message(1), failed], onRetryPressed: reported.add)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));

      expect(reported, [failed]);
    });

    testWidgets('the discard of a failed message reports that message', (
      tester,
    ) async {
      final failed = _message(
        2,
        author: _me,
        status: StratumChatSendStatus.failed,
      );
      final reported = <StratumChatMessageData>[];
      await tester.pumpWidget(
        _host(_view([_message(1), failed], onDiscardPressed: reported.add)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Discard'));

      expect(reported, [failed]);
    });

    testWidgets('a message that fails after it showed offers Retry for it', (
      tester,
    ) async {
      final sending = _message(
        2,
        author: _me,
        status: StratumChatSendStatus.sending,
      );
      final reported = <StratumChatMessageData>[];
      await tester.pumpWidget(
        _host(_view([_message(1), sending], onRetryPressed: reported.add)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Retry'), findsNothing);

      final failed = sending.copyWith(status: StratumChatSendStatus.failed);
      await tester.pumpWidget(
        _host(_view([_message(1), failed], onRetryPressed: reported.add)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));

      expect(reported, [failed]);
    });

    testWidgets('a failed message with no callback shows no Retry and no '
        'discard', (tester) async {
      await tester.pumpWidget(
        _host(
          _view([
            _message(1, author: _me, status: StratumChatSendStatus.failed),
          ]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsNothing);
      expect(find.bySemanticsLabel('Discard'), findsNothing);
    });

    testWidgets('a tap on a picture reports that attachment', (tester) async {
      final picture = await _picture(tester);
      final reported = <StratumChatAttachmentMedia>[];
      await tester.pumpWidget(
        _host(
          _view([
            _message(1, attachments: [picture]),
          ], onMediaPressed: reported.add),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Photo 0'));

      expect(reported, [picture]);
    });

    testWidgets('a tap on a file name reports that attachment', (tester) async {
      const file = StratumChatAttachmentFile(id: 'f0', name: 'Report.pdf');
      final reported = <StratumChatAttachmentFile>[];
      await tester.pumpWidget(
        _host(
          _view([
            _message(1, attachments: [file]),
          ], onFilePressed: reported.add),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Report.pdf'));

      expect(reported, [file]);
    });
  });

  group('StratumChatView passes the composer through', () {
    testWidgets('the composer sends the typed text through onSend', (
      tester,
    ) async {
      final sent = <String>[];
      await tester.pumpWidget(_host(_view([_message(1)], onSend: sent.add)));
      await tester.pumpAndSettle();

      await tester.showKeyboard(_editable);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'On my way',
          selection: TextSelection.collapsed(offset: 9),
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));

      expect(sent, ['On my way']);
    });

    testWidgets('the thread names the field and the labels replace its '
        'built-in ones', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_view([_message(1)])));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Message Support'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          _view(
            [_message(1)],
            fieldLabel: 'Write to Support',
            placeholder: 'Go',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Write to Support'), findsOneWidget);
      expect(find.text('Go'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the error text, the uploads, and the four tools reach the '
        'composer', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        _host(
          _view(
            [_message(1)],
            errorText: 'Message too long',
            uploads: const [StratumChatUpload(id: 'u0', name: 'receipt.png')],
            onUploadRemoved: (upload) => calls.add('remove ${upload.name}'),
            onAttachFilePressed: () => calls.add('file'),
            onTakePhotoPressed: () => calls.add('camera'),
            onAddMediaPressed: () => calls.add('media'),
            onAddEmojiPressed: () => calls.add('emoji'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Message too long'), findsOneWidget);

      for (final icon in [
        PhosphorIconsRegular.paperclip,
        PhosphorIconsRegular.camera,
        PhosphorIconsRegular.imageSquare,
        PhosphorIconsRegular.smiley,
        PhosphorIconsRegular.x,
      ]) {
        await tester.tap(find.byIcon(icon));
      }

      expect(calls, ['file', 'camera', 'media', 'emoji', 'remove receipt.png']);
    });
  });
}
