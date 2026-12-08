import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:xml/xml.dart' show XmlException, XmlTagException;
import 'package:xml/xml_events.dart';

/// The most bytes an svg file of an installed zip may hold.
const int maxSvgBytes = 128 * 1024;

/// The most elements an svg file of an installed zip may nest.
const int maxSvgDepth = 64;

/// The longest the check reads before it gives the event loop back.
///
/// Under the 16 ms frame, so a frame never waits on one slice with room left
/// for its own work. A time budget bounds the block whatever one event costs
/// on the device, and it keeps the yield count low where the web clamps
/// nested timers to about 4 ms.
const Duration svgSliceBudget = Duration(milliseconds: 4);

/// The events read between two looks at the clock, so the clock itself costs
/// little and a slice overruns its budget by well under a millisecond.
const int svgEventsPerClockCheck = 256;

const Set<String> _refusedElements = {'image', 'script', 'style'};

/// Checks each distinct path of [paths] once, in ascending path order, with
/// [check] over its bytes in [entries]; returns the first failure, else null.
///
/// [check] defaults to [checkSvgFile]; a test passes a double to count the
/// files read. Every path must be a key of [entries].
Future<RemoteThemeFailure?> checkSvgFiles(
  Iterable<String> paths,
  Map<String, Uint8List> entries, {
  Future<RemoteThemeFailure?> Function(String path, Uint8List bytes) check =
      checkSvgFile,
}) async {
  for (final path in {...paths}.toList()..sort()) {
    final failure = await check(path, entries[path]!);
    if (failure != null) return failure;
  }
  return null;
}

/// Checks the svg file [bytes] of the zip entry [path] against the install
/// rules: at most [maxSvgBytes], at most [maxSvgDepth] nested elements, no
/// `<image>`, `<script>`, or `<style>` element, no `href` or `xlink:href` that
/// points outside the file, and tags that open and close in matching pairs.
///
/// Reads the file with the decode and the event parser the renderer reads it
/// with, and gives the event loop back after each [sliceBudget], which defaults
/// to [svgSliceBudget]. An invalid UTF-8 byte becomes U+FFFD, as it does in the
/// renderer, so it never lets a file skip the rules. An element the renderer
/// sees is an element this sees; a name in a comment or CDATA section is text
/// to both. Tags that do not match are refused, since the renderer pops a group
/// only on its own end tag and would build nesting the depth count cannot see.
/// A file the parser still cannot read breaks no rule here: it fails to draw,
/// so an illustration takes the missing-art response and a slot shows its
/// placeholder. Returns the first broken rule, else null.
Future<RemoteThemeFailure?> checkSvgFile(
  String path,
  Uint8List bytes, {
  Duration sliceBudget = svgSliceBudget,
}) async {
  if (bytes.length > maxSvgBytes) {
    return _broken(path, 'is longer than 128 KiB', measured: bytes.length);
  }
  final text = utf8.decode(bytes, allowMalformed: true);
  var depth = 0;
  var sinceClockCheck = 0;
  final slice = Stopwatch()..start();
  try {
    for (final event in parseEvents(text, validateNesting: true)) {
      if (++sinceClockCheck == svgEventsPerClockCheck) {
        sinceClockCheck = 0;
        if (slice.elapsed >= sliceBudget) {
          await Future<void>.delayed(Duration.zero);
          slice.reset();
        }
      }
      switch (event) {
        case XmlStartElementEvent():
          final failure = _checkStart(path, event, depth);
          if (failure != null) return failure;
          if (!event.isSelfClosing) depth++;
        case XmlEndElementEvent():
          depth--;
        default:
      }
    }
  } on XmlTagException {
    return _broken(path, 'is not well-formed: its tags do not match');
  } on XmlException {
    return null;
  }
  return null;
}

RemoteThemeFailure? _checkStart(
  String path,
  XmlStartElementEvent event,
  int depth,
) {
  final name = event.localName.toLowerCase();
  if (_refusedElements.contains(name)) {
    return _broken(path, 'holds a <$name> element');
  }
  if (depth + 1 > maxSvgDepth) {
    return _broken(path, 'nests more than $maxSvgDepth elements');
  }
  for (final attribute in event.attributes) {
    if (attribute.localName == 'href' && !attribute.value.startsWith('#')) {
      return _broken(path, 'holds an href that points outside the file');
    }
  }
  return null;
}

RemoteThemeFailure _broken(String path, String rule, {int? measured}) =>
    RemoteThemeFailure(
      StratumRemoteThemeErrorCode.unsafeSvg,
      'the svg file "${escapeZipText(path)}" $rule',
      path: path,
      measured: measured,
    );
