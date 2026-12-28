import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/typography/text_size.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:meta/meta.dart';

/// The mark that stands for the characters cut from a code.
const String _ellipsis = '…';

/// Takes no width and draws nothing.
const String _leftToRightMark = '\u200E';

const List<FontSize> _drawnSizes = [
  FontSize.s10,
  FontSize.s12,
  FontSize.s14,
  FontSize.s16,
];

/// A size and lengths a code can be drawn with.
@internal
class SettledAddressText {
  const new({
    required this.fontSize,
    required this.startLength,
    required this.endLength,
  });

  final FontSize fontSize;
  final int startLength;
  final int endLength;
}

/// The nearest of the four sizes, an end of 1 at least, a start of 0 at least.
@internal
SettledAddressText settledAddressText({
  required FontSize fontSize,
  required int startLength,
  required int endLength,
}) => SettledAddressText(
  fontSize: nearestFontSize(_drawnSizes, fontSize.value) ?? FontSize.s16,
  startLength: math.max(startLength, 0),
  endLength: math.max(endLength, 1),
);

/// The runs of a code, and what a cut takes from.
///
/// The characters before the end give way from the last one back, so the end
/// always stays and the prefix goes last.
@internal
class AddressTextCut {
  /// - [prefix]: a run of its own only when [code] starts with it.
  /// - [startLength]: 0 at least.
  /// - [endLength]: 1 at least.
  factory({
    required String code,
    required StratumAddressTextLayout layout,
    required String? prefix,
    required int startLength,
    required int endLength,
    required TextStyle strongStyle,
    required TextStyle lightStyle,
  }) {
    final characters = code.characters;
    final beforeEnd = math.max(characters.length - endLength, 0);
    final prefixCharacters = (prefix ?? '').characters;
    final prefixEnd = characters.startsWith(prefixCharacters)
        ? math.min(prefixCharacters.length, beforeEnd)
        : 0;
    final startEnd = math.min(prefixEnd + startLength, beforeEnd);
    return AddressTextCut._(
      characters,
      prefixEnd: prefixEnd,
      startEnd: startEnd,
      beforeEnd: beforeEnd,
      most: switch (layout) {
        StratumAddressTextLayout.short => startEnd,
        StratumAddressTextLayout.full => beforeEnd,
      },
      isMarked: Bidi.hasAnyRtl(code),
      strongStyle: strongStyle,
      lightStyle: lightStyle,
    );
  }

  const new _(
    this._characters, {
    required this._prefixEnd,
    required this._startEnd,
    required this._beforeEnd,
    required this.most,
    required this.isMarked,
    required this._strongStyle,
    required this._lightStyle,
  });

  final Characters _characters;
  final int _prefixEnd;
  final int _startEnd;

  /// How many characters stand before the end.
  final int _beforeEnd;

  /// The characters before the end that may be cut.
  final int most;

  /// Whether the drawn text holds marks that are not in the code, which keep
  /// parts with right-to-left letters or digits from trading places.
  final bool isMarked;

  final TextStyle _strongStyle;
  final TextStyle _lightStyle;

  /// Whether the text at [most] already leaves some of the code out.
  bool get isAlwaysCut => most < _beforeEnd;

  /// The whole code with the marks that [spanOf] draws.
  String get wholeText => spanOf(_beforeEnd).toPlainText();

  /// The code with [kept] of the characters before its end.
  TextSpan spanOf(int kept) {
    String run(int from, int to) =>
        '${_characters.getRange(from, math.max(from, math.min(to, kept)))}';
    final prefix = run(0, _prefixEnd);
    final start = run(_prefixEnd, _startEnd);
    final middle = run(_startEnd, _beforeEnd);
    final end = '${_characters.skip(_beforeEnd)}';
    final rest = kept < _beforeEnd ? '$middle$_ellipsis' : middle;
    TextSpan part(String text, [TextStyle? style]) => TextSpan(
      text: isMarked ? '$text$_leftToRightMark' : text,
      style: style,
    );
    return TextSpan(
      style: _strongStyle,
      children: [
        if (prefix.isNotEmpty) part(prefix, _lightStyle),
        if (start.isNotEmpty) part(start),
        if (rest.isNotEmpty) part(rest, _lightStyle),
        part(end),
      ],
    );
  }
}
