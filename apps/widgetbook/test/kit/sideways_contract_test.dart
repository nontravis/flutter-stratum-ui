import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Where a sideways scroll of a page's own is right: the pages about scrolling
/// itself, the code view of a Docs page, and the kit widget that replaces it.
const _exempt = [
  'lib/foundation/layout_primitives/',
  'lib/control/scrollbar.stories.dart',
  'lib/kit/docs/',
  'lib/kit/sideways_sample.dart',
  // The Scroll knob presets of the layout pages.
  'lib/layout/layout_page.dart',
];

/// The argument text of each call to [name] in [source].
Iterable<String> _calls(String source, String name) sync* {
  for (final match in RegExp('\\b$name\\(').allMatches(source)) {
    var depth = 1;
    var end = match.end;
    for (; depth > 0 && end < source.length; end++) {
      if (source[end] == '(') depth++;
      if (source[end] == ')') depth--;
    }
    yield source.substring(match.end, end);
  }
}

/// Whether [arguments] passes `scroll` itself, not through a nested call.
bool _scrolls(String arguments) {
  var outer = arguments;
  final nested = RegExp(r'[\(\[\{][^\(\)\[\]\{\}]*[\)\]\}]');
  while (nested.hasMatch(outer)) {
    outer = outer.replaceAll(nested, '');
  }
  return RegExp(r'\bscroll:').hasMatch(outer);
}

bool _drawsSideways(String source) =>
    source.contains('scrollDirection: Axis.horizontal') ||
    _calls(source, 'Scroll').any((call) => call.contains('Axis.horizontal')) ||
    _calls(source, 'RowLayout').any(_scrolls);

void main() {
  test('no story page scrolls sideways by hand, which draws a scrollbar over '
      'its sample on a desktop', () {
    final pages = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.endsWith('.g.dart') &&
            !_exempt.any(file.path.startsWith) &&
            _drawsSideways(file.readAsStringSync()))
          file.path,
    ];

    expect(pages, isEmpty, reason: 'use SidewaysSample in $pages');
  });
}
