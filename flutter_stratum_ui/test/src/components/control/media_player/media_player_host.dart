import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';

const railKey = Key('slider_track.rail');
const fillKey = Key('slider_track.fill');
const handleKey = Key('slider_track.handle.end');

/// A controller of a clip that is ready, disposed of with the test.
FakePlaybackController readyController({
  Duration? duration = const Duration(seconds: 100),
  Duration position = Duration.zero,
}) {
  final controller = FakePlaybackController()
    ..value = MediaPlaybackValue(
      phase: MediaPlaybackPhase.ready,
      duration: duration,
      position: position,
    );
  addTearDown(controller.dispose);
  return controller;
}

/// [child] in an app that moves focus on Tab, [width] wide.
Widget playerHost(
  Widget child, {
  double? width = 320,
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
}) => MaterialApp(
  home: themedHost(
    theme: theme,
    textDirection: textDirection,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Material(
          color: (theme ?? fakeTheme).color.background.defaults.normal,
          child: HitOnlyRegion(
            child: Center(
              child: width == null
                  ? child
                  : SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

StratumInlineAudioPlayer player(FakePlaybackController controller) =>
    StratumInlineAudioPlayer(
      controller: controller,
      semanticLabel: 'Article audio',
    );

Finder button(String label) => find.byWidgetPredicate(
  (widget) => widget is IconButtonFrame && widget.semanticLabel == label,
);

/// The `seek` commands [controller] took.
List<String> seeksOf(FakePlaybackController controller) => [
  for (final command in controller.commands)
    if (command.startsWith('seek')) command,
];
