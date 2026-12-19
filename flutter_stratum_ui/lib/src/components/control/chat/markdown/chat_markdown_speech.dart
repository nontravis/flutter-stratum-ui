/// Reduces markdown [source] to the plain words a screen reader speaks.
///
/// Drops fenced code blocks, heading, quote, and list markers, and emphasis
/// marks; a link reads its text, an image its alt text, and an inline code
/// span its code. Each line is scanned a fixed number of times, so the cost
/// stays linear in the source.
String markdownToSpeech(String source) {
  final words = <String>[];
  String? fence;
  for (final line in source.split('\n')) {
    final marker = _fenceMarker.firstMatch(line)?.group(1);
    if (fence != null) {
      if (marker != null && marker.startsWith(fence)) fence = null;
      continue;
    }
    if (marker != null) {
      fence = marker;
      continue;
    }
    final plain = _plainLine(line);
    if (plain.isNotEmpty) words.add(plain);
  }
  return words.join(' ');
}

final RegExp _fenceMarker = RegExp('^ {0,3}(`{3,}|~{3,})');
final RegExp _lineMarker = RegExp(
  r'^\s*(?:>\s*)*(?:#{1,6}\s+|[-*+]\s+|\d+[.)]\s+)?',
);
final RegExp _alertTag = RegExp(r'\[!\w+\]');
final RegExp _linkOrImage = RegExp(r'!?\[([^\]]*)\]\([^)]*\)');
final RegExp _autolink = RegExp(r'<((?:https?|mailto):[^>\s]*)>');
final RegExp _codeSpan = RegExp('`+([^`]*)`+');
final RegExp _emphasis = RegExp(r'\*+|~~|(?<!\w)_+|_+(?!\w)');
final RegExp _spaces = RegExp(r'\s+');

String _plainLine(String line) => line
    .replaceFirst(_lineMarker, '')
    .replaceAll(_alertTag, '')
    .replaceAllMapped(_linkOrImage, (match) => match[1]!)
    .replaceAllMapped(_autolink, (match) => match[1]!)
    .replaceAllMapped(_codeSpan, (match) => match[1]!)
    .replaceAll(_emphasis, '')
    .replaceAll(_spaces, ' ')
    .trim();
