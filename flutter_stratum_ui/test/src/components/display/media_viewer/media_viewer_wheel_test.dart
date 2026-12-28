import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('in a native app one notch moves an item on every desktop, however '
      'short it is, and an eighth of one does not', () {
    for (final (platform, notch, ratio) in const [
      // A tenth of a line, as a wheel turned slowly tells.
      (TargetPlatform.macOS, 4.0, 2.0),
      // Three lines on a screen of ratio 3, and one line.
      (TargetPlatform.windows, 100 / 3, 3.0),
      (TargetPlatform.windows, 100 / 3, 1.0),
      (TargetPlatform.linux, 53.0, 1.0),
    ]) {
      int stepOf(double px) {
        final turn = MediaViewerWheelTurn()
          ..note(
            Duration.zero,
            Offset(0, px),
            notches: nativeNotchesOf(
              Offset(0, px),
              platform: platform,
              pixelRatio: ratio,
            ),
          );
        return turn.takeStep(isRtl: false);
      }

      expect(stepOf(notch), 1, reason: '$platform $notch');
      expect(stepOf(notch / 8), 0, reason: '$platform $notch');
    }
  });
}
