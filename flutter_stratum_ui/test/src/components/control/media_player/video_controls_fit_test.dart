import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_fit.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

const Set<VideoControl> _all = {...VideoControl.values};

const Set<VideoControl> _noVolume = {
  VideoControl.play,
  VideoControl.scrubber,
  VideoControl.duration,
  VideoControl.settings,
  VideoControl.fullScreen,
};

const Set<VideoControl> _noSettings = {
  VideoControl.play,
  VideoControl.scrubber,
  VideoControl.duration,
  VideoControl.fullScreen,
};

const Set<VideoControl> _bare = {
  VideoControl.play,
  VideoControl.scrubber,
  VideoControl.fullScreen,
};

Set<VideoControl> _faded(
  double width, {
  WidgetSize step = WidgetSize.large,
  Set<VideoControl> wanted = _all,
  double durationWidth = 40,
}) => fittingControls(
  width: width,
  step: step,
  wanted: wanted,
  durationWidth: durationWidth,
  separatorWidth: 5,
);

Set<VideoControl> _float(double width, {WidgetSize step = WidgetSize.large}) =>
    fittingControls(
      width: width,
      step: step,
      wanted: _all,
      durationWidth: 40,
      style: StratumVideoPlayerStyle.float,
    );

void main() {
  test('the faded controls go one at a time: volume, settings, duration', () {
    expect(_faded(337), _all);
    expect(_faded(336), _noVolume);
    expect(_faded(287), _noVolume);
    expect(_faded(286), _noSettings);
    expect(_faded(237), _noSettings);
    expect(_faded(236), _bare);
  });

  test('the floating controls go in the same order, sooner', () {
    expect(_float(380), _all);
    expect(_float(379), _noVolume);
    expect(_float(330), _noVolume);
    expect(_float(329), _noSettings);
    expect(_float(280), _noSettings);
    expect(_float(279), _bare);
  });

  test('small controls take less room', () {
    expect(_faded(273, step: WidgetSize.small), _all);
    expect(_faded(272, step: WidgetSize.small), _noVolume);
  });

  test('play, the scrubber, and full screen stay at any width', () {
    for (final width in [100.0, 1.0, 0.0]) {
      expect(_faded(width), _bare);
      expect(_float(width), _bare);
    }
  });

  test('a control the app never asked for frees no room', () {
    final wanted = {..._all}..remove(VideoControl.volume);
    expect(_faded(287, wanted: wanted), wanted);
    expect(_faded(286, wanted: wanted), _noSettings);
    expect(_faded(100, wanted: wanted), _bare);
    expect(_faded(100, wanted: {VideoControl.play, VideoControl.scrubber}), {
      VideoControl.play,
      VideoControl.scrubber,
    });
  });

  test('twice the text size drops the duration sooner', () {
    expect(_faded(240), contains(VideoControl.duration));
    expect(
      _faded(240, durationWidth: 80),
      isNot(contains(VideoControl.duration)),
    );
  });
}
