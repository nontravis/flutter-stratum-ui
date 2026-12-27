import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _window = Size(800, 720);

/// Leaves 252 px below a 48 px trigger and 420 px above it.
const _triggerTop = 420.0;

/// Taller than the room below the trigger, shorter than the room above it.
const _pictureHeight = 280.0;

/// Longer than the fade and the opening focus take, at 100 ms a frame.
const _frames = 30;

void main() {
  testWidgets('a popover that fits only on the far side of its trigger comes '
      'to rest', (tester) async {
    tester.view.physicalSize = _window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = StratumOverlayController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: Stack(
          children: [
            Positioned(
              top: _triggerTop,
              left: 376,
              child: StratumPopoverContainer(
                triggerLabel: 'Show panel',
                controller: controller,
                popover: const StratumPopover(
                  title: 'Product tour',
                  image: SizedBox(height: _pictureHeight),
                ),
                child: const SizedBox.square(dimension: 48),
              ),
            ),
          ],
        ),
      ),
    );

    controller.open();
    for (var frame = 0; frame < _frames; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(
      tester.getBottomLeft(find.byType(StratumPopover)).dy,
      lessThanOrEqualTo(_triggerTop),
      reason: 'the popover never flipped, so this proves nothing',
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
  }, variant: TargetPlatformVariant.desktop());
}
