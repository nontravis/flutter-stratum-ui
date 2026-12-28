import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../display/media/close_button_probe.dart';
import '../fakes/fake_stratum_theme.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _frame = Duration(milliseconds: 16);

StratumThemeData get _light => defaultThemeSet.light;

/// What shows a picture under a close button, built anew on each call.
final Map<String, Widget Function(ImageProvider picture)> _pictures = {
  'an Image': (picture) => StratumImage(
    semanticLabel: 'Beach',
    image: picture,
    onRemove: () {},
    customStyle: StratumMediaStyle(borderRadius: BorderRadius.circular(8)),
  ),
  'a Video with a poster': (picture) =>
      StratumVideo(semanticLabel: 'Clip', poster: picture, onRemove: () {}),
  'a media preview': (picture) => StratumMediaPreview(
    item: MediaViewerItem.video(picture),
    fileName: 'clip.mp4',
    onRemove: () {},
  ),
  "an Image on the app's media ground": (picture) => MediaGround(
    media: StratumImage(semanticLabel: 'Beach', image: picture),
    // Off the Image's cut corners, which read as dark.
    child: Center(
      child: MediaCloseButton(label: 'Close', onRemove: () {}),
    ),
  ),
};

/// Reduced motion, so a change of look shows whole in its first frame.
Widget _page(Widget child) => themedHost(
  MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: SizedBox(width: 320, child: child),
  ),
  theme: _light,
);

/// The reads of the ground the close button lies on, the outermost one.
int _readCount(WidgetTester tester) => tester
    .widgetList<MediaGroundPicture>(find.byType(MediaGroundPicture))
    .first
    .link
    .readCount;

void main() {
  for (final MapEntry(key: name, value: build) in _pictures.entries) {
    testWidgets('$name keeps the look of its button while the page around it '
        'rebuilds with equal values', (tester) async {
      final bright = await coloredPicture(tester, _white);
      await tester.pumpWidget(_page(build(bright)));
      await settleCloseButton(tester);
      expectCloseButtonTone(tester, MediaTone.faint, _light);

      for (var rebuild = 0; rebuild < 10; rebuild++) {
        await tester.pumpWidget(_page(build(bright)));
        for (var frame = 0; frame < 3; frame++) {
          expectCloseButtonTone(tester, MediaTone.faint, _light);
          await tester.pump(_frame);
        }
      }
      await settleCloseButton(tester);

      expectCloseButtonTone(tester, MediaTone.faint, _light);
      expect(_readCount(tester), 1);
    });

    testWidgets('$name turns its button strong on the next frame when such a '
        'rebuild swaps in a dark picture', (tester) async {
      final bright = await coloredPicture(tester, _white);
      final dark = await coloredPicture(tester, _black);
      await tester.pumpWidget(_page(build(bright)));
      await settleCloseButton(tester);
      await tester.pumpWidget(_page(build(bright)));
      expectCloseButtonTone(tester, MediaTone.faint, _light);

      await tester.pumpWidget(_page(build(dark)));
      await tester.pump(_frame);

      expectCloseButtonTone(tester, MediaTone.strong, _light);
    });
  }
}
