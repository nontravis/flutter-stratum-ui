// Accessibility rows that do not apply to `SystemBarFill`: it holds no
// focusable node, runs no animation, draws no text, holds no target, shows
// no state, and handles no gesture. It draws no visual value and has no
// style of its own; its child paints the color the caller declares.
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'system_style_fakes.dart';

void main() {
  testWidgets('screen reader: the fill owns no semantics node and '
      'the child reads unchanged', (tester) async {
    systemBarsView(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      playButtonPage(Alignment.topCenter, (child) => child),
    );
    final plain = semanticsTree(tester);

    await tester.pumpWidget(
      playButtonPage(
        Alignment.topCenter,
        (child) => SystemBarFill(color: const Color(0xFF000000), child: child),
      ),
    );

    expect(semanticsTree(tester), plain);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Play')),
      matchesSemantics(label: 'Play', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('the fill paints nothing, takes no focus, and '
      'leaves a tap to its child', (tester) async {
    systemBarsView(tester);
    var taps = 0;
    await tester.pumpWidget(
      playButtonPage(
        Alignment.topCenter,
        (child) => child,
        onTap: () => taps++,
      ),
    );
    final focusNodes = FocusManager.instance.rootScope.descendants.length;

    await tester.pumpWidget(
      playButtonPage(
        Alignment.topCenter,
        (child) => SystemBarFill(color: const Color(0xFF000000), child: child),
        onTap: () => taps++,
      ),
    );
    await tester.tap(find.bySemanticsLabel('Play'));

    expect(taps, 1);
    expect(FocusManager.instance.rootScope.descendants, hasLength(focusNodes));
    expect(tester.renderObject(find.byType(SystemBarFill)), paintsNothing);
  });

  for (final fill in const [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFF3B82F6),
    Color(0xFF777777),
    Color(0xFFFFEB3B),
  ]) {
    testWidgets('contrast and labels: automatic icons hold 3:1 '
        'against the declared fill $fill', (tester) async {
      systemBarsView(tester);
      await tester.pumpWidget(systemStyleApp(home: headerPage(fill)));

      expect(
        contrastRatio(latestStatusIconColor(), fill),
        greaterThanOrEqualTo(3),
      );
    });
  }
}
