import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/inter_theme.dart';
import '../../display/media/fake_picture.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';

/// The least width of a title that is drawn.
const _titleFloor = 48.0;

void main() {
  // The design's font registers for the rest of the file, so it comes last.
  for (final font in ['the test font', 'the design font']) {
    for (final failed in [false, true]) {
      testWidgets('a narrowing desktop layout drops each part once and never '
          'draws a title under 48 px, in $font, failed $failed', (
        tester,
      ) async {
        await wideScreen(tester);
        final isDesignFont = font == 'the design font';
        if (isDesignFont) await registerInter(tester);
        final theme = isDesignFont
            ? inInter(defaultThemeSet.light)
            : defaultThemeSet.light;
        final picture = ReadyPicture(await pictureOf(tester));
        final controller = readyController(duration: const Duration(hours: 2));
        if (failed) {
          controller.value = controller.value.copyWith(
            phase: MediaPlaybackPhase.failed,
            failure: const MediaPlaybackFailure(canRetry: true),
          );
        }
        var had = <bool>[true, true, true, true];

        for (var width = 860.0; width >= 288; width--) {
          await tester.pumpWidget(
            playerHost(
              theme: theme,
              width: width,
              floated(
                controller,
                platform: desktop,
                cover: picture,
                track: longTitle,
                onClose: noop,
              ),
            ),
          );
          final title = find.text(longTitle);
          final titleWidth = title.evaluate().isEmpty
              ? 0.0
              : tester.getSize(title).width;
          expect(
            titleWidth < 1 || titleWidth >= _titleFloor,
            isTrue,
            reason: '$width: a title of $titleWidth',
          );
          final has = [
            titleWidth >= 1,
            find.byType(StratumImage).evaluate().isNotEmpty,
            failed || button('Mute').evaluate().isNotEmpty,
            failed || tracks.evaluate().length == 2,
          ];
          for (var part = 0; part < has.length; part++) {
            expect(had[part] || !has[part], isTrue, reason: '$width: $has');
          }
          had = has;
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
