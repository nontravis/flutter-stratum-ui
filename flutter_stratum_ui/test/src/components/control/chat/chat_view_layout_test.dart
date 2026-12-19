import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const double _height = 700;

final DateTime _now = DateTime(2026, 12, 13, 10);

const StratumChatUser _me = StratumChatUser(id: 'me', name: 'Me');
const StratumChatUser _anna = StratumChatUser(id: 'anna', name: 'Anna');

final String _long = List.filled(60, 'wrapping').join(' ');

StratumChatMessageData _message(
  String id, {
  StratumChatUser author = _anna,
  String? text,
  List<StratumChatAttachment> attachments = const [],
}) => StratumChatMessageData(
  id: id,
  author: author,
  time: _now.subtract(const Duration(minutes: 5)),
  text: text ?? 'Text $id',
  attachments: attachments,
);

Widget _host(
  List<StratumChatMessageData> messages, {
  double width = 400,
  TextDirection textDirection = TextDirection.ltr,
  MediaQueryData media = const MediaQueryData(),
}) => MediaQuery(
  data: media,
  child: themedHost(
    textDirection: textDirection,
    SizedBox(
      width: width,
      height: _height,
      child: Overlay.wrap(
        child: StratumChatView(
          messages: messages,
          currentUser: _me,
          thread: 'Support',
          now: _now,
        ),
      ),
    ),
  ),
);

Future<void> _show(
  WidgetTester tester,
  List<StratumChatMessageData> messages, {
  double width = 400,
  TextDirection textDirection = TextDirection.ltr,
  MediaQueryData media = const MediaQueryData(),
  bool settle = true,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, _height);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _host(messages, width: width, textDirection: textDirection, media: media),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(seconds: 1));
  }
}

/// The bubble that holds the words [text]: the nearest box that paints.
Rect _bubble(WidgetTester tester, String text) => tester.getRect(
  find.ancestor(of: find.text(text), matching: find.byType(DecoratedBox)).first,
);

Rect _list(WidgetTester tester) => tester.getRect(find.byType(StratumChatView));

double _md(WidgetTester tester) =>
    StratumTheme.of(tester.element(find.byType(StratumChatView))).space.md;

void main() {
  group('StratumChatView bubble size', () {
    testWidgets('a bubble hugs a short text', (tester) async {
      await _show(tester, [_message('a', text: 'Hi')]);

      expect(_bubble(tester, 'Hi').width, lessThan(100));
    });

    testWidgets('a long text wraps in a bubble of at most 75% of the list '
        'width', (tester) async {
      await _show(tester, [_message('a', text: _long)]);

      final width = _bubble(tester, _long).width;
      expect(width, lessThanOrEqualTo(_list(tester).width * 0.75));
      expect(width, greaterThan(_list(tester).width * 0.5));
    });

    testWidgets('the cap follows the list width', (tester) async {
      await _show(tester, [_message('a', text: _long)], width: 300);

      expect(
        _bubble(tester, _long).width,
        lessThanOrEqualTo(_list(tester).width * 0.75),
      );
    });

    testWidgets('right to left puts the own message on the end side, the '
        'left, and a received one on the right', (tester) async {
      final messages = [
        _message('a', text: 'Received'),
        _message('b', author: _me, text: 'Sent'),
      ];
      await _show(tester, messages);
      final list = _list(tester);
      expect(_bubble(tester, 'Sent').center.dx, greaterThan(list.center.dx));
      expect(_bubble(tester, 'Received').center.dx, lessThan(list.center.dx));

      await _show(tester, messages, textDirection: TextDirection.rtl);

      expect(_bubble(tester, 'Sent').center.dx, lessThan(list.center.dx));
      expect(
        _bubble(tester, 'Received').center.dx,
        greaterThan(list.center.dx),
      );
    });
  });

  group('StratumChatView width on a wide window', () {
    testWidgets('the content stays near 720 px wide and centred', (
      tester,
    ) async {
      await _show(tester, [_message('a')], width: 1400);

      final row = tester.getRect(find.byType(StratumChatMessage));
      expect(row.width, inInclusiveRange(640, 720));
      expect(row.center.dx, closeTo(_list(tester).center.dx, 1));
    });

    testWidgets('the bubble cap counts from the capped content', (
      tester,
    ) async {
      await _show(tester, [_message('a', text: _long)], width: 1400);

      expect(_bubble(tester, _long).width, lessThanOrEqualTo(720 * 0.75));
    });

    testWidgets('in a sheet the view fills its parent and the content '
        'fills the view', (tester) async {
      await _show(tester, [_message('a')]);

      expect(tester.getSize(find.byType(StratumChatView)).width, 400);
      expect(tester.getSize(find.byType(StratumChatView)).height, _height);
      expect(
        tester.getRect(find.byType(StratumChatMessage)).width,
        400 - 2 * _md(tester),
      );
    });

    testWidgets('the composer sits above the safe area', (tester) async {
      await _show(tester, [
        _message('a'),
      ], media: const MediaQueryData(padding: EdgeInsets.only(bottom: 34)));

      final bottom = tester
          .getRect(find.byType(StratumChatMessageInput))
          .bottom;
      expect(bottom, lessThanOrEqualTo(_height - 34));
    });

    testWidgets('the composer sits above the keyboard', (tester) async {
      await _show(tester, [
        _message('a'),
      ], media: const MediaQueryData(viewInsets: EdgeInsets.only(bottom: 300)));

      final bottom = tester
          .getRect(find.byType(StratumChatMessageInput))
          .bottom;
      expect(bottom, lessThanOrEqualTo(_height - 300));
    });
  });

  group('StratumChatView image box', () {
    for (final ratio in [2.0, 3.0]) {
      testWidgets('the box of a picture of ratio $ratio stays inside the '
          'capped bubble on a 360 px phone and keeps its ratio down to a '
          'height of 100 px', (tester) async {
        await _show(
          tester,
          [
            _message(
              'a',
              attachments: [
                StratumChatAttachmentMedia(
                  id: 'p0',
                  image: PendingPicture(),
                  aspectRatio: ratio,
                  caption: 'Photo',
                ),
              ],
            ),
          ],
          width: 360,
          settle: false,
        );

        final box = tester.getSize(find.byKey(const ValueKey('p0')));
        expect(box.width, lessThanOrEqualTo(360 * 0.75));
        if (ratio == 2) {
          expect(box.width / box.height, closeTo(ratio, 0.01));
        } else {
          expect(box.height, 100);
        }
      });
    }

    testWidgets('the box of a picture holds its ratio before the picture '
        'loads and keeps its size when the picture arrives', (tester) async {
      final pending = PendingPicture();
      StratumChatAttachmentMedia attachment(ImageProvider image) =>
          StratumChatAttachmentMedia(
            id: 'p0',
            image: image,
            aspectRatio: 2,
            caption: 'Photo',
          );
      await _show(
        tester,
        [
          _message('a', attachments: [attachment(pending)]),
        ],
        width: 800,
        settle: false,
      );
      final held = tester.getSize(find.byKey(const ValueKey('p0')));
      expect(held.width / held.height, closeTo(2, 0.01));

      final decoded = await pictureOf(tester, width: 8, height: 4);
      await _show(
        tester,
        [
          _message('a', attachments: [attachment(ReadyPicture(decoded))]),
        ],
        width: 800,
        settle: false,
      );

      expect(tester.getSize(find.byKey(const ValueKey('p0'))), held);
    });
  });
}
