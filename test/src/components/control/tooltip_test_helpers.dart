import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';

/// The tooltip bubble's [text] drawn, else nothing.
Finder tooltipBubbleText(String text) => find.descendant(
  of: find.byType(StratumSimpleTooltip),
  matching: find.text(text),
);

/// Every one of [nodes] that reads a name or a tooltip.
List<SemanticsData> tooltipReadings(Iterable<SemanticsNode> nodes) => [
  for (final node in nodes)
    if (node.getSemanticsData() case final data
        when data.label.isNotEmpty || data.tooltip.isNotEmpty)
      data,
];

/// Runs [hover], then waits until the tooltip has had time to open.
Future<void> restOnTooltip(
  WidgetTester tester,
  Future<void> Function(WidgetTester tester) hover,
) async {
  await hover(tester);
  await tester.pump(tooltipHoverDelay + const Duration(milliseconds: 1));
  await tester.pumpAndSettle();
}

class _SurfaceEscapeIntent extends Intent {
  const new();
}

/// [child] in a surface that owns Escape: [onEscape] runs on each Escape the
/// button leaves unhandled, with the app's default Tab and activation keys.
Widget escapeOwningHost(Widget child, {required VoidCallback onEscape}) =>
    themedHost(
      Shortcuts(
        shortcuts: {
          ...WidgetsApp.defaultShortcuts,
          const SingleActivator(LogicalKeyboardKey.escape):
              const _SurfaceEscapeIntent(),
        },
        child: Actions(
          actions: {
            ...WidgetsApp.defaultActions,
            _SurfaceEscapeIntent: CallbackAction<_SurfaceEscapeIntent>(
              onInvoke: (_) {
                onEscape();
                return null;
              },
            ),
          },
          child: FocusScope(autofocus: true, child: child),
        ),
      ),
    );
