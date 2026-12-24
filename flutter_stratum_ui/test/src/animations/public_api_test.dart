// Imports the package barrel on purpose, to prove these symbols are public.
// ignore_for_file: stratum_lint/stratum_no_own_barrel_import
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the package exports StratumTransitionPage and '
      'StratumThemeTransitions', () {
    const page = StratumTransitionPage<void>(
      type: ScreenTransitionType.none,
      child: SizedBox(),
    );

    expect(page.type, ScreenTransitionType.none);
    expect(
      StratumThemeTransitions.platform[WindowSize.mobile],
      ScreenTransitionType.platform,
    );
  });
}
