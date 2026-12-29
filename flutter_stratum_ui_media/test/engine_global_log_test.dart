// A bundled run shares its isolate with other files, whose players would be the
// first ones. A tag keeps this file out of the bundle.
@Tags(['own-isolate'])
library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

class _LoggingGlobalPlatform extends FakeGlobalAudioPlatform {
  final events = StreamController<GlobalAudioEvent>.broadcast();

  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => events.stream;
}

// The engine listens to its global log once, so this file holds one test.
void main() {
  testWidgets("a first player with a web address leaves the engine's global "
      'log heard', (tester) async {
    installFakes();
    final global = _LoggingGlobalPlatform();
    GlobalAudioplayersPlatformInterface.instance = global;
    AudioLogger.logLevel = AudioLogLevel.info;
    final lines = <String>[];

    await runZoned(
      () async {
        final controller = AudioFileController(
          MediaSource.network(Uri.parse('https://a.test/x.mp3')),
        );
        await controller.load();
        global.events.add(
          const GlobalAudioEvent(
            eventType: GlobalAudioEventType.log,
            logMessage: 'from the engine',
          ),
        );
        await tester.pump();
        controller.dispose();
        await tester.pump();
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => lines.add(line),
      ),
    );
    AudioLogger.logLevel = AudioLogLevel.none;

    expect(lines.join(), contains('from the engine'));
  });
}
