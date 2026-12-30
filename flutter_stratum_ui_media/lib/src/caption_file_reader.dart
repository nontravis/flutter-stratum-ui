import 'dart:collection';
import 'dart:convert';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

const _byteOrderMark = '\uFEFF';
const _arrow = '-->';

// Each repeat below is bounded or stops at a character it cannot take, so a
// hostile line is matched in linear time. Nine digits of hours still fit a
// Duration.
const _webVttTime = r'(?:(\d{1,9}):)?([0-5]\d):([0-5]\d)[.,](\d{3})';
const _srtTime = r'(?:(\d{1,9}):)?([0-5]?\d):([0-5]?\d)[.,](\d{1,3})';
final RegExp _webVttTiming = _timingOf(_webVttTime);
final RegExp _srtTiming = _timingOf(_srtTime);
final _cueNumber = RegExp(r'^[ \t]*\d+[ \t]*$');
final _webVttTag = RegExp('<[^>]*>?');
final _srtTag = RegExp(
  r'</?(?:b|i|u|s|font)(?:\s[^<>]*)?>|\{\\[^{}]*\}',
  caseSensitive: false,
);

final _reference = RegExp(
  '&(?:#[xX]([0-9a-fA-F]+);?|#([0-9]+);?|([a-zA-Z]+);)',
);
// The names caption files use, not all that HTML has.
const _namedCharacters = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': '\u00A0',
  'lrm': '\u200E',
  'rlm': '\u200F',
  'shy': '\u00AD',
  'hellip': '\u2026',
  'ndash': '\u2013',
  'mdash': '\u2014',
  'lsquo': '\u2018',
  'rsquo': '\u2019',
  'ldquo': '\u201C',
  'rdquo': '\u201D',
  'laquo': '\u00AB',
  'raquo': '\u00BB',
  'copy': '\u00A9',
  'reg': '\u00AE',
  'trade': '\u2122',
  'deg': '\u00B0',
  'middot': '\u00B7',
  'bull': '\u2022',
  'iexcl': '\u00A1',
  'iquest': '\u00BF',
};

RegExp _timingOf(String time) =>
    RegExp('^[ \\t]*$time[ \\t]*$_arrow[ \\t]*$time(?!\\d)');

/// Reads the [text] of an SRT or a WebVTT file into a caption track, taking it
/// as WebVTT when its first line says `WEBVTT`.
///
/// A cue that cannot be read is left out. Styles, regions, cue positions, and
/// text tags are dropped, since the player sets the look.
///
/// A number reference such as `&#39;` becomes its character, and so do the
/// names caption files use, such as `&amp;` and `&hellip;`. Any other name
/// stays as written.
///
/// In SRT, a last line of digits alone is taken for the number of the next cue
/// and dropped when no blank line comes before that cue's time.
///
/// The whole [text] is read at once, on the thread that calls it.
MediaCaptionTrack readCaptionTrack(
  String text, {
  required String label,
  required Locale language,
}) {
  final content = (text.startsWith(_byteOrderMark) ? text.substring(1) : text)
      .replaceAll('\u0000', '\uFFFD');
  final lines = const LineSplitter().convert(content);
  final isWebVtt = lines.isNotEmpty && _isWebVttHeader(lines.first);
  final timingPattern = isWebVtt ? _webVttTiming : _srtTiming;
  // A splay tree keeps the file's order among equal starts, and stays fast on
  // any order of them.
  final cuesByStart = SplayTreeMap<Duration, List<MediaCaptionCue>>();

  Duration? start;
  Duration? end;
  final textLines = <String>[];

  void closeCue() {
    final cueStart = start;
    final cueEnd = end;
    start = null;
    if (cueStart == null || cueEnd == null || cueEnd <= cueStart) return;
    final cueText = _plainText(textLines.join('\n'), isWebVtt: isWebVtt);
    if (cueText.isEmpty) return;
    cuesByStart
        .putIfAbsent(cueStart, () => [])
        .add(MediaCaptionCue(start: cueStart, end: cueEnd, text: cueText));
  }

  for (final line in lines) {
    final timing = line.contains(_arrow)
        ? timingPattern.firstMatch(line)
        : null;
    // WebVTT allows no arrow in a cue's text, so there any arrow ends the cue.
    // SRT has no such rule, so there only a timing line does.
    if (timing != null || (isWebVtt && line.contains(_arrow))) {
      // With no blank line before it, the next SRT cue's number was taken for
      // text.
      if (!isWebVtt &&
          textLines.isNotEmpty &&
          _cueNumber.hasMatch(textLines.last)) {
        textLines.removeLast();
      }
      closeCue();
      if (timing == null) continue;
      start = _timeAt(timing, 1);
      end = _timeAt(timing, 5);
      textLines.clear();
    } else if (isWebVtt ? line.isEmpty : line.trim().isEmpty) {
      closeCue();
    } else if (start != null) {
      textLines.add(line);
    }
  }
  closeCue();

  return MediaCaptionTrack(
    label: label,
    language: language,
    cues: [for (final cues in cuesByStart.values) ...cues],
  );
}

bool _isWebVttHeader(String line) =>
    line == 'WEBVTT' ||
    line.startsWith('WEBVTT ') ||
    line.startsWith('WEBVTT\t');

/// The time in the four groups of [timing] that begin at [group].
Duration _timeAt(RegExpMatch timing, int group) => Duration(
  hours: int.parse(timing[group] ?? '0'),
  minutes: int.parse(timing[group + 1]!),
  seconds: int.parse(timing[group + 2]!),
  milliseconds: int.parse(timing[group + 3]!),
);

String _plainText(String text, {required bool isWebVtt}) => text
    .replaceAll(isWebVtt ? _webVttTag : _srtTag, '')
    .replaceAllMapped(_reference, (match) {
      final hex = match[1];
      final decimal = match[2];
      if (hex != null) return _character(int.tryParse(hex, radix: 16));
      if (decimal != null) return _character(int.tryParse(decimal));
      return _namedCharacters[match[3]] ?? match[0]!;
    })
    .trim();

/// The character the number [code] stands for, U+FFFD for a number that is no
/// character.
String _character(int? code) {
  final isSurrogate = code != null && code >= 0xD800 && code <= 0xDFFF;
  if (code == null || code == 0 || isSurrogate || code > 0x10FFFF) {
    return '\uFFFD';
  }
  return String.fromCharCode(code);
}
