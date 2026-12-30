/// The one file under `lib/` that may import the video engine.
const videoEngineFile = 'lib/src/video_engine.dart';

/// An `import` or `export` directive, read to its `;` across lines.
final _directive = RegExp(r'^[ \t]*(?:import|export)\b[^;]*;', multiLine: true);

/// A string, or a comment as group 1; strings come first in one scan, so that a
/// `//` inside one starts no comment.
final _stringOrComment = RegExp(
  [
    r"r'[^'\n]*'",
    r'r"[^"\n]*"',
    r"'''[\s\S]*?'''",
    r'"""[\s\S]*?"""',
    r"'(?:\\.|[^'\\\n])*'",
    r'"(?:\\.|[^"\\\n])*"',
    r'(//[^\n]*|/\*[\s\S]*?\*/)',
  ].join('|'),
);

/// The video engine imports the SDK's Material, so its names are taken one by
/// one.
final _videoEngine = RegExp('''['"]package:video_player/''');
final _sdkDesign = RegExp(
  r'''['"]package:flutter/(?:material|cupertino)\.dart['"]''',
);
final _showList = RegExp(r'\bshow\b');

/// One line per import in [sources], keyed by path, that breaks a rule.
List<String> engineImportProblems(Map<String, String> sources) => [
  for (final MapEntry(key: path, value: source) in sources.entries)
    for (final match in _directive.allMatches(_withoutComments(source)))
      ..._problems(path, match[0]!),
];

String _withoutComments(String source) => source.replaceAllMapped(
  _stringOrComment,
  (match) => match[1] == null ? match[0]! : ' ',
);

List<String> _problems(String path, String directive) {
  final line = directive.trim().replaceAll(RegExp(r'\s+'), ' ');
  return [
    if (_videoEngine.hasMatch(directive)) ...[
      if (path != videoEngineFile)
        '$path: only $videoEngineFile may import the video engine: $line'
      else if (!_showList.hasMatch(directive))
        '$path: the video engine needs a show list: $line',
    ],
    if (_sdkDesign.hasMatch(directive))
      '$path: take material_ui or cupertino_ui, not the SDK library: $line',
  ];
}
