/// What became of one piece of a commit.
///
/// Internal: no barrel exports this file.
sealed class TagOutcome {
  const new(this.value);

  /// The trimmed piece.
  final String value;
}

/// A piece that joins the list.
final class TagAdded extends TagOutcome {
  const new(super.value);
}

/// A piece equal to a tag already present or to an earlier piece.
final class TagDuplicate extends TagOutcome {
  const new(super.value);
}

/// The commas of the ASCII, Arabic, full-width, and ideographic scripts, and
/// the line breaks; the semicolon stays text.
const String _separators = r',\u060C\uFF0C\u3001\r\n';

final RegExp _separator = RegExp('[$_separators]');

final RegExp _pieceBreak = RegExp('\\r\\n|[$_separators]');

/// Whether [text] holds a comma of any script or a line break.
bool hasTagSeparator(String text) => text.contains(_separator);

/// The text an edit put in: [next] without the head and tail it shares with
/// [previous].
String insertedText(String previous, String next) {
  final room = previous.length < next.length ? previous.length : next.length;
  var head = 0;
  while (head < room && previous[head] == next[head]) {
    head++;
  }
  var tail = 0;
  while (tail < room - head &&
      previous[previous.length - 1 - tail] == next[next.length - 1 - tail]) {
    tail++;
  }
  return next.substring(head, next.length - tail);
}

/// Splits [text] on commas of any script and line breaks, keeping the last
/// piece.
List<String> splitPaste(String text) => text.split(_pieceBreak);

/// Trims each of [pieces], skips a blank one silently, and marks one equal to
/// a tag of [current] or to an earlier piece as a duplicate.
///
/// `next` is [current] with each added piece last, in order; `outcomes` lists
/// one entry per non-blank piece.
({List<String> next, List<TagOutcome> outcomes}) commitPieces(
  List<String> pieces,
  List<String> current,
) {
  final next = [...current];
  final outcomes = <TagOutcome>[];
  for (final piece in pieces) {
    final value = piece.trim();
    if (value.isEmpty) continue;
    if (next.contains(value)) {
      outcomes.add(TagDuplicate(value));
    } else {
      next.add(value);
      outcomes.add(TagAdded(value));
    }
  }
  return (next: next, outcomes: outcomes);
}

/// Splits [pending] by whether [nextValue] holds each piece.
///
/// `text` joins the left-out pieces with ", "; `accepted` lists the pieces
/// [nextValue] holds.
({String text, List<String> accepted}) settlePending(
  List<String> pending,
  List<String> nextValue,
) {
  final accepted = [
    for (final piece in pending)
      if (nextValue.contains(piece)) piece,
  ];
  final leftOut = [
    for (final piece in pending)
      if (!nextValue.contains(piece)) piece,
  ];
  return (text: leftOut.join(', '), accepted: accepted);
}
