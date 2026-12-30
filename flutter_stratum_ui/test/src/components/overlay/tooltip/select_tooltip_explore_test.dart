import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/explore_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

void _noop() {}

void main() {
  // A row wide enough for the four actions, and one that pages them.
  for (final (name, width, count) in [
    ('whole', 600.0, 4),
    ('paged', 200.0, 0),
  ]) {
    testWidgets(
      '$name row: a finger meets each button over its whole node',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          MaterialApp(
            home: StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: Material(
                child: HitOnlyRegion(
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: const Center(
                        child: StratumSelectTooltip(
                          onCutPressed: _noop,
                          onCopyPressed: _noop,
                          onPastePressed: _noop,
                          onSelectAllPressed: _noop,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final buttons = buttonNodesOf(tester);
        if (count > 0) expect(buttons, hasLength(count));
        expect(buttons, isNotEmpty);
        final target = defaultTargetPlatform == TargetPlatform.iOS ? 44 : 48;
        for (final button in buttons) {
          expect(
            screenRectOf(tester, button).height,
            greaterThanOrEqualTo(target - 0.01),
            reason: button.label,
          );
          expectFingerMeets(tester, button, neighbours: buttons, reason: name);
        }
        semantics.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  }
}
