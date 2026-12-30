import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_steps.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

Future<StratumTheme> pumpTheme(WidgetTester tester) async {
  late StratumTheme theme;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          theme = StratumTheme.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return theme;
}

void main() {
  NumberTextSteps steps(
    FontSize decimal,
    FontSize part,
    double arrowSide,
    double arrowGap,
    double suffixGap,
  ) => NumberTextSteps(
    decimal: decimal,
    part: part,
    arrowSide: arrowSide,
    arrowGap: arrowGap,
    suffixGap: suffixGap,
  );

  void expectSteps(
    StratumTheme theme,
    FontSize size,
    NumberTextSteps expected,
  ) {
    final actual = numberTextStepsOf(size, theme);
    final reason = size.name;
    expect(actual.decimal, expected.decimal, reason: reason);
    expect(actual.part, expected.part, reason: reason);
    expect(actual.arrowSide, expected.arrowSide, reason: reason);
    expect(actual.arrowGap, expected.arrowGap, reason: reason);
    expect(actual.suffixGap, expected.suffixGap, reason: reason);
  }

  testWidgets('each size gives its small parts, arrow, and gaps', (
    tester,
  ) async {
    final theme = await pumpTheme(tester);
    final space = theme.space;
    const s10 = FontSize.s10;
    const s12 = FontSize.s12;
    const s14 = FontSize.s14;
    const s16 = FontSize.s16;
    const s18 = FontSize.s18;
    const s24 = FontSize.s24;
    const s36 = FontSize.s36;
    final table = {
      FontSize.s56: steps(s36, s24, 40, space.xs4, space.xs2),
      FontSize.s48: steps(s36, s24, 32, space.xs4, space.xs2),
      FontSize.s36: steps(s18, s18, 24, space.xs4, space.xs3),
      FontSize.s24: steps(s16, s16, 18, space.xs5, space.xs3),
      FontSize.s18: steps(s14, s14, 14, space.xs5, space.xs4),
      FontSize.s16: steps(s12, s12, 12, space.xs5, space.xs4),
      FontSize.s14: steps(s12, s12, 12, space.xs5, space.xs4),
      FontSize.s12: steps(s12, s12, 12, space.xs5, space.xs4),
      FontSize.s10: steps(s10, s10, 10, space.xs5, space.xs4),
    };

    for (final MapEntry(key: size, value: expected) in table.entries) {
      expectSteps(theme, size, expected);
    }
  });

  testWidgets('size 20 takes the parts of 18', (tester) async {
    final theme = await pumpTheme(tester);
    final space = theme.space;

    expectSteps(
      theme,
      FontSize.s20,
      steps(FontSize.s14, FontSize.s14, 14, space.xs5, space.xs4),
    );
  });
}
