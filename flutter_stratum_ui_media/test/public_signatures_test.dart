@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The names of the engines' types.
final _engineType = RegExp(
  r'\b(?:VideoPlayer\w*|VideoViewType|VideoViewOptions|VideoEvent\w*'
  r'|DataSource\w*|Audio(?:Player|Cache|Context|Source|Session)\w*'
  r'|Wakelock\w*|VideoEngine)\b',
);

final _comment = RegExp(r'//[^\n]*');
final _string = RegExp(r"'(?:\\.|[^'\\\n])*'");

/// Each declaration at the top of [source] or of its public classes, as far as
/// its body; a private one is left out.
List<String> publicSignatures(String source) {
  final code = source.replaceAll(_comment, '').replaceAll(_string, "''");
  final signatures = <String>[];
  var text = StringBuffer();
  var braces = 0;
  var parens = 0;
  var isPrivateType = false;
  var isAssigned = false;

  void end() {
    final signature = text.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    text = StringBuffer();
    isAssigned = false;
    if (signature.isEmpty || isPrivateType && braces == 1) return;
    if (signature.startsWith('import ') || signature.startsWith('export ')) {
      return;
    }
    // The name is the last word before the parameters or the value.
    final name = RegExp(r'([\w.]+)\s*(?:<[^()]*>)?\s*(?:\(|=|$)')
        .firstMatch(signature.replaceAll(RegExp(r'^@\w+(?:\([^)]*\))? '), ''))
        ?.group(1);
    if (name != null && name.split('.').last.startsWith('_')) return;
    signatures.add(signature);
  }

  for (final char in code.split('')) {
    if (char == '(') parens++;
    if (char == ')') parens--;
    final isDeclaring = braces < 2;
    if (char == '{' && parens == 0) {
      if (braces == 0) {
        final header = text.toString();
        isPrivateType = RegExp(r'\b(?:class|mixin|enum)\s+_').hasMatch(header);
        end();
      } else if (braces == 1) {
        end();
      }
      braces++;
    } else if (char == '}' && parens == 0) {
      braces--;
      text = StringBuffer();
      isAssigned = false;
    } else if (char == ';' && parens == 0) {
      if (isDeclaring) end();
    } else if (isDeclaring && !isAssigned) {
      text.write(char);
      final written = text.toString();
      if (parens == 0 &&
          (written.endsWith('=>') ||
              RegExp(r'[^=<>!]=\s$').hasMatch(written))) {
        end();
        isAssigned = true;
      }
    }
  }
  return signatures;
}

List<String> engineTypesIn(String source) => [
  for (final signature in publicSignatures(source))
    if (_engineType.hasMatch(signature)) signature,
];

void main() {
  test('a public member, parameter, or return of an engine type is named', () {
    const source = '''
class VideoFileController extends VideoPlaybackController {
  VideoPlayerController? engine;
  static AudioCache cache = AudioCache();
  Future<void> attach(
    int id, {
    VideoPlayerOptions? options,
  }) async {}
  VideoEngine get inner => _inner!;
}
''';

    expect(engineTypesIn(source), hasLength(4));
  });

  test('a private member or a body does not count', () {
    const source = '''
class VideoFileController extends VideoPlaybackController {
  VideoPlayerController? _engine;
  VideoEngine? _open(VideoPlayerOptions options) => null;
  Widget build() {
    final player = VideoPlayer(_engine!);
    return player;
  }
  final List<String> names = [describe(AudioPlayer)];
}
class _Inner {
  AudioPlayer? player;
}
''';

    expect(engineTypesIn(source), isEmpty);
  });

  test("no public signature of the package names an engine's type", () {
    final barrel = File('lib/flutter_stratum_ui_media.dart');
    final exported = [
      for (final match in RegExp(
        "export '(src/[^']+)'",
      ).allMatches(barrel.readAsStringSync()))
        File('lib/${match[1]}'),
    ];

    expect(
      exported.map((f) => f.path),
      contains('lib/src/video_file_controller.dart'),
    );
    expect([
      for (final file in exported) ...engineTypesIn(file.readAsStringSync()),
    ], isEmpty);
  });
}
