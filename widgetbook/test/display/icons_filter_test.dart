import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/display/icons_catalog_entry.dart';
import 'package:stratum_ui_widgetbook/display/icons_filter.dart';

const _bell = IconsCatalogEntry(
  kebabName: 'bell-ringing',
  dartName: 'bellRinging',
  keywords: ['Alarm', 'notifications'],
  thin: IconData(1),
  light: IconData(2),
  regular: IconData(3),
  bold: IconData(4),
  fill: IconData(5),
  duotone: PhosphorDuotoneIconData(back: IconData(6), front: IconData(7)),
);
const _book = IconsCatalogEntry(
  kebabName: 'address-book',
  dartName: 'addressBook',
  keywords: ['contacts', 'communication'],
  thin: IconData(11),
  light: IconData(12),
  regular: IconData(13),
  bold: IconData(14),
  fill: IconData(15),
  duotone: PhosphorDuotoneIconData(back: IconData(16), front: IconData(17)),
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

  test('the duotone weight has no single glyph', () {
    expect(() => _bell.glyph(IconWeight.duotone), throwsArgumentError);
    expect(_bell.glyph(IconWeight.bold), const IconData(4));
  });
}
