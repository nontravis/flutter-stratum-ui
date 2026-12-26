import 'dart:math';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

MediaCaptionTrack _read(String text) =>
    readCaptionTrack(text, label: 'English', language: const Locale('en'));

MediaCaptionCue _cue(int startMs, int endMs, String text) => MediaCaptionCue(
  start: Duration(milliseconds: startMs),
  end: Duration(milliseconds: endMs),
  text: text,
);

String _textOf(String cueText, {bool isWebVtt = true}) {
  final header = isWebVtt ? 'WEBVTT\n\n' : '';
  return _read('${header}00:00:01.000 --> 00:00:02.000\n$cueText')
      .cues
      .single
      .text;
}

void main() {
  test('the track takes the label and the language given', () {
    final track = readCaptionTrack(
      '',
      label: 'ไทย',
      language: const Locale('th'),
    );

    expect(track.label, 'ไทย');
    expect(track.language, const Locale('th'));
  });

  test('an SRT text gives its cues', () {
    const text =
        '1\n00:00:01,000 --> 00:00:04,000\nHello\n\n'
        '2\n01:02:03,004 --> 01:02:05,500\nBye\n';

    expect(_read(text).cues, [
      _cue(1000, 4000, 'Hello'),
      _cue(3723004, 3725500, 'Bye'),
    ]);
  });

  test('a WebVTT text gives its cues, with hours or without', () {
    const text =
        'WEBVTT - Talk\nKind: captions\n\n'
        'intro\n00:01.000 --> 00:04.000\nHello\n\n'
        '100:00:00.000 --> 100:00:01.000\nBye';

    expect(_read(text).cues, [
      _cue(1000, 4000, 'Hello'),
      _cue(360000000, 360001000, 'Bye'),
    ]);
  });

  test('a comma and a dot both lead the milliseconds', () {
    const text = '00:00:01.250 --> 00:00:02,750\nHello';

    expect(_read(text).cues, [_cue(1250, 2750, 'Hello')]);
  });

  test('a text of two lines keeps them', () {
    expect(_textOf('One\nTwo'), 'One\nTwo');
  });

  test('notes, styles, and regions are skipped', () {
    const text =
        'WEBVTT\n\n'
        'STYLE\n::cue { color: red; }\n\n'
        'REGION\nid:fred\nwidth:40%\n\n'
        'NOTE written by hand\nsecond line\n\n'
        '00:01.000 --> 00:02.000\nHello\n\n'
        'NOTE\nthe end';

    expect(_read(text).cues, [_cue(1000, 2000, 'Hello')]);
  });

  test('a cue starts at its time even with no blank line before it', () {
    const text =
        'WEBVTT\n00:01.000 --> 00:02.000\nHello\n'
        '00:03.000 --> 00:04.000\nBye';

    expect(_read(text).cues, [
      _cue(1000, 2000, 'Hello'),
      _cue(3000, 4000, 'Bye'),
    ]);
  });

  test('a line of spaces ends an SRT cue and stays inside a WebVTT one', () {
    const body = '00:00:01.000 --> 00:00:02.000\nOne\n \nTwo';

    expect(_read(body).cues.single.text, 'One');
    expect(_read('WEBVTT\n\n$body').cues.single.text, 'One\n \nTwo');
  });

  test('an arrow in the text of an SRT cue stays text', () {
    expect(
      _textOf('first\nGo --> there\nlast', isWebVtt: false),
      'first\nGo --> there\nlast',
    );
    expect(
      _textOf('--> this way\nlast', isWebVtt: false),
      '--> this way\nlast',
    );
  });

  test('an arrow in the text of a WebVTT cue ends the cue', () {
    expect(_textOf('first\nGo --> there\nlast'), 'first');
  });

  test('the number of the next SRT cue is not text with no blank line', () {
    const body =
        '1\n00:00:01,000 --> 00:00:02,000\n1984\n2\n'
        '00:00:03,000 --> 00:00:04,000\nb';

    expect(_read(body).cues, [_cue(1000, 2000, '1984'), _cue(3000, 4000, 'b')]);
    expect(_read('WEBVTT\n\n$body').cues.first.text, '1984\n2');
  });

  test('hours of five digits are read', () {
    const text = '10000:00:00.000 --> 10000:00:01.000\nHello';
    final cues = [_cue(36000000000, 36000001000, 'Hello')];

    expect(_read(text).cues, cues);
    expect(_read('WEBVTT\n\n$text').cues, cues);
  });

  test('SRT takes one digit minutes and seconds and short milliseconds', () {
    const text = '0:1:2,5 --> 0:1:3,50\nHello';

    expect(_read(text).cues, [_cue(62005, 63050, 'Hello')]);
    expect(_read('WEBVTT\n\n$text').cues, isEmpty);
  });

  test('the names caption files use become their characters', () {
    expect(
      _textOf(
        '&hellip;&ndash;&mdash;&lsquo;&rsquo;&ldquo;&rdquo;&laquo;&raquo;'
        '&copy;&reg;&trade;&deg;&middot;&bull;&iexcl;&iquest;&shy;',
      ),
      '\u2026\u2013\u2014\u2018\u2019\u201C\u201D\u00AB\u00BB'
      '\u00A9\u00AE\u2122\u00B0\u00B7\u2022\u00A1\u00BF\u00AD',
    );
  });

  test('a number needs no semicolon, and a name does', () {
    expect(_textOf('&#39 &#x41 &copy'), "' A &copy");
  });

  test('a null character becomes the replacement character', () {
    expect(_textOf('a\u0000b'), 'a\uFFFDb');
  });

  test('WebVTT tags are taken out of the text', () {
    expect(
      _textOf(
        '<v.loud Ann><c.yellow>Hi</c> <i>there</i> '
        '<00:01.500><lang th>you</lang></v> <b unfinished',
      ),
      'Hi there you',
    );
  });

  test('SRT tags are taken out, and another angle bracket stays', () {
    expect(
      _textOf(
        r'{\an8}<font color="#fff"><I>Hi</I></font> if a < b > c',
        isWebVtt: false,
      ),
      'Hi if a < b > c',
    );
  });

  test('entities become their characters, after the tags are out', () {
    expect(
      _textOf('&lt;i&gt; &amp;&nbsp;&quot;&apos; &#3585;&#x1F600;&lrm;&rlm;'),
      '<i> &\u00A0"\' ก😀\u200E\u200F',
    );
  });

  test('an unknown entity stays, a number of no character does not', () {
    expect(
      _textOf('&frac12; &eacute; & &; &#0; &#xD800; &#99999999999999999999;'),
      '&frac12; &eacute; & &; \uFFFD \uFFFD \uFFFD',
    );
  });

  test('a byte order mark and Windows line ends read the same', () {
    const text =
        '\uFEFFWEBVTT\r\n\r\n00:01.000 --> 00:02.000\r\nOne\r\nTwo\r\n';

    expect(_read(text).cues, [_cue(1000, 2000, 'One\nTwo')]);
    expect(_read('00:00:01,000 --> 00:00:02,000\rHello\r').cues, [
      _cue(1000, 2000, 'Hello'),
    ]);
  });

  test('settings after the time are dropped', () {
    const text =
        'WEBVTT\n\n00:01.000 --> 00:02.000 align:start position:10%\nHello\n\n'
        '00:03.000\t-->\t00:04.000\tline:0\nBye';

    expect(_read(text).cues, [
      _cue(1000, 2000, 'Hello'),
      _cue(3000, 4000, 'Bye'),
    ]);
  });

  test('a broken cue is skipped and the rest kept', () {
    const broken = [
      '00:00:0x,000 --> 00:00:02,000',
      '00:00:01,0000 --> 00:00:02,000',
      '00:00:01,000 --> 00:00:02,0000',
      '00:60:00,000 --> 00:61:00,000',
      '00:00:60,000 --> 00:01:02,000',
      '99999999999999999999:00:00,000 --> 00:00:02,000',
      '00:00:02,000 --> 00:00:02,000',
      '00:00:03,000 --> 00:00:02,000',
      '-->',
    ];
    final text = [
      for (final line in broken) '$line\nLost',
      '00:00:05,000 --> 00:00:06,000\n<i></i>',
      '00:00:07,000 --> 00:00:08,000',
      '00:00:09,000 --> 00:00:10,000\nKept',
    ].join('\n\n');

    expect(_read(text).cues, [_cue(9000, 10000, 'Kept')]);
  });

  test('a text with no cue gives a track with no cue', () {
    for (final text in ['', 'WEBVTT', 'not a caption file']) {
      expect(_read(text).cues, isEmpty, reason: text);
    }
  });

  test('cues out of order come out sorted, equal starts in file order', () {
    const text =
        '00:00:05,000 --> 00:00:06,000\nLate\n\n'
        '00:00:01,000 --> 00:00:04,000\nFirst\n\n'
        '00:00:01,000 --> 00:00:02,000\nSecond';

    expect(_read(text).cues, [
      _cue(1000, 4000, 'First'),
      _cue(1000, 2000, 'Second'),
      _cue(5000, 6000, 'Late'),
    ]);
  });

  test('a very long hostile text is read in linear time', () {
    const size = 16000;
    // Each repeat is one that a careless pattern scans to the end from every
    // place it starts. No line of the cue is blank, so all of them are its
    // text in SRT too, and the open brackets come last with no `>` after them.
    final hostile = [
      '${' ' * size}-->',
      '00:00:01.000 --> 00:00:02.000${' x' * size}',
      'kept',
      '${' ' * size}x',
      '1' * size,
      r'{\' * size,
      '&#' * size,
      '&x;' * size,
      '<i ' * size,
      '<' * size,
    ].join('\n');
    const cue = '00:00:01.000 --> 00:00:02.000\nHello there\n\n';
    final plain = cue * (hostile.length ~/ cue.length);

    int microseconds(String text) {
      final watch = Stopwatch()..start();
      final cues = _read(text).cues;
      watch.stop();
      expect(cues, isNotEmpty);
      return watch.elapsedMicroseconds;
    }

    for (final header in ['', 'WEBVTT\n\n']) {
      // Both texts run in turn and keep their best of three, so the load of the
      // machine weighs on them alike.
      var plainBest = 1 << 62;
      var hostileBest = 1 << 62;
      for (var run = 0; run < 3; run++) {
        plainBest = min(plainBest, microseconds('$header$plain'));
        hostileBest = min(hostileBest, microseconds('$header$hostile'));
      }

      printOnFailure('plain $plainBest us, hostile $hostileBest us');
      expect(hostileBest, lessThan(plainBest * 20), reason: header);
    }
  });
}
