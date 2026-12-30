import 'package:stratum_ui_widgetbook/control/video_player.stories.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/floated_audio_player.stories.dart';
import 'package:stratum_ui_widgetbook/control/inline_audio_player.stories.dart';
import 'package:stratum_ui_widgetbook/control/media_player_presets.dart';
import 'package:stratum_ui_widgetbook/display/image_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = StratumInlineAudioPlayerComponent;

Future<StratumInlineAudioPlayer> _playground(
  WidgetTester tester,
  Map<String, String> knobs,
) async {
  await openStory<StratumInlineAudioPlayer>(
    tester,
    '${_page.fullPath}/${StoryNames.playground}',
    knobs: knobs,
    catalog: [_page],
  );
  expect(tester.takeException(), isNull, reason: '$knobs');
  return tester.widget(find.byType(StratumInlineAudioPlayer));
}

final _floatedPage = StratumFloatedAudioPlayerComponent;

Future<StratumFloatedAudioPlayer> _floatedPlayground(
  WidgetTester tester,
  Map<String, String> knobs,
) async {
  await openStory<StratumFloatedAudioPlayer>(
    tester,
    '${_floatedPage.fullPath}/${StoryNames.playground}',
    knobs: knobs,
    catalog: [_floatedPage],
  );
  expect(tester.takeException(), isNull, reason: '$knobs');
  return tester.widget(find.byType(StratumFloatedAudioPlayer));
}

List<StratumInlineAudioPlayer> _players(WidgetTester tester) => tester
    .widgetList<StratumInlineAudioPlayer>(find.byType(StratumInlineAudioPlayer))
    .toList();

final _videoPage = StratumVideoPlayerComponent;

Future<StratumVideoPlayer> _videoPlayground(
  WidgetTester tester,
  Map<String, String> knobs,
) async {
  await openStory<StratumVideoPlayer>(
    tester,
    '${_videoPage.fullPath}/${StoryNames.playground}',
    knobs: knobs,
    catalog: [_videoPage],
  );
  expect(tester.takeException(), isNull, reason: '$knobs');
  return tester.widget(find.byType(StratumVideoPlayer));
}

List<StratumVideoPlayer> _videos(WidgetTester tester) => tester
    .widgetList<StratumVideoPlayer>(find.byType(StratumVideoPlayer))
    .toList();

/// Whether the bar of the video [player] shows.
bool _showsBar(WidgetTester tester, Finder player) {
  final controls = find.descendant(
    of: player,
    // The package keeps the bar's widget to itself.
    matching: find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == 'VideoPlayerControls',
    ),
  );
  if (controls.evaluate().isEmpty) return false;
  final opacity = find.ancestor(
    of: controls,
    matching: find.byType(AnimatedOpacity),
  );
  return tester.widget<AnimatedOpacity>(opacity.first).opacity == 1;
}

void main() {
  testWidgets("the inline player's Playground takes each knob", (tester) async {
    final player = await _playground(tester, {
      'controller': 'Paused',
      'semanticLabel': 'Voice note',
      'labels': 'Custom words',
      'style': 'shaded',
      'size': 'small',
      'customWidth': '480',
      'customHeight': '120',
      'disabled': 'true',
      'themeMode': 'dark',
      'customStyle': 'Brand colors',
      'metrics': 'Tall box',
    });

    expect(player.controller.value.phase, MediaPlaybackPhase.ready);
    expect(player.semanticLabel, 'Voice note');
    expect(player.labels?.play, isNotNull);
    expect(player.style, StratumFieldStyle.shaded);
    expect(player.size, WidgetSize.small);
    expect(player.customWidth, 480);
    expect(player.customHeight, 120);
    expect(player.disabled, isTrue);
    expect(player.themeMode, ThemeMode.dark);
    expect(player.customStyle, isNotNull);
    expect(player.metrics?.height, 72);
  });

  testWidgets("the inline player's Playground starts on the sample file, "
      'idle', (tester) async {
    final player = await _playground(tester, {});

    expect(player.controller, isA<AudioFileController>());
    expect(player.controller.value, const MediaPlaybackValue());
  });

  testWidgets('each state preset shows its state', (tester) async {
    bool isAt(MediaPlaybackValue value, {int seconds = 25}) =>
        value.position == Duration(seconds: seconds);
    final states = <String, bool Function(MediaPlaybackValue)>{
      'Idle': (v) => v == const MediaPlaybackValue(),
      'Loading': (v) => v.phase == MediaPlaybackPhase.loading && v.isPlaying,
      'Playing': (v) => v.isPlaying && !v.isBuffering && isAt(v),
      'Paused': (v) => !v.isPlaying && !v.isEnded && isAt(v),
      'Stalled': (v) => v.isPlaying && v.isBuffering,
      'Muted': (v) => v.isMuted,
      'Ended': (v) => v.isEnded && !v.isPlaying,
      'Failed, retry': (v) => v.failure?.canRetry ?? false,
      'Failed for good': (v) => v.failure?.canRetry == false,
      'No length': (v) =>
          v.phase == MediaPlaybackPhase.ready && v.duration == null,
      'Live stream': (v) => v.isLive && v.duration == null,
      'Over an hour': (v) => v.duration! > const Duration(hours: 1),
    };
    for (final MapEntry(key: preset, value: holds) in states.entries) {
      final player = await _playground(tester, {'controller': preset});

      expect(player.controller, isNot(isA<AudioFileController>()));
      expect(
        holds(player.controller.value),
        isTrue,
        reason: '$preset: ${player.controller.value}',
      );
    }
  });

  testWidgets("the inline player's Variants draw each Figma variant", (
    tester,
  ) async {
    await openStory<StratumInlineAudioPlayer>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: [_page],
    );

    expect(
      [for (final player in _players(tester)) (player.style, player.size)],
      [
        for (final style in StratumFieldStyle.values)
          for (final size in [
            WidgetSize.large,
            WidgetSize.medium,
            WidgetSize.small,
          ])
            (style, size),
      ],
    );
    for (final (name, style, size, node) in const [
      ('OUTLINE, 📐 size=LARGE', 'outline', 'large', '55848:89034'),
      ('SHADED, 📐 size=LARGE', 'shaded', 'large', '55853:89591'),
      ('OUTLINE, 📐 size=MEDIUM', 'outline', 'medium', '55848:89042'),
      ('SHADED, 📐 size=MEDIUM', 'shaded', 'medium', '55853:89598'),
      ('OUTLINE, 📐 size=SMALL', 'outline', 'small', '55848:89071'),
      ('SHADED, 📐 size=SMALL', 'shaded', 'small', '55853:89605'),
    ]) {
      final caption = find.text('🕶️ style=$name · $node');
      expect(caption, findsOneWidget);
      final cell = find
          .ancestor(of: caption, matching: find.byType(ColumnLayout))
          .first;
      final player = tester.widget<StratumInlineAudioPlayer>(
        find.descendant(
          of: cell,
          matching: find.byType(StratumInlineAudioPlayer),
        ),
      );
      expect((player.style.name, player.size?.name), (style, size));
    }
  });

  testWidgets('the Docs preview draws on the sample controller', (
    tester,
  ) async {
    await openStory<StratumInlineAudioPlayer>(
      tester,
      _page.docsPath,
      catalog: [_page],
    );

    for (final player in _players(tester)) {
      expect(player.controller, isA<SamplePlaybackController>());
    }
  });

  test('a sample controller says it plays at once, and a pause cancels the '
      'play', () async {
    for (final value in const [
      MediaPlaybackValue(),
      MediaPlaybackValue(phase: MediaPlaybackPhase.loading),
    ]) {
      final controller = SamplePlaybackController(value);
      addTearDown(controller.dispose);

      final play = controller.play();
      expect(controller.value.isPlaying, isTrue, reason: '$value');
      final pause = controller.pause();
      await Future.wait([play, pause]);

      expect(controller.value.isPlaying, isFalse, reason: '$value');
    }
  });

  test('a sample play gives a clip that is not ready its length, and leaves '
      "a ready clip's own", () async {
    for (final (value, duration) in const [
      (MediaPlaybackValue(), sampleLength),
      (MediaPlaybackValue(phase: MediaPlaybackPhase.failed), sampleLength),
      (MediaPlaybackValue(phase: MediaPlaybackPhase.ready), null),
      (sampleReady, sampleLength),
    ]) {
      final controller = SamplePlaybackController(value);
      addTearDown(controller.dispose);

      await controller.play();

      expect(controller.value.duration, duration, reason: '$value');
    }
  });

  testWidgets("a story's controller goes with the story", (tester) async {
    final player = await _playground(tester, {'controller': 'Playing'});
    final controller = player.controller;

    await tester.pumpWidget(const SizedBox());

    expect(controller.isDisposed, isTrue);
  });

  testWidgets('no scene but the Playground makes a file controller', (
    tester,
  ) async {
    final paths = [
      for (final story in _page.stories)
        if (story.name != StoryNames.playground) ...[
          if (story.scenarios.isEmpty) '${_page.fullPath}/${story.name}',
          for (final scenario in story.scenarios)
            '${_page.fullPath}/${story.name}/${scenario.name}',
        ],
    ];
    expect(paths.last, endsWith(figmaExamplesScenarioName));
    for (final path in paths) {
      await openStory<StratumInlineAudioPlayer>(tester, path, catalog: [_page]);

      final controllers = <MediaPlaybackController>[
        for (final player in _players(tester)) player.controller,
      ];
      expect(
        controllers.whereType<AudioFileController>(),
        isEmpty,
        reason: path,
      );
    }
  });

  testWidgets('the two recordings of the Example take turns', (tester) async {
    await openScenario<StratumInlineAudioPlayer>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: [_page],
    );
    final recordings = _players(tester)
        .where((player) => player.semanticLabel.endsWith('recording'))
        .toList();
    expect(recordings, hasLength(2));
    final [first, second] = [for (final p in recordings) p.controller];

    await first.play();
    await second.play();

    expect(first.value.isPlaying, isFalse);
    expect(second.value.isPlaying, isTrue);
  });

  testWidgets("the floated player's Playground takes each knob", (
    tester,
  ) async {
    final player = await _floatedPlayground(tester, {
      'controller': 'Paused',
      'semanticLabel': 'Talk player',
      'track': 'Long title',
      'artist': 'None',
      'cover': 'Ocean picture',
      'thumbHash': 'Sample hash',
      'showVolume': 'false',
      'platform': 'mobile',
      'labels': 'Custom words',
      'customWidth': '480',
      'disabled': 'true',
      'themeMode': 'dark',
      'customStyle': 'Brand colors',
      'metrics': 'Small play button',
    });

    expect(player.controller.value.phase, MediaPlaybackPhase.ready);
    expect(player.semanticLabel, 'Talk player');
    expect(player.track, contains('Inter'));
    expect(player.artist, isNull);
    expect(player.cover, isNotNull);
    expect(player.thumbHash, isNotNull);
    expect(player.showVolume, isFalse);
    expect(player.platform, StratumFloatedAudioPlayerPlatform.mobile);
    expect(player.labels?.play, isNotNull);
    expect(player.customWidth, 480);
    expect(player.disabled, isTrue);
    expect(player.themeMode, ThemeMode.dark);
    expect(player.customStyle, isNotNull);
    expect(player.metrics?.playButtonSize, WidgetSize.medium);
  });

  testWidgets('the back, next, and close knobs add and drop their buttons', (
    tester,
  ) async {
    for (final (back, next, close) in const [
      (true, true, false),
      (false, true, true),
      (false, false, true),
    ]) {
      final player = await _floatedPlayground(tester, {
        'controller': 'Paused',
        'hasBack': '$back',
        'hasNext': '$next',
        'closable': '$close',
      });
      final reason = '$back $next $close';

      expect(player.onBack != null, back, reason: reason);
      expect(player.onNext != null, next, reason: reason);
      expect(player.onClose != null, close, reason: reason);
      expect(
        find.bySemanticsLabel('Previous'),
        back || next ? findsOneWidget : findsNothing,
        reason: reason,
      );
      expect(
        find.bySemanticsLabel('Close'),
        close ? findsOneWidget : findsNothing,
        reason: reason,
      );
    }
  });

  testWidgets("the floated player's Playground reports its buttons", (
    tester,
  ) async {
    await _floatedPlayground(tester, {
      'controller': 'Paused',
      'closable': 'true',
    });

    for (final (name, callback) in const [
      ('Previous', 'onBack'),
      ('Next', 'onNext'),
      ('Close', 'onClose'),
    ]) {
      await tester.tap(find.bySemanticsLabel(name));
      await tester.pump();
      expect(find.text('$callback called'), findsOneWidget, reason: name);
    }
  });

  testWidgets("the floated player's Variants draw each layout, the desktop one "
      'at its frame width', (tester) async {
    await openStory<StratumFloatedAudioPlayer>(
      tester,
      '${_floatedPage.fullPath}/${StoryNames.variants}',
      catalog: [_floatedPage],
    );

    for (final (name, node, platform, width, tracks) in const [
      ('DESKTOP', '55848:88647', 'desktop', 1366.0, 2),
      ('MOBILE', '55848:88646', 'mobile', 320.0, 1),
    ]) {
      final caption = find.text('🖥️ platform=$name · $node');
      expect(caption, findsOneWidget);
      final cell = find
          .ancestor(of: caption, matching: find.byType(ColumnLayout))
          .first;
      final player = find.descendant(
        of: cell,
        matching: find.byType(StratumFloatedAudioPlayer),
      );
      expect(
        tester.widget<StratumFloatedAudioPlayer>(player).platform?.name,
        platform,
      );
      expect(tester.getSize(player).width, width, reason: name);
      expect(
        find.descendant(
          of: player,
          matching: find.byType(StratumTrackHorizontal),
        ),
        findsNWidgets(tracks),
        reason: name,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('an Example names an artist only where the design does', (
    tester,
  ) async {
    await openScenario<StratumFloatedAudioPlayer>(
      tester,
      '${_floatedPage.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: [_floatedPage],
    );

    expect(
      [
        for (final player in tester.widgetList<StratumFloatedAudioPlayer>(
          find.byType(StratumFloatedAudioPlayer),
        ))
          (player.semanticLabel, player.artist),
      ],
      [
        ('Podcast player', 'Changelog'),
        ('Talk player', null),
        ('Player', null),
      ],
    );
  });

  testWidgets('no floated scene but the Playground makes a file controller, '
      'and each scene opens', (tester) async {
    final paths = [
      for (final story in _floatedPage.stories)
        if (story.name != StoryNames.playground) ...[
          if (story.scenarios.isEmpty) '${_floatedPage.fullPath}/${story.name}',
          for (final scenario in story.scenarios)
            '${_floatedPage.fullPath}/${story.name}/${scenario.name}',
        ],
      _floatedPage.docsPath,
    ];
    for (final path in paths) {
      await openStory<StratumFloatedAudioPlayer>(
        tester,
        path,
        catalog: [_floatedPage],
      );
      expect(tester.takeException(), isNull, reason: path);

      final controllers = tester
          .widgetList<StratumFloatedAudioPlayer>(
            find.byType(StratumFloatedAudioPlayer),
          )
          .map((player) => player.controller);
      expect(
        controllers.whereType<AudioFileController>(),
        isEmpty,
        reason: path,
      );
    }
  });

  testWidgets("the video player's Playground takes each knob", (tester) async {
    final player = await _videoPlayground(tester, {
      'controller': 'Paused',
      'semanticLabel': 'Interview',
      'poster': 'Ocean picture',
      'thumbHash': 'Sample hash',
      'ratio': 'r16x9',
      'portrait': 'true',
      'captionTracks': 'None',
      'speeds': 'Half and double',
      'labels': 'Custom words',
      'style': 'float',
      'size': 'small',
      'customWidth': '480',
      'customHeight': '270',
      'disabled': 'true',
      'themeMode': 'dark',
      'customStyle': 'Brand colors',
      'metrics': 'Large badge',
    });

    expect(player.controller.value.phase, MediaPlaybackPhase.ready);
    expect(player.semanticLabel, 'Interview');
    expect(player.poster, const AssetImage(sampleOceanPath));
    expect(player.thumbHash, isNotNull);
    expect(player.ratio, StratumMediaRatio.r16x9);
    expect(player.portrait, isTrue);
    expect(player.captionTracks, isEmpty);
    expect(player.speeds, [0.5, 1, 2]);
    expect(player.labels?.play, isNotNull);
    expect(player.style, StratumVideoPlayerStyle.float);
    expect(player.size, WidgetSize.small);
    expect(player.customWidth, 480);
    expect(player.customHeight, 270);
    expect(player.disabled, isTrue);
    expect(player.themeMode, ThemeMode.dark);
    expect(player.customStyle, isNotNull);
    expect(player.metrics?.badgeSide, 56);
  });

  testWidgets("the video player's Playground starts on the real clip, before "
      'the first play, with both caption tracks', (tester) async {
    final player = await _videoPlayground(tester, {});

    expect(player.controller, isA<VideoFileController>());
    expect(player.controller.source, sampleVideoSource);
    expect(player.controller.value, const MediaPlaybackValue());
    // A clip that starts pauses every other one of the page.
    expect(player.controller.pausesOthers, isTrue);
    expect(
      [for (final track in player.captionTracks) track.label],
      ['English', 'ไทย'],
    );
    for (final track in player.captionTracks) {
      expect(track.cues, isNotEmpty, reason: track.label);
    }
  });

  test(
    'every sample cue ends inside the 20 s clip, the last one at its end',
    () {
      for (final track in sampleCaptionTracks) {
        expect(
          track.cues.map((cue) => cue.end),
          everyElement(lessThanOrEqualTo(const Duration(seconds: 20))),
          reason: track.label,
        );
        expect(
          track.textAt(const Duration(milliseconds: 19900)),
          track.cues.last.text,
          reason: track.label,
        );
      }
    },
  );

  testWidgets("the video player's Variants draw each Figma variant", (
    tester,
  ) async {
    await openStory<StratumVideoPlayer>(
      tester,
      '${_videoPage.fullPath}/${StoryNames.variants}',
      catalog: [_videoPage],
    );
    // The bar of a playing clip leaves on its own.
    // Not a settle: the spinner of a loading clip never rests.
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));

    for (final state in const [
      'NORMAL',
      'LOADING',
      'PLAYING',
      'HOVERED',
      'PAUSED',
      'FAILED',
    ]) {
      for (final style in StratumVideoPlayerStyle.values) {
        for (final size in const [WidgetSize.large, WidgetSize.small]) {
          final figmaStyle = switch (style) {
            StratumVideoPlayerStyle.noControl => 'NO_CONTROL',
            StratumVideoPlayerStyle.faded => 'FADED',
            StratumVideoPlayerStyle.float => 'FLOAT',
          };
          final caption = find.text(
            '🕶️ style=$figmaStyle, 📐 size=${size.name.toUpperCase()}, '
            '🚦 state=$state · 55858:88669',
          );
          final reason = '$figmaStyle ${size.name} $state';
          expect(caption, findsOneWidget, reason: reason);
          final cell = find
              .ancestor(of: caption, matching: find.byType(ColumnLayout))
              .first;
          final found = find.descendant(
            of: cell,
            matching: find.byType(StratumVideoPlayer),
          );
          final player = tester.widget<StratumVideoPlayer>(found);
          expect((player.style, player.size), (style, size), reason: reason);
          final value = player.controller.value;
          final isDrawn = switch (state) {
            'NORMAL' => value == const MediaPlaybackValue(),
            'LOADING' => value.phase == MediaPlaybackPhase.loading,
            'PLAYING' || 'HOVERED' => value.isPlaying,
            'PAUSED' => !value.isPlaying && value.position > Duration.zero,
            _ => value.phase == MediaPlaybackPhase.failed,
          };
          expect(isDrawn, isTrue, reason: '$reason: $value');
          final hasBar =
              style != StratumVideoPlayerStyle.noControl &&
              (state == 'HOVERED' || state == 'PAUSED' || state == 'FAILED');
          expect(_showsBar(tester, found), hasBar, reason: reason);
        }
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets("the video player's Variants show the narrow players and the "
      'small failure box too', (tester) async {
    await openStory<StratumVideoPlayer>(
      tester,
      '${_videoPage.fullPath}/${StoryNames.variants}',
      catalog: [_videoPage],
    );

    Finder cell(String caption) => find.descendant(
      of: find
          .ancestor(of: find.text(caption), matching: find.byType(ColumnLayout))
          .first,
      matching: find.byType(StratumVideoPlayer),
    );
    for (final (caption, style, width) in const [
      (
        'A narrow faded player, whose controls drop',
        StratumVideoPlayerStyle.faded,
        220.0,
      ),
      (
        'A narrow floating player, whose controls drop',
        StratumVideoPlayerStyle.float,
        200.0,
      ),
    ]) {
      final found = cell(caption);
      expect(tester.widget<StratumVideoPlayer>(found).style, style);
      expect(tester.getSize(found).width, width, reason: caption);
    }
    final failed = cell('A failure in a small box');
    expect(tester.getSize(failed), const Size(200, 120));
    expect(
      tester.widget<StratumVideoPlayer>(failed).controller.value.phase,
      MediaPlaybackPhase.failed,
    );
    final loading = tester.widget<StratumVideoPlayer>(
      cell('A poster that loads under its hash'),
    );
    expect(loading.poster, isA<NeverArrivingPicture>());
    expect(loading.thumbHash, isNotNull);
  });

  testWidgets("the video player's Accessibility states draw, a poster still "
      'loading under its hash among them', (tester) async {
    await openStory<StratumVideoPlayer>(
      tester,
      '${_videoPage.fullPath}/${StoryNames.accessibility}/'
      '${StoryNames.highContrast}',
      catalog: [_videoPage],
    );

    final players = _videos(tester);
    expect(
      players.where((p) => p.thumbHash != null && p.poster != null),
      isNotEmpty,
    );
    expect(players.where((p) => p.disabled), isNotEmpty);
    expect(players.where((p) => p.controller.value.isEnded), isNotEmpty);
    expect(
      players.where(
        (p) => p.controller.value.phase == MediaPlaybackPhase.loading,
      ),
      isNotEmpty,
    );
    expect(
      players.where(
        (p) => p.controller.value.phase == MediaPlaybackPhase.failed,
      ),
      isNotEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("the video player's Examples are the doc's four", (tester) async {
    await openScenario<StratumVideoPlayer>(
      tester,
      '${_videoPage.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: [_videoPage],
    );

    expect(
      [
        for (final player in _videos(tester))
          (player.semanticLabel, player.style, player.size, player.portrait),
      ],
      [
        ('Lesson 1', StratumVideoPlayerStyle.float, WidgetSize.large, false),
        ('Story', StratumVideoPlayerStyle.faded, WidgetSize.small, true),
        (
          'Product demo',
          StratumVideoPlayerStyle.noControl,
          WidgetSize.large,
          false,
        ),
        ('Interview', StratumVideoPlayerStyle.faded, WidgetSize.large, false),
      ],
    );
    final interview = _videos(tester).last;
    expect(interview.captionTracks, hasLength(2));
    expect(interview.controller.value.caption, isNotNull);
  });

  testWidgets("no video scene but the Playground makes a file controller, "
      'nor does the Docs preview', (tester) async {
    final paths = [
      for (final story in _videoPage.stories)
        if (story.name != StoryNames.playground) ...[
          if (story.scenarios.isEmpty) '${_videoPage.fullPath}/${story.name}',
          for (final scenario in story.scenarios)
            '${_videoPage.fullPath}/${story.name}/${scenario.name}',
        ],
      _videoPage.docsPath,
    ];
    for (final path in paths) {
      await openStory<StratumVideoPlayer>(tester, path, catalog: [_videoPage]);

      expect(
        _videos(tester).map((player) => player.controller),
        everyElement(isA<SampleVideoController>()),
        reason: path,
      );
    }
  });
}
