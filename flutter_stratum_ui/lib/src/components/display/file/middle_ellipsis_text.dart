import 'package:flutter_stratum_ui/src/components/overlay/tooltip/cut_text.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The mark that stands for the characters cut from the middle of a name.
const String _ellipsis = '…';

/// Shortens [name] in the middle until it fits [maxWidth] on one line.
///
/// Keeps the extension, read from the last dot after the first character, and
/// splits the rest of the room between the start of the name and the
/// characters just before the extension. Returns [name] unchanged when it
/// already fits, and the ellipsis with the extension alone when even that is
/// wider than [maxWidth].
String middleEllipsize(
  String name,
  double maxWidth,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) {
  final cut = _NameCut(name);
  final kept = fitCut(
    most: cut.most,
    spanOf: (kept) => TextSpan(text: cut.keep(kept), style: style),
    maxWidth: maxWidth,
    scaler: scaler,
    direction: direction,
  );
  return cut.keep(kept);
}

/// Shows [name] on one line, shortened in the middle when the space is too
/// narrow, with the extension kept.
///
/// The screen reader reads the whole [name]; a shortened name shows in full in
/// a tooltip on a pointer rest, a long press, and the keyboard focus of the
/// control above it.
class MiddleEllipsisText extends StatelessWidget {
  const new(this.name, {super.key, this.style});

  /// The text to show, such as a file name.
  final String name;

  /// The text style over the inherited one.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final cut = _NameCut(name);
    return CutText(
      text: name,
      most: cut.most,
      spanOf: (kept) => TextSpan(text: cut.keep(kept)),
      style: style,
    );
  }
}

/// How a name gives way: from the middle of its stem, never its extension.
class _NameCut {
  factory(String name) {
    final lastDot = name.lastIndexOf('.');
    final stemEnd = lastDot > 0 ? lastDot : name.length;
    return _NameCut._(
      name,
      name.substring(0, stemEnd).characters,
      name.substring(stemEnd),
    );
  }

  const new _(this._name, this._stem, this._extension);

  final String _name;
  final Characters _stem;
  final String _extension;

  int get most => _stem.length;

  /// The name with [kept] characters of its stem, split around the ellipsis.
  String keep(int kept) {
    if (kept == most) return _name;
    final head = (kept + 1) ~/ 2;
    final tail = kept ~/ 2;
    return '${_stem.take(head)}$_ellipsis${_stem.takeLast(tail)}$_extension';
  }
}
