import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'media_player_host.dart';

void main() {
  testWidgets('a new position rebuilds the time and the scrubber alone', (
    tester,
  ) async {
    final controller = readyController();
    var parentBuilds = 0;
    await tester.pumpWidget(
      playerHost(
        Builder(
          builder: (context) {
            parentBuilds++;
            return player(controller);
          },
        ),
      ),
    );
    final builds = <Type, int>{};
    debugOnRebuildDirtyWidget = (element, _) => builds.update(
      element.widget.runtimeType,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    parentBuilds = 0;

    for (var second = 1; second <= 10; second++) {
      controller.value = controller.value.copyWith(
        position: Duration(seconds: second),
      );
      await tester.pump();
    }
    debugOnRebuildDirtyWidget = null;

    expect(parentBuilds, 0);
    expect(builds[StratumInlineAudioPlayer], isNull);
    expect(builds[MediaPlayButton], isNull);
    expect(builds[IconButtonFrame], isNull);
    expect(builds[StratumTrackHorizontal], isNotNull);
    expect(builds[MediaTimeText], 10);
  });
}
