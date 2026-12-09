import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_bank_logos.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_rectangle_flags.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/display/artwork_catalog.g.dart';
import 'package:stratum_ui_widgetbook/display/artwork_catalog_entry.dart';
import 'package:stratum_ui_widgetbook/display/flags_filter.dart';

const _thailand = FlagCatalogEntry(
  dartName: 'thailand',
  code: 'TH',
  circle: StratumCircleFlags.thailand,
  rectangle: StratumRectangleFlags.thailand,
);
const _bualuang = BankLogoCatalogEntry(
  dartName: 'bualuang',
  code: '002',
  logo: StratumBankLogos.bualuang,
);
const _earth = FlagCatalogEntry(
  dartName: 'earth',
  code: null,
  circle: StratumCircleFlags.earth,
  rectangle: StratumRectangleFlags.earth,
);
const _japan = FlagCatalogEntry(
  dartName: 'japan',
  code: 'JP',
  circle: StratumCircleFlags.japan,
  rectangle: StratumRectangleFlags.japan,
);
const _all = <ArtworkCatalogEntry>[_thailand, _bualuang, _earth, _japan];

void main() {
  test('no filter text keeps every entry', () {
    expect(filterArtwork(_all, ''), _all);
    expect(filterArtwork(_all, '  '), _all);
  });

  test('no filter text lists all 252 flags', () {
    expect(filterArtwork(flagCatalog, ''), hasLength(252));
  });

  test('no filter text lists all 31 bank tiles, the none tile included', () {
    final banks = filterArtwork(bankLogoCatalog, '');

    expect(banks, hasLength(31));
    expect(banks.any((entry) => entry.dartName == 'none'), isTrue);
  });

  test('a bank code keeps no tile on the country flags page', () {
    expect(filterArtwork(flagCatalog, '002'), isEmpty);
  });

  test('an English name keeps the tile, whatever the case', () {
    expect(filterArtwork(_all, 'THAIL'), [_thailand]);
    expect(filterArtwork(_all, 'bangkok bank'), [_bualuang]);
  });

  test('a Thai name keeps the tile whatever the locale', () {
    expect(filterArtwork(_all, 'ไทย'), [_thailand]);
    expect(filterArtwork(_all, 'กรุงเทพ'), [_bualuang]);
  });

  test('a code keeps the tile, whatever the case', () {
    expect(filterArtwork(_all, 'jp'), [_japan]);
    expect(filterArtwork(_all, '002'), [_bualuang]);
  });

  test('a code-less tile matches by name alone', () {
    expect(filterArtwork(_all, 'earth'), [_earth]);
  });

  test('a miss lists no tile', () {
    expect(filterArtwork(_all, 'zzzz-no-flag'), isEmpty);
  });
}
