import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

void main() {
  test('the scrolling area style holds its focus look, with value == and '
      'copyWith', () {
    // Built at run time from a parameter, so the checks read `==`.
    ScrollFocusStyle make(Color color) => ScrollFocusStyle(
      focus: StratumFocusBorderStyle(color: WidgetStatePropertyAll(color)),
    );
    const red = Color(0xFFFF0000);

    expect(const ScrollFocusStyle().focus, isNull);
    expect(make(red), make(red));
    expect(make(red).hashCode, make(red).hashCode);
    expect(make(red), isNot(make(const Color(0xFF00FF00))));
    expect(make(red).copyWith(focus: null).focus, isNull);
  });
}
