import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart'
    show SystemMouseCursor, SystemMouseCursors;
import 'package:flutter/widgets.dart'
    show MouseRegion, Offset, SizedBox, Widget;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show StratumInkWell;
import 'package:flutter_test/flutter_test.dart';

/// The cursor an enabled tap surface shows on this platform.
const SystemMouseCursor enabledTapCursor = kIsWeb
    ? SystemMouseCursors.click
    : SystemMouseCursors.basic;

/// The cursor [withCursorSentinel] shows, one no Stratum widget uses.
const SystemMouseCursor sentinelCursor = SystemMouseCursors.help;

/// Wraps [child] so a target with no cursor of its own reports
/// [sentinelCursor], not the arrow the mouse tracker shows over no surface.
Widget withCursorSentinel(Widget child) =>
    MouseRegion(cursor: sentinelCursor, child: child);

/// Moves a mouse to [at] and returns the cursor the framework shows there.
Future<SystemMouseCursor> cursorAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  await tester.pump();
  final cursor =
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!
          as SystemMouseCursor;
  await mouse.removePointer();
  return cursor;
}

/// The cursor a plain [StratumInkWell] with a tap callback shows on this
/// platform, under [host].
Future<SystemMouseCursor> plainInkWellCursor(
  WidgetTester tester,
  Widget Function(Widget child) host,
) async {
  await tester.pumpWidget(
    host(
      StratumInkWell(onTap: () {}, child: const SizedBox.square(dimension: 40)),
    ),
  );
  return cursorAt(tester, tester.getCenter(find.byType(StratumInkWell)));
}

/// Presses a mouse at [from], drags it by [by] past the touch slop, and
/// returns the cursor the framework shows while the button is held.
///
/// [whileHeld] runs with the held [TestGesture] after the move and before the
/// release, so a test can prove the drag is running.
Future<SystemMouseCursor> cursorWhileMouseDrags(
  WidgetTester tester,
  Offset from,
  Offset by, {
  Future<void> Function(TestGesture mouse)? whileHeld,
}) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: from);
  await mouse.down(from);
  await mouse.moveBy(by);
  await tester.pump();
  await whileHeld?.call(mouse);
  final cursor =
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!
          as SystemMouseCursor;
  await mouse.up();
  await mouse.removePointer();
  await tester.pump();
  return cursor;
}
