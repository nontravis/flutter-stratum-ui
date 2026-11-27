import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/display/icons_catalog_entry.dart';
import 'package:stratum_ui_widgetbook/display/icons_filter.dart';

const _bell = IconsCatalogEntry(
  kebabName: 'bell-ringing',
  dartName: 'bellRinging',
  keywords: ['Alarm', 'notifications'],
  regular: IconData(1),
  light: IconData(2),
  fill: IconData(3),
);
const _book = IconsCatalogEntry(
  kebabName: 'address-book',
  dartName: 'addressBook',
  keywords: ['contacts', 'communication'],
  regular: IconData(4),
  light: IconData(5),
  fill: IconData(6),
);
const _all = [_bell, _book];

void main() {
  test('a name hit keeps the set, whatever the case', () {
    expect(filterIcons(_all, 'BELL'), [_bell]);
    expect(filterIcons(_all, 'address-book'), [_book]);
    expect(filterIcons(_all, 'addressBook'), [_book]);
  });

  test('a keyword hit keeps the set, whatever the case', () {
    expect(filterIcons(_all, 'ALARM'), [_bell]);
    expect(filterIcons(_all, 'commun'), [_book]);
  });

  test('no filter text lists every set', () {
    expect(filterIcons(_all, ''), _all);
    expect(filterIcons(_all, '  '), _all);
  });

  test('a miss lists no set', () {
    expect(filterIcons(_all, 'zebra'), isEmpty);
  });
}
