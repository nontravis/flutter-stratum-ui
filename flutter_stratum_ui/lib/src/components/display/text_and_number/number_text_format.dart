import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

const String _minusSign = '\u2212';
const String _plusSign = '+';
const String _percentSign = '%';
const String _fallbackLocale = 'en';
const int _compactDecimals = 1;
const int _digitCount = 10;

/// Only a short unit puts letters in a number; some languages put it first.
final RegExp _letter = RegExp(r'\p{L}', unicode: true);

/// The mark before a number that is about right.
@internal
const String numberTextAbout = '~';

/// Takes no width and draws nothing.
@internal
const String numberTextLeftToRightMark = '\u200E';

/// Start and end a text that runs left to right whatever stands around it;
/// both take no width and draw nothing.
@internal
const String numberTextLeftToRightIsolate = '\u2066';

@internal
const String numberTextPopIsolate = '\u2069';

/// The characters above, which keep a number in place and are not seen.
@internal
final RegExp numberTextMarks = RegExp('[\u200E\u2066\u2069]');

@internal
const String numberTextRangeDash = ' - ';

/// What a missing number shows.
@internal
const String numberTextMissing = '--';

/// The dots of a hidden number, as many for every value.
@internal
const NumberTextParts numberTextHiddenParts = NumberTextParts(
  sign: '',
  number: '\u2022\u2022\u2022\u2022',
  decimal: '',
  compactUnit: '',
  direction: 0,
  isZero: false,
);

/// One number cut into the parts a widget draws.
@internal
class NumberTextParts {
  const new({
    required this.sign,
    required this.number,
    required this.decimal,
    required this.compactUnit,
    required this.direction,
    required this.isZero,
  });

  /// U+2212, a plus, or empty.
  final String sign;

  final String number;

  /// The decimal mark and the decimals, such as ".00", or empty.
  final String decimal;

  /// The locale's short unit after the digits, such as "K", or empty.
  ///
  /// A unit the locale puts before them, such as Swahili "elfu", stays in
  /// [number].
  final String compactUnit;

  /// -1, 0, or 1, after rounding.
  ///
  /// 0 for a written number with no sign too, which [isZero] tells apart.
  final int direction;

  /// Whether the number shows as zero.
  final bool isZero;
}

/// The words around a number, each the app's own when given, else built in.
@internal
class NumberTextWords {
  const new({
    required this.minus,
    required this.plus,
    required this.up,
    required this.down,
    required this.about,
    required this.percent,
    required this.range,
    required this.noData,
  });

  final String minus;
  final String plus;
  final String up;
  final String down;
  final String about;
  final String percent;

  /// The word between the two ends of a range.
  final String range;

  final String noData;
}

/// The text a number shows and the text a screen reader hears.
@internal
class NumberTextPhrase {
  const new({required this.shown, required this.read});

  final String shown;
  final String read;
}

/// Writes [value] in [locale]'s digits and marks.
///
/// Null for a value that is null, NaN, or infinite. [decimals] does not count
/// for a compact number, which has at most one.
@internal
NumberTextParts? numberTextPartsOf(
  num? value, {
  required Locale locale,
  int decimals = 2,
  StratumNumberSignDisplay signDisplay = StratumNumberSignDisplay.negativeOnly,
  bool isCompact = false,
}) {
  if (value == null || !value.isFinite) return null;
  final tag = _numberTagOf(locale);
  final format = isCompact
      ? (NumberFormat.compact(locale: tag)
          ..maximumFractionDigits = _compactDecimals)
      : NumberFormat.decimalPatternDigits(locale: tag, decimalDigits: decimals);
  // The locale's own minus may be a hyphen or carry a direction mark.
  final text = format.format(value.abs());
  final direction = text == format.format(0) ? 0 : value.sign.toInt();

  final symbols = format.symbols;
  final unitStart = _endOfDigits(text, symbols.ZERO_DIGIT);
  final numeral = text.substring(0, unitStart);
  final mark = numeral.lastIndexOf(symbols.DECIMAL_SEP);
  final decimalStart = mark < 0 ? unitStart : mark;
  return NumberTextParts(
    sign: _signFor(direction, signDisplay),
    number: numeral.substring(0, decimalStart),
    decimal: numeral.substring(decimalStart),
    compactUnit: text.substring(unitStart),
    direction: direction,
    isZero: direction == 0,
  );
}

/// The parts of a number the app wrote, or null for a null [number].
///
/// Its direction is 0 when every digit is a zero, in [locale]'s digits or in
/// 0 to 9, else that of [sign].
@internal
NumberTextParts? writtenNumberTextParts({
  required String? number,
  required Locale locale,
  String? decimal,
  StratumNumberSign? sign,
}) {
  if (number == null) return null;
  final decimalText = decimal ?? '';
  final (signText, signDirection) = switch (sign) {
    StratumNumberSign.minus => (_minusSign, -1),
    StratumNumberSign.plus => (_plusSign, 1),
    null => ('', 0),
  };
  final isZero = _isWrittenZero('$number$decimalText', locale);
  return NumberTextParts(
    sign: signText,
    number: number,
    decimal: decimalText,
    compactUnit: '',
    direction: isZero ? 0 : signDirection,
    isZero: isZero,
  );
}

@internal
NumberTextWords numberTextWordsOf(
  Locale locale, {
  String? minus,
  String? plus,
  String? up,
  String? down,
  String? about,
  String? percent,
  String? range,
  String? noData,
}) {
  final labels = builtInLabelsFor(locale);
  return NumberTextWords(
    minus: minus ?? labels.numberMinusLabel,
    plus: plus ?? labels.numberPlusLabel,
    up: up ?? labels.numberUpLabel,
    down: down ?? labels.numberDownLabel,
    about: about ?? labels.numberAboutLabel,
    percent: percent ?? labels.numberPercentLabel,
    range: range ?? labels.numberRangeLabel,
    noData: noData ?? labels.noDataLabel,
  );
}

/// Joins the parts into the text shown and the text read.
///
/// - [to]: the end of a range; null with [isRange] is a missing end.
/// - [fullFrom], [fullTo]: what a compact number reads; null, or one that
///   rounds to zero when the number shown does not, reads as shown.
/// - [readsTrend]: reads up and down in place of plus and minus.
@internal
NumberTextPhrase numberTextOf({
  required NumberTextParts? from,
  required NumberTextWords words,
  NumberTextParts? to,
  bool isRange = false,
  NumberTextParts? fullFrom,
  NumberTextParts? fullTo,
  bool isApproximate = false,
  bool readsTrend = false,
  String? prefix,
  String? suffix,
  bool showSuffixSpace = false,
  String? unitLabel,
}) {
  if (from == null || (isRange && to == null)) {
    return NumberTextPhrase(shown: numberTextMissing, read: words.noData);
  }

  List<String> readEnd(NumberTextParts parts, NumberTextParts? full) {
    final showsMoreThanFull = parts.direction != 0 && full?.direction == 0;
    final read = showsMoreThanFull ? parts : full ?? parts;
    return [
      _directionWord(parts, read, words, readsTrend: readsTrend),
      _digitsOf(read),
    ];
  }

  final unit = suffix ?? prefix ?? '';
  return NumberTextPhrase(
    shown: _joinInReadingOrder(
      _shownPieces(
        from,
        to,
        isApproximate: isApproximate,
        prefix: prefix,
        suffix: suffix,
        showSuffixSpace: showSuffixSpace,
      ),
    ),
    read: [
      if (isApproximate) words.about,
      ...readEnd(from, fullFrom),
      if (to != null) ...[words.range, ...readEnd(to, fullTo)],
      unitLabel ?? (unit == _percentSign ? words.percent : unit),
    ].where((word) => word.isNotEmpty).join(' '),
  );
}

/// The full text of compact ends for their tooltip, or null when no end has a
/// unit such as "K" or dropped a decimal other than 0.
///
/// An end that shows more than its full form keeps what it shows. Text with
/// right-to-left letters or digits is marked to keep its parts in order.
@internal
String? numberTextFullShownOf({
  required NumberTextParts from,
  required NumberTextParts fullFrom,
  required Locale locale,
  NumberTextParts? to,
  NumberTextParts? fullTo,
  bool isApproximate = false,
  String? prefix,
  String? suffix,
  bool showSuffixSpace = false,
}) {
  final symbols = NumberFormat.decimalPattern(_numberTagOf(locale)).symbols;
  int decimalCountOf(NumberTextParts parts) => parts.decimal
      .replaceFirst(symbols.DECIMAL_SEP, '')
      .replaceFirst(RegExp('${symbols.ZERO_DIGIT}+\$'), '')
      .length;
  bool hasDropped(NumberTextParts shown, NumberTextParts full) =>
      _letter.hasMatch(_digitsOf(shown)) ||
      decimalCountOf(full) > decimalCountOf(shown);

  final isCut =
      hasDropped(from, fullFrom) ||
      (to != null && fullTo != null && hasDropped(to, fullTo));
  if (!isCut) return null;
  NumberTextParts written(NumberTextParts shown, NumberTextParts full) =>
      shown.direction != 0 && full.direction == 0 ? shown : full;
  return _joinInReadingOrder(
    _shownPieces(
      written(from, fullFrom),
      to == null || fullTo == null ? null : written(to, fullTo),
      isApproximate: isApproximate,
      prefix: prefix,
      suffix: suffix,
      showSuffixSpace: showSuffixSpace,
    ),
  );
}

/// Joins [pieces], marked when one holds right-to-left letters or digits, so
/// they keep their order.
String _joinInReadingOrder(List<String> pieces) {
  final text = pieces.join();
  return Bidi.hasAnyRtl(text) ? pieces.join(numberTextLeftToRightMark) : text;
}

/// The pieces of the text shown, in reading order.
List<String> _shownPieces(
  NumberTextParts from,
  NumberTextParts? to, {
  required bool isApproximate,
  required String? prefix,
  required String? suffix,
  required bool showSuffixSpace,
}) {
  List<String> piecesOf(NumberTextParts parts) => [
    parts.sign,
    ?prefix,
    parts.number,
    parts.decimal,
    parts.compactUnit,
    if (suffix != null && showSuffixSpace) ' ',
    ?suffix,
  ];
  return [
    if (isApproximate) numberTextAbout,
    ...piecesOf(from),
    if (to != null) ...[numberTextRangeDash, ...piecesOf(to)],
  ].where((piece) => piece.isNotEmpty).toList();
}

/// The number-data tag of [locale]: its own, else its language's, else
/// English.
String _numberTagOf(Locale locale) => Intl.verifiedLocale(
  locale.toLanguageTag(),
  NumberFormat.localeExists,
  onFailure: (_) => _fallbackLocale,
)!;

String _signFor(int direction, StratumNumberSignDisplay display) =>
    switch ((direction, display)) {
      (_, StratumNumberSignDisplay.never) => '',
      (< 0, _) => _minusSign,
      (> 0, StratumNumberSignDisplay.always) => _plusSign,
      _ => '',
    };

/// The direction follows the number shown, as its arrow does; a sign follows
/// the number read.
String _directionWord(
  NumberTextParts shown,
  NumberTextParts read,
  NumberTextWords words, {
  required bool readsTrend,
}) {
  if (readsTrend && shown.direction != 0) {
    return shown.direction < 0 ? words.down : words.up;
  }
  return switch (read.sign) {
    _minusSign => words.minus,
    _plusSign => words.plus,
    _ => '',
  };
}

String _digitsOf(NumberTextParts parts) =>
    '${parts.number}${parts.decimal}${parts.compactUnit}';

/// The index just past the last digit of [text].
int _endOfDigits(String text, String zeroDigit) {
  final units = text.codeUnits;
  return units.lastIndexWhere((unit) => _digitOf(unit, zeroDigit) != null) + 1;
}

bool _isWrittenZero(String text, Locale locale) {
  final zeroDigit = NumberFormat.decimalPattern(_numberTagOf(locale))
      .symbols
      .ZERO_DIGIT;
  final digits = [
    for (final unit in text.codeUnits) ?_digitOf(unit, zeroDigit),
  ];
  // Digits of another script are unknown, not zero.
  return digits.isNotEmpty && digits.every((digit) => digit == 0);
}

/// The value of [unit] in the digits that start at [zeroDigit] or in 0 to 9,
/// or null when it is no digit.
int? _digitOf(int unit, String zeroDigit) {
  for (final zero in [zeroDigit.codeUnitAt(0), '0'.codeUnitAt(0)]) {
    final digit = unit - zero;
    if (digit >= 0 && digit < _digitCount) return digit;
  }
  return null;
}
