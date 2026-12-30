import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reply_bar.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/file_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// The width of the row a message sits in, as the Chat view Playground draws.
const double _rowWidth = 520;

/// The share of the row a bubble may take.
const double _reach = 0.75;

const String _short = 'Sure, take your time.';

final String _long = List.filled(40, 'wrapping').join(' ');

final DateTime _now = DateTime(2026, 12, 12, 10);

const List<StratumChatAttachment> _file = [
  StratumChatAttachment.file(id: 'f0', name: 'Report.pdf'),
];

Widget _row(
  Widget child, {
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  textDirection: textDirection,
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: SizedBox(width: _rowWidth, child: child),
  ),
);

StratumChatMessage _message({
  String? text = _short,
  bool outgoing = false,
  bool reply = false,
  String? title,
  Widget? cover,
  Widget? above,
  List<StratumChatAttachment> attachments = const [],
  List<Widget> actions = const [],
}) => StratumChatMessage(
  sender: 'Anna',
  title: title,
  cover: cover,
  above: above,
  text: text,
  time: _now.subtract(const Duration(minutes: 5)),
  now: _now,
  outgoing: outgoing,
  attachments: attachments,
  actions: actions,
  onReplyPressed: reply ? () {} : null,
);

/// The painted bubble around [inner]: the nearest box with a color.
Rect _bubble(WidgetTester tester, Finder inner) {
  final element = find
      .ancestor(of: inner, matching: find.byType(DecoratedBox))
      .evaluate()
      .firstWhere((element) {
        final decoration = (element.widget as DecoratedBox).decoration;
        return decoration is StyleDecoration && decoration.color != null;
      });
  final box = element.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

double _sm(WidgetTester tester) =>
    StratumTheme.of(tester.element(find.byType(StratumChatMessage))).space.sm;

/// The width the bubble of [text] has when it hugs its widest content: the
/// text with its padding, the Reply button with its padding, and a file row,
/// which carries its own padding.
double _hugged(WidgetTester tester, Finder text) {
  final padding = 2 * _sm(tester);
  final widest = <double>[tester.getSize(text).width + padding];
  final buttons = find.byType(StratumButton);
  if (buttons.evaluate().isNotEmpty) {
    widest.add(tester.getSize(buttons.first).width + padding);
  }
  final files = find.byType(StratumFileAttachment);
  if (files.evaluate().isNotEmpty) {
    widest.add(tester.getSize(files.first).width);
  }
  return widest.reduce(math.max);
}

void main() {
  group('StratumChatMessage bubble width', () {
    for (final outgoing in const [false, true]) {
      final side = outgoing ? 'outgoing' : 'incoming';

      for (final scale in const [1.0, 2.0]) {
        final at = scale == 1 ? '' : ' at text scale 2';

        testWidgets('$side: a short text alone hugs the text$at', (
          tester,
        ) async {
          await tester.pumpWidget(
            _row(
              _message(text: 'Ok', outgoing: outgoing),
              textScale: scale,
            ),
          );

          final text = find.text('Ok');
          expect(
            _bubble(tester, text).width,
            closeTo(_hugged(tester, text), 0.5),
          );
        });

        for (final text in const ['Ok', _short]) {
          testWidgets('$side: "$text" with Reply hugs the widest of them'
              '$at', (tester) async {
            await tester.pumpWidget(
              _row(
                _message(text: text, outgoing: outgoing, reply: true),
                textScale: scale,
              ),
            );

            final words = find.text(text);
            expect(
              _bubble(tester, words).width,
              closeTo(_hugged(tester, words), 0.5),
            );
          });
        }

        testWidgets('$side: a short text with a file hugs the widest of '
            'them$at', (tester) async {
          await tester.pumpWidget(
            _row(
              _message(text: 'Ok', outgoing: outgoing, attachments: _file),
              textScale: scale,
            ),
          );

          final text = find.text('Ok');
          expect(
            _bubble(tester, text).width,
            closeTo(_hugged(tester, text), 0.5),
          );
        });
      }

      testWidgets('$side: a title narrower than the text hugs the text', (
        tester,
      ) async {
        await tester.pumpWidget(
          _row(_message(title: 'Hi', outgoing: outgoing)),
        );

        final text = find.text(_short);
        final bubble = _bubble(tester, text);
        expect(bubble.width, closeTo(_hugged(tester, text), 0.5));
        expect(
          tester.getSize(find.byType(StratumDivider)).width,
          closeTo(bubble.width - 2 * _sm(tester), 0.5),
        );
      });

      testWidgets(
        '$side: a title over a cover that builds from its constraints '
        'hugs the text and the cover fills the bubble',
        (tester) async {
          await tester.pumpWidget(
            _row(
              _message(
                title: 'Hi',
                outgoing: outgoing,
                cover: LayoutBuilder(
                  builder: (context, box) =>
                      const SizedBox(key: Key('cover'), height: 20),
                ),
              ),
            ),
          );

          final text = find.text(_short);
          final bubble = _bubble(tester, text);
          expect(bubble.width, closeTo(_hugged(tester, text), 0.5));
          expect(
            tester.getSize(find.byKey(const Key('cover'))).width,
            closeTo(bubble.width, 0.5),
          );
        },
      );

      testWidgets('$side: a quoted reply narrower than the text hugs the '
          'text', (tester) async {
        await tester.pumpWidget(
          _row(
            _message(
              outgoing: outgoing,
              above: StratumChatQuote(
                author: 'Al',
                text: 'Hi',
                outgoing: outgoing,
              ),
            ),
          ),
        );

        final text = find.text(_short);
        expect(
          _bubble(tester, text).width,
          closeTo(_hugged(tester, text), 0.5),
        );
      });

      testWidgets('$side: a long text wraps at the reach, with Reply too', (
        tester,
      ) async {
        await tester.pumpWidget(
          _row(_message(text: _long, outgoing: outgoing, reply: true)),
        );

        expect(
          _bubble(tester, find.text(_long)).width,
          closeTo(_rowWidth * _reach, 0.5),
        );
      });
    }

    testWidgets('the time stays under the bubble, at its edge', (tester) async {
      await tester.pumpWidget(_row(_message(text: 'Ok', reply: true)));

      final bubble = _bubble(tester, find.text('Ok'));
      final time = tester.getRect(find.text('5 min ago'));
      expect(time.left, closeTo(bubble.left, 0.5));
      expect(time.top, greaterThanOrEqualTo(bubble.bottom));
    });

    testWidgets('an assistant message with an action hugs its text', (
      tester,
    ) async {
      const assistant = StratumChatUser(id: 'ai', name: 'Assistant');
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _rowWidth,
            height: 600,
            child: Overlay.wrap(
              child: StratumChatView(
                messages: [
                  StratumChatMessageData(
                    id: 'a1',
                    author: assistant,
                    time: _now.subtract(const Duration(minutes: 5)),
                    text: 'Sure',
                    isAssistant: true,
                  ),
                ],
                currentUser: const StratumChatUser(id: 'me', name: 'Me'),
                thread: 'Support',
                now: _now,
                onCopyPressed: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final markdown = find.byType(ChatMarkdown);
      final copy = find.byType(StratumButton);
      final message = tester.getSize(find.byType(StratumChatMessage)).width;
      final padding = 2 * _sm(tester);
      final bubble = _bubble(tester, markdown).width;
      expect(
        bubble,
        closeTo(
          math.max(
            tester.getSize(markdown).width + padding,
            tester.getSize(copy.first).width + padding,
          ),
          0.5,
        ),
      );
      expect(bubble, lessThan(message * _reach));
    });
  });

  group('StratumChatMessage actions row', () {
    final track = StratumButton(label: 'Track', onPressed: () {});

    /// Runs [body] on a desktop platform, whose tap target does not grow a
    /// small button's box, and restores the platform before it returns.
    Future<void> onDesktop(Future<void> Function() body) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        await body();
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    }

    testWidgets('the actions sit in a small bottom actions bar padded on every '
        'side by the small space', (tester) async {
      await onDesktop(() async {
        await tester.pumpWidget(_row(_message(reply: true, actions: [track])));

        final bar = find.byType(StratumBottomActions);
        expect(tester.widget<StratumBottomActions>(bar).size, WidgetSize.small);
        final box = tester.getRect(bar);
        final buttons = [
          for (final button in find.byType(StratumButton).evaluate())
            tester.getRect(find.byWidget(button.widget)),
        ];
        final padding = _sm(tester);
        expect(
          buttons.map((rect) => rect.left).reduce(math.min) - box.left,
          padding,
        );
        expect(
          box.right - buttons.map((rect) => rect.right).reduce(math.max),
          padding,
        );
        expect(
          buttons.map((rect) => rect.top).reduce(math.min) - box.top,
          padding,
        );
        expect(
          box.bottom - buttons.map((rect) => rect.bottom).reduce(math.max),
          padding,
        );
      });
    });

    testWidgets('a button the app passes with no size draws small', (
      tester,
    ) async {
      await onDesktop(() async {
        await tester.pumpWidget(_row(_message(actions: [track])));

        expect(tester.getSize(find.byWidget(track)).height, 32);
      });
    });

    testWidgets('the bubble stays as narrow as the bar needs for a short text '
        'and does not take the reach', (tester) async {
      await tester.pumpWidget(
        _row(_message(text: 'Ok', reply: true, actions: [track])),
      );

      final bubble = _bubble(tester, find.text('Ok'));
      expect(bubble.width, lessThan(_rowWidth * _reach));
      final needed = tester
          .renderObject<RenderBox>(find.byWidget(track))
          .getMaxIntrinsicWidth(double.infinity);
      expect(
        bubble.width,
        closeTo(math.max(80, needed) + 2 * _sm(tester), 0.5),
        reason: 'the bar is no narrower than its button or the least width',
      );
    });

    testWidgets('a long text wraps at the reach and the buttons share the '
        'bubble', (tester) async {
      await tester.pumpWidget(
        _row(_message(text: _long, reply: true, actions: [track])),
      );

      final bubble = _bubble(tester, find.text(_long));
      expect(bubble.width, closeTo(_rowWidth * _reach, 0.5));
      final reply = tester.getRect(find.byType(StratumButton).first);
      final tracked = tester.getRect(find.byWidget(track));
      expect(reply.left, closeTo(bubble.left + _sm(tester), 0.5));
      expect(tracked.right, closeTo(bubble.right - _sm(tester), 0.5));
    });

    testWidgets('the bar holds three actions and Reply, and a fifth button '
        'takes the wrapping row', (tester) async {
      List<Widget> buttons(int count) => [
        for (var i = 0; i < count; i++)
          StratumButton(label: 'Action $i', onPressed: () {}),
      ];

      await tester.pumpWidget(_row(_message(reply: true, actions: buttons(3))));
      expect(find.byType(StratumBottomActions), findsOneWidget);

      await tester.pumpWidget(_row(_message(reply: true, actions: buttons(4))));
      expect(find.byType(StratumBottomActions), findsNothing);
    });

    testWidgets('a button the app passes with no size draws small in the '
        'wrapping row too', (tester) async {
      await onDesktop(() async {
        await tester.pumpWidget(
          _row(
            _message(
              reply: true,
              actions: [
                for (final label in ['One', 'Two', 'Three', 'Four'])
                  StratumButton(label: label, onPressed: () {}),
              ],
            ),
          ),
        );

        expect(find.byType(StratumBottomActions), findsNothing);
        for (final label in ['One', 'Two', 'Three', 'Four']) {
          expect(
            tester.getSize(find.widgetWithText(StratumButton, label)).height,
            32,
            reason: label,
          );
        }
      });
    });

    testWidgets('a text narrower than the bar sits at the start edge in either '
        'direction', (tester) async {
      Future<double> textInset(TextDirection direction) async {
        await tester.pumpWidget(
          _row(
            textDirection: direction,
            _message(text: 'Ok', reply: true, actions: [track]),
          ),
        );
        final bubble = _bubble(tester, find.text('Ok'));
        final text = tester.getRect(find.text('Ok'));
        return direction == TextDirection.ltr
            ? text.left - bubble.left
            : bubble.right - text.right;
      }

      final ltr = await textInset(TextDirection.ltr);
      final rtl = await textInset(TextDirection.rtl);

      expect(rtl, closeTo(ltr, 0.5));
    });

    testWidgets('more actions than the bar has roles all still show', (
      tester,
    ) async {
      await tester.pumpWidget(
        _row(
          _message(
            reply: true,
            actions: [
              for (final label in ['One', 'Two', 'Three', 'Four'])
                StratumButton(label: label, onPressed: () {}),
            ],
          ),
        ),
      );

      for (final label in ['Reply', 'One', 'Two', 'Three', 'Four']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });
  });
}
