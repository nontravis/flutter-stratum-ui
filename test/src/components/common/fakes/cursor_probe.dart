import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart' show SystemMouseCursor;
import 'package:flutter/widgets.dart' show Offset, SizedBox, Widget;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show StratumInkWell;
import 'package:flutter_test/flutter_test.dart';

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
