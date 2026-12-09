@TestOn('vm')
library;

import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_bank_logos.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_rectangle_flags.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

void main() {
  group('a flag found by its country code', () {
    test('returns the flag of the code in either letter case', () {
      expect(StratumCircleFlags.byCode('TH'), StratumCircleFlags.thailand);
      expect(StratumCircleFlags.byCode('th'), StratumCircleFlags.thailand);
      expect(StratumCircleFlags.byCode('Th'), StratumCircleFlags.thailand);
      expect(
        StratumRectangleFlags.byCode('th'),
        StratumRectangleFlags.thailand,
      );
    });

    test('returns every flag a set lists that holds a code', () {
      final sets = {
        StratumCircleFlags.byCode: StratumCircleFlags.all,
        StratumRectangleFlags.byCode: StratumRectangleFlags.all,
      };
      for (final MapEntry(key: lookup, value: all) in sets.entries) {
        for (final flag in all.where((flag) => flag.code != null)) {
          expect(lookup(flag.code!), flag, reason: flag.name);
          expect(lookup(flag.code!.toLowerCase()), flag, reason: flag.name);
        }
      }
    });

    test('returns the europe and england flags of their composite codes', () {
      expect(StratumRectangleFlags.byCode('EU'), StratumRectangleFlags.europe);
      expect(
        StratumRectangleFlags.byCode('GB-ENG'),
        StratumRectangleFlags.england,
      );
      expect(StratumCircleFlags.byCode('eu'), StratumCircleFlags.europe);
    });

    test('names no code for the earth flag, which only its name places', () {
      expect(StratumCircleFlags.earth.code, isNull);
      expect(StratumRectangleFlags.earth.code, isNull);
      expect(StratumCircleFlags.byCode('earth'), isNull);
      expect(StratumRectangleFlags.byCode('EARTH'), isNull);
      expect(StratumRectangleFlags.all, contains(StratumRectangleFlags.earth));
    });

    test('returns nothing for a code that names no flag', () {
      expect(StratumCircleFlags.byCode('ZZ'), isNull);
      expect(StratumRectangleFlags.byCode('ZZ'), isNull);
      expect(StratumCircleFlags.byCode(''), isNull);
    });

    test(
      'returns nothing for a code whose letters only fold outside ASCII',
      () {
        expect(StratumCircleFlags.byCode('ß'), isNull);
        expect(StratumCircleFlags.byCode('ıd'), isNull);
        expect(StratumRectangleFlags.byCode('ıd'), isNull);
      },
    );

    test('returns nothing, never a throw, for a code with whitespace', () {
      expect(StratumCircleFlags.byCode(' th'), isNull);
      expect(StratumCircleFlags.byCode('th '), isNull);
      expect(StratumRectangleFlags.byCode(' TH '), isNull);
    });
  });

  group('a bank logo found by its bank code', () {
    test('returns the logo of the three-digit code', () {
      expect(StratumBankLogos.byCode('004'), StratumBankLogos.kbank);
    });

    test('returns every listed bank by its own code', () {
      for (final bank in StratumBankLogos.all) {
        expect(StratumBankLogos.byCode(bank.code!), bank, reason: bank.name);
      }
    });

    test('returns nothing for a code that names no bank', () {
      expect(StratumBankLogos.byCode('999'), isNull);
      expect(StratumBankLogos.byCode(''), isNull);
      expect(StratumBankLogos.byCode('none'), isNull);
    });

    test('returns nothing for a code without its leading zeros', () {
      expect(StratumBankLogos.byCode('4'), isNull);
      expect(StratumBankLogos.byCode('04'), isNull);
      expect(StratumBankLogos.byCode(' 004'), isNull);
    });
  });

  group('a whole set listed for a picker', () {
    test('holds the same 252 flags in both shapes', () {
      expect(StratumCircleFlags.all, hasLength(252));
      expect(StratumRectangleFlags.all, hasLength(252));
      expect(
        StratumCircleFlags.all.map((flag) => flag.name).toSet(),
        StratumRectangleFlags.all.map((flag) => flag.name).toSet(),
      );
    });

    test('lists no flag twice', () {
      expect(
        StratumCircleFlags.all.map((flag) => flag.name).toSet(),
        hasLength(StratumCircleFlags.all.length),
      );
    });

    test('leaves the none tile out of the bank set', () {
      expect(StratumBankLogos.all, hasLength(30));
      expect(StratumBankLogos.all, isNot(contains(StratumBankLogos.none)));
      expect(StratumBankLogos.all, contains(StratumBankLogos.kbank));
    });

    test('lists each bank with its Thai name under a Thai locale', () {
      for (final bank in StratumBankLogos.all) {
        expect(bank.displayName(const Locale('th')), bank.thaiName);
      }
    });
  });

  group('the display name picked by the locale', () {
    const thailand = StratumCircleFlags.thailand;

    test('reads the Thai name under a Thai locale', () {
      expect(thailand.displayName(const Locale('th')), 'ไทย');
      expect(thailand.displayName(const Locale('th', 'TH')), 'ไทย');
    });

    test('reads the Thai name under a Thai locale with a script subtag', () {
      expect(
        thailand.displayName(
          const Locale.fromSubtags(
            languageCode: 'th',
            scriptCode: 'Thai',
            countryCode: 'TH',
          ),
        ),
        'ไทย',
      );
    });

    test('reads the Thai name under a Thai locale in any letter case', () {
      expect(thailand.displayName(const Locale('TH')), 'ไทย');
      expect(thailand.displayName(const Locale('Th', 'TH')), 'ไทย');
    });

    test('reads the English name under the English locale', () {
      expect(thailand.displayName(const Locale('en')), 'Thailand');
      expect(thailand.displayName(const Locale('en', 'US')), 'Thailand');
    });

    test('reads the English name under a locale that is neither', () {
      expect(thailand.displayName(const Locale('fr')), 'Thailand');
      expect(thailand.displayName(const Locale('ja', 'JP')), 'Thailand');
    });
  });
}
