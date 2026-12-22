import 'package:flutter_stratum_ui/src/components/control/chat/chat_stream_reveal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/late_font_face.dart';

/// Every glyph of the test font is as wide as its size, so a word of four
/// letters at this size is 40 dp wide.
const TextStyle _style = TextStyle(fontSize: 10);

const Duration _frame = Duration(milliseconds: 16);

class _Probe extends StatelessWidget {
  const new({
    required this.text,
    required this.streaming,
    this.onWillGrow,
    this.direction = TextDirection.ltr,
  });

  final String text;
  final bool streaming;
  final VoidCallback? onWillGrow;
  final TextDirection direction;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: direction,
    child: ChatStreamReveal(
      text: text,
      streaming: streaming,
      style: _style,
      onWillGrow: onWillGrow,
      builder: (context, shown) => Text(shown, key: const Key('shown')),
    ),
  );
}

Widget _host(Widget child, {bool reduced = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: themedHost(child),
);

String _shown(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('shown'))).data!;

void main() {
  group('reveal speed', () {
    test('is the greater of 40 dp per second and the remaining width over '
        '1.05 s', () {
      expect(revealSpeed(0), 40);
      expect(revealSpeed(42), 40);
      expect(revealSpeed(210), closeTo(200, 1e-9));
    });
  });

  group('streamed text', () {
    testWidgets('reveals at the floor speed of 40 dp per second', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done', streaming: true)),
      );
      expect(_shown(tester), isEmpty);

      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 500));
      expect(_shown(tester), 'Do');

      await tester.pumpAndSettle();
      expect(_shown(tester), 'Done');
    });

    testWidgets('a chunk that arrives mid-reveal moves on from where the '
        'reveal stood, and a caught-up reveal wakes for the next chunk', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done', streaming: true)),
      );
      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 500));
      expect(_shown(tester), 'Do');

      await tester.pumpWidget(
        _host(const _Probe(text: 'Done and more', streaming: true)),
      );
      expect(_shown(tester), 'Do');
      await tester.pump(const Duration(milliseconds: 200));
      expect(_shown(tester).length, greaterThan(2));

      await tester.pumpAndSettle();
      expect(_shown(tester), 'Done and more');
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(
        _host(const _Probe(text: 'Done and more words', streaming: true)),
      );
      expect(_shown(tester), 'Done and more');
      await tester.pumpAndSettle();
      expect(_shown(tester), 'Done and more words');
    });

    testWidgets('text measures again once its Google face registers', (
      tester,
    ) async {
      fakeGoogleFaces();
      Widget probe() => _host(
        ChatStreamReveal(
          text: 'i' * 8,
          streaming: true,
          style: const TextStyle(fontSize: 10, fontFamily: 'Late Reveal'),
          builder: (context, shown) => Text(shown, key: const Key('shown')),
        ),
      );
      await tester.pumpWidget(probe());

      await registerRealFace(tester, 'Late Reveal');
      await tester.pumpWidget(probe());
      await tester.pump(_frame);
      // The narrow glyphs of the real face pass whole at the floor speed.
      await tester.pump(const Duration(milliseconds: 700));

      expect(_shown(tester), 'i' * 8);
    });

    testWidgets('the end of the stream lets the reveal finish what it has', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done', streaming: true)),
      );
      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 500));

      await tester.pumpWidget(
        _host(const _Probe(text: 'Done', streaming: false)),
      );
      expect(_shown(tester), 'Do');
      await tester.pumpAndSettle();
      expect(_shown(tester), 'Done');
    });

    testWidgets('never cuts an emoji in two while it reveals', (tester) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Hi 👍🏽 ok', streaming: true)),
      );
      await tester.pump(_frame);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        final shown = _shown(tester);
        expect(tester.takeException(), isNull);
        expect(shown.characters.toString(), shown);
        expect('Hi 👍🏽 ok'.startsWith(shown), isTrue);
      }
      await tester.pumpAndSettle();
      expect(_shown(tester), 'Hi 👍🏽 ok');
    });

    testWidgets('chunks that extend the text keep the reveal on whole '
        'characters, a character a chunk split included', (tester) async {
      const family = 'Hi \u{1F468}\u200D\u{1F469} ok and more words here';
      final chunks = ['Hi \u{1F468}', 'Hi \u{1F468}\u200D\u{1F469} ok', family];
      final whole = {
        for (var i = 0; i <= family.characters.length; i++)
          family.characters.take(i).toString(),
      };
      var previous = 0;
      for (final chunk in chunks) {
        await tester.pumpWidget(_host(_Probe(text: chunk, streaming: true)));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          final shown = _shown(tester);
          expect(whole, contains(shown));
          expect(shown.length, greaterThanOrEqualTo(previous));
          previous = shown.length;
        }
      }
      await tester.pumpAndSettle();
      expect(_shown(tester), family);
    });

    testWidgets('reads from the start edge in a right-to-left layout', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const _Probe(
            text: 'Done',
            streaming: true,
            direction: TextDirection.rtl,
          ),
        ),
      );
      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 500));

      expect(_shown(tester), 'Do');
    });

    testWidgets('tells the owner before each step that grows the text', (
      tester,
    ) async {
      var grows = 0;
      await tester.pumpWidget(
        _host(_Probe(text: 'Done', streaming: true, onWillGrow: () => grows++)),
      );
      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 500));

      expect(grows, greaterThan(0));
    });
  });

  group('text that is not streaming', () {
    testWidgets('shows at once when the message arrives whole', (tester) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done and more', streaming: false)),
      );

      expect(_shown(tester), 'Done and more');
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('shows an edit of a whole message at once', (tester) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done', streaming: false)),
      );
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done and edited', streaming: false)),
      );

      expect(_shown(tester), 'Done and edited');
    });
  });

  group('a finished message that streams again', () {
    testWidgets('reveals its text from the start', (tester) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done and more', streaming: false)),
      );
      expect(_shown(tester), 'Done and more');

      await tester.pumpWidget(
        _host(const _Probe(text: 'Done and more', streaming: true)),
      );
      expect(_shown(tester), isEmpty);
      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 500));
      expect(_shown(tester), isNotEmpty);
      expect(_shown(tester).length, lessThan('Done and more'.length));
    });
  });

  group('reduced motion', () {
    testWidgets('shows streamed text at once', (tester) async {
      await tester.pumpWidget(
        _host(const _Probe(text: 'Done', streaming: true), reduced: true),
      );
      expect(_shown(tester), 'Done');

      await tester.pumpWidget(
        _host(
          const _Probe(text: 'Done and more', streaming: true),
          reduced: true,
        ),
      );
      expect(_shown(tester), 'Done and more');
      expect(tester.binding.transientCallbackCount, 0);
    });
  });
}
