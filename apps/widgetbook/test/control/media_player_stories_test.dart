import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/inline_audio_player.stories.dart';
import 'package:stratum_ui_widgetbook/control/media_player_presets.dart';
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

List<StratumInlineAudioPlayer> _players(WidgetTester tester) => tester
    .widgetList<StratumInlineAudioPlayer>(find.byType(StratumInlineAudioPlayer))
    .toList();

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
}
