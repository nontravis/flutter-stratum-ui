import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/stratum_popover_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _closeLabel = 'Done';

/// What a Developer writes: slot content that closes its own popover.
class _CloseControl extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => StratumButton(
    label: _closeLabel,
    onPressed: StratumPopoverScope.of(context).close,
  );
}

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Align(child: child),
    ),
  ),
);

Widget _container(StratumOverlayController controller, FocusNode trigger) =>
    StratumPopoverContainer(
      triggerLabel: 'Filters',
      controller: controller,
      popover: const StratumPopover(content: _CloseControl()),
      child: Focus(
        focusNode: trigger,
        child: const SizedBox.square(dimension: 48),
      ),
    );

void main() {
  late StratumOverlayController controller;
  late FocusNode trigger;

  setUp(() {
    controller = StratumOverlayController();
    trigger = FocusNode(debugLabel: 'trigger');
    addTearDown(controller.dispose);
    addTearDown(trigger.dispose);
  });

  group('StratumPopoverScope in slot content', () {
    testWidgets('slot content closes its popover through the scope and focus '
        'returns to the trigger', (tester) async {
      await tester.pumpWidget(_app(_container(controller, trigger)));
      controller.open();
      await tester.pumpAndSettle();
      expect(find.byType(_CloseControl), findsOneWidget);

      await tester.tap(find.text(_closeLabel));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(find.byType(_CloseControl), findsNothing);
      expect(trigger.hasPrimaryFocus, isTrue);
    });

    testWidgets('the controller closes the popover and opens it again from '
        'code', (tester) async {
      await tester.pumpWidget(_app(_container(controller, trigger)));

      controller.open();
      await tester.pumpAndSettle();
      expect(find.byType(StratumPopover), findsOneWidget);

      controller.close();
      await tester.pumpAndSettle();
      expect(find.byType(StratumPopover), findsNothing);

      controller.open();
      await tester.pumpAndSettle();
      expect(find.byType(StratumPopover), findsOneWidget);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('outside a popover the scope is absent and asking for it '
        'asserts', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (found) {
              context = found;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(StratumPopoverScope.maybeOf(context), isNull);
      expect(() => StratumPopoverScope.of(context), throwsAssertionError);
    });
  });
}
