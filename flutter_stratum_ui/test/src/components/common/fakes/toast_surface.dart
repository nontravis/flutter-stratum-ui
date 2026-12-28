import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_test/flutter_test.dart';

/// The box that draws the surface of the notice holding [message], or of the
/// one notice there is.
Finder toastSurface([String? message]) {
  final look = find.byType(StratumToastPlainLook);
  return find
      .descendant(
        of: message == null
            ? look
            : find.ancestor(of: find.text(message), matching: look),
        matching: find.byType(AnimatedStyledBox),
      )
      .first;
}

/// The style [toastSurface] rests at.
WidgetStyle toastSurfaceStyle(WidgetTester tester, [String? message]) =>
    tester.widget<AnimatedStyledBox>(toastSurface(message)).style!;
