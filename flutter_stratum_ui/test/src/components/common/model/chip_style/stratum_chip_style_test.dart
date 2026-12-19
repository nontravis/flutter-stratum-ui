import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fill = Color(0xFFEEEEEE);
  const ink = Color(0xFF111111);

  test('a chip style with no field set holds nothing', () {
    const style = StratumChipStyle();

    expect(style.box, isNull);
    expect(style.labelColor, isNull);
    expect(style.iconColor, isNull);
  });

  test('the chip style follows the freezed model shape: value ==, copyWith, '
      'and toString', () {
    // Built at run time from a parameter, so the checks read `==`.
    StratumChipStyle make(Color color) => StratumChipStyle(
      box: const WidgetStyle(backgroundColor: fill),
      labelColor: color,
    );

    expect(make(ink), make(ink));
    expect(make(ink).hashCode, make(ink).hashCode);
    expect(make(ink), isNot(make(fill)));
    expect(make(ink).copyWith(iconColor: fill).iconColor, fill);
    expect(make(ink).copyWith(iconColor: fill).labelColor, ink);
    expect(make(ink).toString(), contains('StratumChipStyle'));
  });
}
