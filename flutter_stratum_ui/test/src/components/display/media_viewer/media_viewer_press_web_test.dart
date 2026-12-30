@TestOn('browser')
library;

import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/web_zoom.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_test/flutter_test.dart';

import 'flick_rig.dart';
import 'media_viewer_clip_host.dart' show showSides;

void main() {
  testWidgets('pointer and drag: inside the web zoom of the whole app a mouse '
      'pages and closes from the page and from a side button, and a click that '
      'slips on the button presses it', (tester) async {
    var closes = 0;
    final rig = await FlickRig.pump(
      tester,
      page: FlickPage.card,
      onClose: () => closes++,
      wrap: (app) => StratumWebZoom(child: app),
    );
    Future<void> drag(Offset from, Offset move) async {
      final mouse = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 20; i++) {
        await mouse.moveBy(move / 20);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await mouse.removePointer();
      await rig.rest(const Duration(milliseconds: 800));
    }

    final nextButton = find.byWidgetPredicate(
      (widget) => widget is StratumIconButton && widget.semanticLabel == 'Next',
    );
    final next = tester.getCenter(nextButton);
    for (final (index, from) in [rig.center, next].indexed) {
      if (from == next) await showSides(tester, nextButton);
      await drag(from, const Offset(-600, 0));
      expect(rig.moved, 1, reason: '$from');
      await rig.goHome();

      if (from == next) await showSides(tester, nextButton);
      await drag(from, const Offset(0, 300));
      expect(closes, index + 1, reason: '$from');
      expect(rig.moved, 0, reason: '$from');
    }

    for (final slip in const [
      Offset(3, 0),
      Offset(0, 3),
      Offset(15, 0),
      Offset(0, 15),
    ]) {
      await showSides(tester, nextButton);
      await drag(next, slip);
      expect(rig.moved, 1, reason: '$slip');
      await rig.goHome();
    }
  });
}
