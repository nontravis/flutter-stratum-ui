import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_test/flutter_test.dart';

const _en = Locale('en');
const _th = Locale('th');
const _minus = '\u2212';

void _expectParts(
  NumberTextParts? parts, {
  required String number,
  String sign = '',
  String decimal = '',
  String compactUnit = '',
  int? direction,
  String? reason,
}) {
  expect(parts, isNotNull, reason: reason);
  expect(parts!.sign, sign, reason: reason);
  expect(parts.number, number, reason: reason);
  expect(parts.decimal, decimal, reason: reason);
  expect(parts.compactUnit, compactUnit, reason: reason);
  if (direction != null) expect(parts.direction, direction, reason: reason);
}

NumberTextPhrase _phrase(
  num? value, {
  Locale locale = _en,
  int decimals = 2,
  StratumNumberSignDisplay signDisplay = StratumNumberSignDisplay.negativeOnly,
  bool isCompact = false,
  bool isApproximate = false,
  bool readsTrend = false,
  NumberTextWords? words,
  String? prefix,
  String? suffix,
  bool showSuffixSpace = false,
  String? unitLabel,
}) => numberTextOf(
  from: numberTextPartsOf(
    value,
    locale: locale,
    decimals: decimals,
    signDisplay: signDisplay,
    isCompact: isCompact,
  ),
  fullFrom: isCompact
      ? numberTextPartsOf(
          value,
          locale: locale,
          decimals: decimals,
          signDisplay: signDisplay,
        )
      : null,
  words: words ?? numberTextWordsOf(locale),
  isApproximate: isApproximate,
  readsTrend: readsTrend,
  prefix: prefix,
  suffix: suffix,
  showSuffixSpace: showSuffixSpace,
  unitLabel: unitLabel,
);

NumberTextPhrase _range(
  num? from,
  num? to, {
  Locale locale = _en,
  bool isCompact = false,
  NumberTextWords? words,
  String? prefix = '฿',
  String? unitLabel,
}) {
  NumberTextParts? parts(num? value, {bool isCompact = false}) =>
      numberTextPartsOf(
        value,
        locale: locale,
        decimals: 0,
        isCompact: isCompact,
      );
  return numberTextOf(
    from: parts(from, isCompact: isCompact),
    to: parts(to, isCompact: isCompact),
    isRange: true,
    fullFrom: isCompact ? parts(from) : null,
    fullTo: isCompact ? parts(to) : null,
    words: words ?? numberTextWordsOf(locale),
    prefix: prefix,
    unitLabel: unitLabel,
  );
}

void main() {
  test("a value takes the locale's marks and two decimals", () {
    _expectParts(
      numberTextPartsOf(1234.5, locale: _en),
      number: '1,234',
      decimal: '.50',
      direction: 1,
    );
    _expectParts(
      numberTextPartsOf(1234.5, locale: const Locale('de')),
      number: '1.234',
      decimal: ',50',
    );
    _expectParts(
      numberTextPartsOf(1234, locale: const Locale('de'), decimals: 0),
      number: '1.234',
    );
  });

  test('a number below zero takes the minus sign in every locale', () {
    final directionMarks = RegExp('[-\u2212\u200e\u200f\u061c]');
    for (final language in ['en', 'th', 'ar', 'fa']) {
      final parts = numberTextPartsOf(-85.5, locale: Locale(language))!;
      expect(parts.sign, _minus, reason: language);
      expect(parts.number, isNot(contains(directionMarks)), reason: language);
      expect(parts.direction, -1, reason: language);
    }
  });

  test('a plus shows only when asked', () {
    expect(numberTextPartsOf(5, locale: _en)!.sign, isEmpty);
    expect(
      numberTextPartsOf(
        5,
        locale: _en,
        signDisplay: StratumNumberSignDisplay.always,
      )!.sign,
      '+',
    );
  });

  test('never drops both signs and keeps the direction', () {
    for (final (value, direction) in [(5, 1), (-5, -1)]) {
      _expectParts(
        numberTextPartsOf(
          value,
          locale: _en,
          signDisplay: StratumNumberSignDisplay.never,
        ),
        number: '5',
        decimal: '.00',
        direction: direction,
      );
    }
  });

  test('a number that rounds to zero has no sign and no direction', () {
    for (final signDisplay in [
      StratumNumberSignDisplay.negativeOnly,
      StratumNumberSignDisplay.always,
    ]) {
      _expectParts(
        numberTextPartsOf(-0.001, locale: _en, signDisplay: signDisplay),
        number: '0',
        decimal: '.00',
        direction: 0,
        reason: signDisplay.name,
      );
      _expectParts(
        numberTextPartsOf(
          -0.04,
          locale: _en,
          signDisplay: signDisplay,
          isCompact: true,
        ),
        number: '0',
        direction: 0,
        reason: 'compact ${signDisplay.name}',
      );
    }
  });

  test('null, NaN, and infinity give no parts', () {
    for (final value in [
      null,
      double.nan,
      double.infinity,
      double.negativeInfinity,
    ]) {
      expect(numberTextPartsOf(value, locale: _en), isNull, reason: '$value');
    }
  });

  test('compact keeps at most one decimal and splits off its unit', () {
    for (final locale in [_en, _th]) {
      for (final (value, number, decimal, unit) in [
        (950, '950', '', ''),
        (1234, '1', '.2', 'K'),
        (999950, '1', '', 'M'),
        (1000000, '1', '', 'M'),
        (1.5e9, '1', '.5', 'B'),
      ]) {
        _expectParts(
          numberTextPartsOf(value, locale: locale, isCompact: true),
          number: number,
          decimal: decimal,
          compactUnit: unit,
          reason: '$value in $locale',
        );
      }
    }
  });

  test('a unit the locale puts before the digits stays in the number', () {
    _expectParts(
      numberTextPartsOf(1000, locale: const Locale('sw'), isCompact: true),
      number: 'elfu\u00a01',
    );
  });

  test('rounding goes half away from zero on the true value', () {
    expect(numberTextPartsOf(0.125, locale: _en)!.decimal, '.13');
    expect(numberTextPartsOf(-0.125, locale: _en)!.decimal, '.13');
    _expectParts(
      numberTextPartsOf(1.005, locale: _en),
      number: '1',
      decimal: '.00',
    );
  });

  test('a locale with its own digits keeps them', () {
    const persian = Locale('fa');
    _expectParts(
      numberTextPartsOf(1234.5, locale: persian),
      number: '۱٬۲۳۴',
      decimal: '٫۵۰',
    );
    final compact = numberTextPartsOf(1234, locale: persian, isCompact: true)!;
    expect(compact.number, '۱');
    expect(compact.decimal, '٫۲');
    expect(compact.compactUnit, isNotEmpty);
  });

  test('a locale the number data lacks reads English', () {
    const unknown = Locale('xx');
    _expectParts(
      numberTextPartsOf(1234.5, locale: unknown),
      number: '1,234',
      decimal: '.50',
    );
    _expectParts(
      writtenNumberTextParts(
        number: '10',
        locale: unknown,
        sign: StratumNumberSign.plus,
      ),
      sign: '+',
      number: '10',
      direction: 1,
    );
  });

  group('the text shown and read', () {
    final cases = <(String, NumberTextPhrase Function(), String, String)>[
      (
        'a minus, en',
        () => _phrase(-12500, prefix: '฿', unitLabel: 'baht'),
        '$_minus฿12,500.00',
        'Minus 12,500.00 baht',
      ),
      (
        'a minus, th',
        () => _phrase(-12500, locale: _th, prefix: '฿', unitLabel: 'บาท'),
        '$_minus฿12,500.00',
        'ลบ 12,500.00 บาท',
      ),
      for (final (locale, read) in [
        (_en, 'Up 1.25 percent'),
        (_th, 'เพิ่มขึ้น 1.25 เปอร์เซ็นต์'),
      ])
        (
          'a trend with a plus, $locale',
          () => _phrase(
            1.25,
            locale: locale,
            suffix: '%',
            signDisplay: StratumNumberSignDisplay.always,
            readsTrend: true,
          ),
          '+1.25%',
          read,
        ),
      (
        'a trend down, th',
        () => _phrase(-1.25, locale: _th, suffix: '%', readsTrend: true),
        '${_minus}1.25%',
        'ลดลง 1.25 เปอร์เซ็นต์',
      ),
      (
        'a trend at zero',
        () => _phrase(0, suffix: '%', readsTrend: true),
        '0.00%',
        '0.00 percent',
      ),
      (
        'a plus, th',
        () => _phrase(
          5,
          locale: _th,
          signDisplay: StratumNumberSignDisplay.always,
        ),
        '+5.00',
        'บวก 5.00',
      ),
      (
        'compact, en',
        () => _phrase(1234, isCompact: true, prefix: '฿', unitLabel: 'baht'),
        '฿1.2K',
        '1,234.00 baht',
      ),
      (
        'compact, th',
        () => _phrase(
          1234,
          locale: _th,
          isCompact: true,
          prefix: '฿',
          unitLabel: 'บาท',
        ),
        '฿1.2K',
        '1,234.00 บาท',
      ),
      (
        "compact before the app's own suffix",
        () => _phrase(
          1234,
          isCompact: true,
          suffix: 'BTC',
          showSuffixSpace: true,
        ),
        '1.2K BTC',
        '1,234.00 BTC',
      ),
      (
        'a compact number that shows zero has no arrow to read',
        () => _phrase(-0.04, isCompact: true, readsTrend: true),
        '0',
        'Minus 0.04',
      ),
      for (final readsTrend in [false, true])
        (
          'a compact number whose full form rounds to zero reads as shown, '
              'trend $readsTrend',
          () => _phrase(
            -0.4,
            isCompact: true,
            decimals: 0,
            readsTrend: readsTrend,
          ),
          '${_minus}0.4',
          readsTrend ? 'Down 0.4' : 'Minus 0.4',
        ),
      (
        'a compact range with an end whose full form rounds to zero',
        () => _range(-0.4, 5678, isCompact: true, unitLabel: 'baht'),
        '$_minus฿0.4 - ฿5.7K',
        'Minus 0.4 to 5,678 baht',
      ),
      (
        'about, en',
        () => _phrase(
          10000,
          decimals: 0,
          isApproximate: true,
          prefix: '฿',
          unitLabel: 'baht',
        ),
        '~฿10,000',
        'About 10,000 baht',
      ),
      (
        'about, th',
        () => _phrase(
          10000,
          locale: _th,
          decimals: 0,
          isApproximate: true,
          prefix: '฿',
          unitLabel: 'บาท',
        ),
        '~฿10,000',
        'ประมาณ 10,000 บาท',
      ),
      (
        'about with a minus',
        () => _phrase(-12, isApproximate: true, prefix: '฿', unitLabel: 'baht'),
        '~$_minus฿12.00',
        'About Minus 12.00 baht',
      ),
      (
        'a range, en',
        () => _range(10000, 20000, unitLabel: 'baht'),
        '฿10,000 - ฿20,000',
        '10,000 to 20,000 baht',
      ),
      (
        'a range, th',
        () => _range(10000, 20000, locale: _th, unitLabel: 'บาท'),
        '฿10,000 - ฿20,000',
        '10,000 ถึง 20,000 บาท',
      ),
      (
        'a compact range',
        () => _range(1234, 5678, isCompact: true, unitLabel: 'baht'),
        '฿1.2K - ฿5.7K',
        '1,234 to 5,678 baht',
      ),
      for (final locale in [_en, _th])
        (
          'a suffix with no unit name, $locale',
          () => _phrase(
            1.234,
            locale: locale,
            decimals: 3,
            suffix: 'BTC',
            showSuffixSpace: true,
          ),
          '1.234 BTC',
          '1.234 BTC',
        ),
      (
        'a prefix with neither a unit name nor a suffix',
        () => _phrase(12500, prefix: '฿'),
        '฿12,500.00',
        '12,500.00 ฿',
      ),
      (
        'right-to-left letters, marked to keep the parts in order',
        () => _phrase(12, prefix: 'د.إ', unitLabel: 'dirham'),
        'د.إ\u200E12\u200E.00',
        '12.00 dirham',
      ),
      ('missing, en', () => _phrase(null, prefix: '฿'), '--', 'No data'),
      (
        'missing, th',
        () => _phrase(null, locale: _th, prefix: '฿'),
        '--',
        'ไม่มีข้อมูล',
      ),
      ('a range with no start', () => _range(null, 20000), '--', 'No data'),
      ('a range with no end', () => _range(10000, null), '--', 'No data'),
    ];

    for (final (name, phrase, shown, read) in cases) {
      test(name, () {
        expect(phrase().shown, shown);
        expect(phrase().read, read);
      });
    }
  });

  group("an app's own word takes the place of", () {
    const always = StratumNumberSignDisplay.always;
    final cases = <String, (NumberTextPhrase Function(), String)>{
      'minus': (
        () => _phrase(-1, words: numberTextWordsOf(_en, minus: 'Own')),
        'Own 1.00',
      ),
      'plus': (
        () => _phrase(
          1,
          signDisplay: always,
          words: numberTextWordsOf(_en, plus: 'Own'),
        ),
        'Own 1.00',
      ),
      'up': (
        () => _phrase(
          1,
          readsTrend: true,
          words: numberTextWordsOf(_en, up: 'Own'),
        ),
        'Own 1.00',
      ),
      'down': (
        () => _phrase(
          -1,
          readsTrend: true,
          words: numberTextWordsOf(_en, down: 'Own'),
        ),
        'Own 1.00',
      ),
      'about': (
        () => _phrase(
          1,
          isApproximate: true,
          words: numberTextWordsOf(_en, about: 'Own'),
        ),
        'Own 1.00',
      ),
      'percent': (
        () => _phrase(
          1,
          suffix: '%',
          words: numberTextWordsOf(_en, percent: 'Own'),
        ),
        '1.00 Own',
      ),
      'range': (
        () => _range(
          1,
          2,
          prefix: null,
          words: numberTextWordsOf(_en, range: 'Own'),
        ),
        '1 Own 2',
      ),
      'no data': (
        () => _phrase(null, words: numberTextWordsOf(_en, noData: 'Own')),
        'Own',
      ),
    };

    for (final MapEntry(key: word, value: (phrase, read)) in cases.entries) {
      test(word, () => expect(phrase().read, read));
    }
  });

  test('written parts show as given, and written zeros have no direction', () {
    NumberTextParts? written(
      String? number, {
      Locale locale = _en,
      String? decimal,
      StratumNumberSign? sign = StratumNumberSign.minus,
    }) => writtenNumberTextParts(
      number: number,
      locale: locale,
      decimal: decimal,
      sign: sign,
    );

    _expectParts(
      written('0', decimal: '.00'),
      sign: _minus,
      number: '0',
      decimal: '.00',
      direction: 0,
    );
    _expectParts(
      written('۰', decimal: '٫۰۰', locale: const Locale('fa')),
      sign: _minus,
      number: '۰',
      decimal: '٫۰۰',
      direction: 0,
    );
    _expectParts(
      written('10', decimal: '.00'),
      sign: _minus,
      number: '10',
      decimal: '.00',
      direction: -1,
    );
    _expectParts(written('10', sign: null), number: '10', direction: 0);
    expect(written(null), isNull);
  });
}
