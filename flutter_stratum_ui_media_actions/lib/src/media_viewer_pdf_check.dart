import 'dart:io' show RawZLibFilter;
import 'dart:isolate' show Isolate, ReceivePort, SendPort;
import 'dart:math' as math;
import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';

/// The most bytes one compressed part of a PDF may inflate to.
///
/// PDFium reads a page's drawing commands in one go that nothing can stop, so
/// a few KB that inflate to GBs would hold it for minutes. The slowest part of
/// this size took 20 seconds to open and 24 to draw on a busy Mac: such a file
/// shows the card, and other files wait that long. A whole font still fits;
/// pictures may be larger, as PDFium reads those line by line.
const int kMediaViewerPdfMaxInflatedBytes = 32 * 1024 * 1024;

/// The most bytes all checked parts may inflate to, every layer counted, so
/// many parts under the limit cannot keep the check busy.
const int kMediaViewerPdfMaxTotalInflatedBytes = 256 * 1024 * 1024;

/// How many times one part may be compressed over; PDF writers use one.
const int _maxLayers = 4;

const int _inputChunk = 16 * 1024;

/// Refuses [bytes] when a plainly marked part inflates past
/// [kMediaViewerPdfMaxInflatedBytes], or all of them past
/// [kMediaViewerPdfMaxTotalInflatedBytes], counting as it inflates and keeping
/// nothing. A file can still hide such a part, which the time limit on PDFium
/// then meets.
///
/// Runs on its own isolate, which has ended when the future does. Once
/// [stopped] completes, the isolate is killed and the file refused.
Future<void> checkPdfParts(
  Uint8List bytes, {
  required Future<void> stopped,
}) async {
  final port = ReceivePort();
  final isolate = await Isolate.spawn(
    _checkOf(bytes),
    port.sendPort,
    onExit: port.sendPort,
  );
  stopped.then((_) => isolate.kill(priority: Isolate.immediate)).ignore();
  bool? isOversized;
  // The exit arrives last, as null.
  await for (final message in port) {
    if (message is! bool) break;
    isOversized = message;
  }
  if (isOversized == null) {
    throw const MediaViewerRefusal('the check of the PDF did not finish');
  }
  if (isOversized) {
    throw const MediaViewerRefusal('the PDF inflates too far');
  }
}

/// Holds [bytes] alone, since an isolate takes no port or future of its caller.
void Function(SendPort) _checkOf(Uint8List bytes) =>
    (port) => port.send(_hasOversizedPart(bytes));

final List<int> _streamStart = 'stream'.codeUnits;
final List<int> _streamEnd = 'endstream'.codeUnits;
final List<int> _objectStart = ' obj'.codeUnits;

bool _hasOversizedPart(Uint8List bytes) {
  final total = _Total();
  var at = 0;
  while (true) {
    final keyword = _find(bytes, _streamStart, at);
    if (keyword < 0) return false;
    var start = keyword + _streamStart.length;
    if (start < bytes.length && bytes[start] == 0x0D) start++;
    if (start < bytes.length && bytes[start] == 0x0A) start++;
    final end = _find(bytes, _streamEnd, start);
    final stop = end < 0 ? bytes.length : end;
    if (!_isUnread(bytes, at, keyword)) {
      final counter = _Inflater(1, total);
      for (var from = start; from < stop && counter.isOpen;) {
        final to = math.min(from + _inputChunk, stop);
        counter.add(Uint8List.sublistView(bytes, from, to));
        from = to;
      }
      if (counter.isOver) return true;
    }
    if (end < 0) return false;
    at = end + _streamEnd.length;
  }
}

/// Whether the part whose header lies in [from] to [to] is a picture, which
/// PDFium reads by the line, or an attached file, which it never reads.
bool _isUnread(Uint8List bytes, int from, int to) {
  var start = from;
  for (var at = from; at >= 0 && at < to;) {
    at = _find(bytes, _objectStart, at, to);
    if (at < 0) break;
    start = at += _objectStart.length;
  }
  final header = String.fromCharCodes(bytes, start, to);
  return _unread.hasMatch(header);
}

final _unread = RegExp(r'/Subtype\s*/Image\b|/Type\s*/EmbeddedFile\b');

int _find(Uint8List bytes, List<int> word, int from, [int? to]) {
  final last = (to ?? bytes.length) - word.length;
  final first = word.first;
  for (var at = from; at <= last; at++) {
    if (bytes[at] != first) continue;
    var matched = 1;
    while (matched < word.length && bytes[at + matched] == word[matched]) {
      matched++;
    }
    if (matched == word.length) return at;
  }
  return -1;
}

/// What all parts of a file have inflated to.
class _Total {
  int _count = 0;

  bool get isOver => _count > kMediaViewerPdfMaxTotalInflatedBytes;

  void add(int bytes) => _count += bytes;
}

/// Inflates what it is given and counts it, through every further layer.
class _Inflater {
  new(this._layer, this._total);

  final int _layer;
  final _Total _total;
  RawZLibFilter? _filter;
  _Inflater? _inner;
  int _count = 0;
  bool _hasStarted = false;
  bool _hasEnded = false;

  bool get isOver =>
      _count > kMediaViewerPdfMaxInflatedBytes ||
      _total.isOver ||
      (_inner?.isOver ?? false);

  /// Whether more bytes may still change the count.
  bool get isOpen => !_hasEnded && !isOver;

  void add(Uint8List bytes) {
    if (!_hasStarted) {
      _hasStarted = true;
      if (!_isZLib(bytes)) {
        _hasEnded = true;
        return;
      }
      _filter = RawZLibFilter.inflateFilter();
    }
    try {
      final filter = _filter!..process(bytes, 0, bytes.length);
      while (isOpen) {
        final out = filter.processed(flush: false);
        if (out == null) return;
        _count += out.length;
        _total.add(out.length);
        if (_layer < _maxLayers) {
          final inner = _inner ??= _Inflater(_layer + 1, _total);
          if (inner.isOpen) inner.add(Uint8List.fromList(out));
        }
      }
    } on FormatException {
      // PDFium shows a damaged part as far as it inflates, and so far it fits.
      _hasEnded = true;
    }
  }

  static bool _isZLib(Uint8List bytes) =>
      bytes.length > 1 &&
      bytes[0] & 0x0F == 8 &&
      (bytes[0] << 8 | bytes[1]) % 31 == 0;
}
