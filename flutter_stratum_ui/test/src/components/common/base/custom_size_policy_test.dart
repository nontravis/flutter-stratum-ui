@Tags(['guard'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _componentsRoot = 'lib/src/components';
const String _entryBarrel = '$_componentsRoot/components.dart';

/// Classes that take no `size` yet still take a custom size.
const Set<String> _customSizeOnlyClasses = {
  'StratumLargeShortcut',
  'StratumLargeShortcutGroup',
};

/// Labeled, card, and group rows of the Checkbox, Radio, and Toggle take no
/// custom size; their `size` picks the inner control's step or the text size
/// only. A tile is square and takes one `customSize`.
const Set<String> _noCustomSizeClasses = {
  'StratumLeftCheckbox',
  'StratumRightCheckbox',
  'StratumCheckboxCard',
  'StratumCheckboxGroup',
  'StratumLeftRadio',
  'StratumRadioCard',
  'StratumRadioGroup',
  'StratumRightRadio',
  'StratumLeftToggle',
  'StratumRightToggle',
  'StratumCardToggle',
  'StratumToggleGroup',
};

/// Classes whose `customSize` sets the side of an inner mark, not the box:
/// they forward it to the height only, and the row keeps the parent's width.
const Set<String> _markSideClasses = {'StratumSteps'};

/// Classes that take `customHeight` alone: their width fills the parent, hugs
/// the content, or follows the artwork's aspect, so a custom width has no use.
const Set<String> _heightOnlyClasses = {
  'StratumSocialButton',
  'StratumConnectWalletButton',
  'StratumAppStoreButton',
  'StratumFile',
};

final RegExp _exportLine = RegExp(
  r'''^export\s+['"]([^'"]+)['"]''',
  multiLine: true,
);
final RegExp _baseWidgetClass = RegExp(
  r'^(?:abstract\s+|final\s+|base\s+)*class\s+(\w+)(?:<[^>{]*>)?\s+extends\s+Stratum(?:Stateless|Stateful)Widget\b',
  multiLine: true,
);
final RegExp _forwardsSize = RegExp(
  r'super\.size\b|\bsuper\s*\([^;{]*?\bsize\s*:',
);

/// A square or round component: it stores its own `customSize`.
final RegExp _takesSquareSize = RegExp(r'\bthis\.customSize\b');
final RegExp _squareSetsWidth = RegExp(
  r'\bsuper\s*\([^;{]*?\bcustomWidth\s*:\s*customSize\b',
);
final RegExp _squareSetsHeight = RegExp(
  r'\bsuper\s*\([^;{]*?\bcustomHeight\s*:\s*customSize\b',
);
final RegExp _forwardsCustomHeight = RegExp(
  r'super\.customHeight\b|\bsuper\s*\([^;{]*?\bcustomHeight\s*:',
);
final RegExp _forwardsCustomWidth = RegExp(
  r'super\.customWidth\b|\bsuper\s*\([^;{]*?\bcustomWidth\s*:',
);

/// A line that opens a member of a class, or closes the class.
final RegExp _memberStart = RegExp(r'^(?:  [A-Za-z@]|\S)');

final RegExp _lineComment = RegExp('//.*');
const String _selfPackage = 'package:flutter_stratum_ui/';
final RegExp _topLevelClass = RegExp(
  r'^(?:abstract\s+|final\s+|base\s+|sealed\s+)*class\s',
  multiLine: true,
);

String? _stripComments(String? source) => source?.replaceAll(_lineComment, '');

/// Collects every file reachable from [entry] through `export` lines that
/// stay inside the components tree.
Set<String> exportedFiles(Map<String, String> sources, String entry) {
  final seen = <String>{};
  final pending = [entry];
  while (pending.isNotEmpty) {
    final path = pending.removeLast();
    final source = _stripComments(sources[path]);
    if (source == null || !seen.add(path)) continue;
    for (final match in _exportLine.allMatches(source)) {
      final target = match.group(1)!;
      final String resolved;
      if (target.startsWith(_selfPackage)) {
        resolved = 'lib/${target.substring(_selfPackage.length)}';
      } else if (target.contains(':')) {
        continue;
      } else {
        resolved = Uri.parse(path).resolve(target).path;
      }
      if (resolved.startsWith(_componentsRoot)) pending.add(resolved);
    }
  }
  return seen;
}

/// Whether the constructor [segment] hands its custom size to the base: a
/// square component's `customSize` to both axes, a free-size one's
/// `customWidth` and `customHeight`.
///
/// A mark-side class of [_markSideClasses] hands its `customSize` to the
/// height alone, and a class of [_heightOnlyClasses] its `customHeight`.
bool _forwardsCustomSize(String name, String segment) {
  if (_markSideClasses.contains(name)) {
    return _takesSquareSize.hasMatch(segment) &&
        _squareSetsHeight.hasMatch(segment);
  }
  if (_heightOnlyClasses.contains(name)) {
    return _forwardsCustomHeight.hasMatch(segment);
  }
  return _takesSquareSize.hasMatch(segment)
      ? _squareSetsWidth.hasMatch(segment) &&
            _squareSetsHeight.hasMatch(segment)
      : _forwardsCustomHeight.hasMatch(segment) &&
            _forwardsCustomWidth.hasMatch(segment);
}

/// The text of each constructor of class [name] in [body], keyed by its name
/// (empty for the unnamed one): from its first line to the line before the
/// next member at the class's indent. The whole [body] under the unnamed key
/// when no constructor is found.
Map<String, String> _constructorsOf(String name, String body) {
  final header = RegExp(
    r'^  (?:const\s+)?(?:factory(?:\s+(?:new|NAME))?|new|NAME)(?:\.(\w+))?\s*\('
        .replaceAll('NAME', RegExp.escape(name)),
  );
  final lines = body.split('\n');
  final constructors = <String, String>{};
  for (var index = 0; index < lines.length; index++) {
    final match = header.firstMatch(lines[index]);
    if (match == null) continue;
    var end = index + 1;
    while (end < lines.length && !_memberStart.hasMatch(lines[end])) {
      end++;
    }
    constructors[match.group(1) ?? ''] = lines.sublist(index, end).join('\n');
  }
  return constructors.isEmpty ? {'': body} : constructors;
}

/// The key of the constructor of class [name] that [segment] hands over to
/// (`: this(...)`, `: this.other(...)`, or a factory returning one), or null
/// when it hands over to none.
String? _redirectTarget(String name, String segment) {
  final match = RegExp(
    r'(?::\s*this|(?:=>|=)\s*(?:const\s+)?NAME)(?:\.(\w+))?\s*[(;]'.replaceAll(
      'NAME',
      RegExp.escape(name),
    ),
  ).firstMatch(segment);
  return match == null ? null : match.group(1) ?? '';
}

/// Whether the constructor [key] forwards the custom size, following a
/// redirect to the constructor that does the work, private ones included.
bool _constructorForwards(
  String name,
  Map<String, String> constructors,
  String key,
  Set<String> seen,
) {
  final segment = constructors[key]!;
  final target = _redirectTarget(name, segment);
  if (target == null) return _forwardsCustomSize(name, segment);
  if (!constructors.containsKey(target) || !seen.add(key)) return true;
  return _constructorForwards(name, constructors, target, seen);
}

/// Whether every public constructor of class [name] forwards the custom size.
bool _publicConstructorsForward(String name, String body) {
  final constructors = _constructorsOf(name, body);
  return constructors.keys
      .where((key) => !key.startsWith('_'))
      .every((key) => _constructorForwards(name, constructors, key, {}));
}

/// Lists the exported sized components that drop their custom size.
List<String> missingCustomSize(Map<String, String> sources, String entry) {
  final hits = <String>[];
  for (final path in exportedFiles(sources, entry)) {
    final source = _stripComments(sources[path])!;
    final starts = _topLevelClass
        .allMatches(source)
        .map((m) => m.start)
        .toList();
    for (final match in _baseWidgetClass.allMatches(source)) {
      final next = starts.where((start) => start > match.start);
      final body = source.substring(
        match.start,
        next.isEmpty ? source.length : next.first,
      );
      final name = match.group(1)!;
      if (_noCustomSizeClasses.contains(name)) continue;
      final forwardsSize = _forwardsSize.hasMatch(body);
      if ((forwardsSize || _customSizeOnlyClasses.contains(name)) &&
          !_publicConstructorsForward(name, body)) {
        hits.add('$path: $name');
      }
    }
  }
  return hits;
}

Map<String, String> _readComponentTree() => {
  for (final file in Directory(_componentsRoot).listSync(recursive: true))
    if (file is File && file.path.endsWith('.dart'))
      file.path: file.readAsStringSync(),
};

/// A free-size component that forwards `customWidth` when [customWidth] and
/// `customHeight` when [customHeight].
String _sized(
  String name, {
  required bool customHeight,
  bool customWidth = true,
}) =>
    '''
class $name extends StratumStatelessWidget {
  const $name({
    super.size,
    ${customWidth ? 'super.customWidth,' : ''}
    ${customHeight ? 'super.customHeight,' : ''}
  });
}
''';

/// A square component whose `customSize` reaches the base axes [axes].
String _square(String name, {required List<String> axes}) =>
    '''
class $name extends StratumStatelessWidget {
  const $name({
    super.size,
    this.customSize,
  }) : super(${axes.map((axis) => '$axis: customSize').join(', ')});

  final double? customSize;
}
''';

void main() {
  test('an exported free-size component without customHeight is reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': _sized(
        'StratumThing',
        customHeight: false,
      ),
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('an exported free-size component forwarding both axes passes', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': _sized('StratumThing', customHeight: true),
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test('an exported free-size component forwarding customHeight alone is '
      'reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': _sized(
        'StratumThing',
        customHeight: true,
        customWidth: false,
      ),
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('an exported free-size component forwarding customWidth alone is '
      'reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': _sized(
        'StratumThing',
        customHeight: false,
      ),
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('a square component whose customSize reaches both axes passes', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': _square(
        'StratumThing',
        axes: ['customWidth', 'customHeight'],
      ),
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  for (final axis in ['customWidth', 'customHeight']) {
    test('a square component whose customSize reaches only $axis '
        'is reported', () {
      final hits = missingCustomSize({
        _entryBarrel: "export 'thing.dart';",
        '$_componentsRoot/thing.dart': _square('StratumThing', axes: [axis]),
      }, _entryBarrel);
      expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
    });
  }

  test('a free-size component whose second constructor drops an axis is '
      'reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new.compact({super.size, super.customHeight});
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('a square component whose second constructor reaches one axis is '
      'reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, this.customSize})
    : super(customWidth: customSize, customHeight: customSize);

  const new.decorative({super.size, this.customSize})
    : super(customWidth: customSize);

  final double? customSize;
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('a component whose constructors all forward both axes passes, a '
      'private one and a redirecting one aside', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new.wide({super.size}) : this(customWidth: 400, customHeight: 40);

  const new._({super.size});
}
''',
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test('a const factory constructor that drops an axis is reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const factory StratumThing.compact({double? customHeight}) = _Compact;
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('a public constructor redirecting to a private one that drops an '
      'axis is reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new.wide({super.size}) : this._(width: 400);

  const new._({super.size, super.customHeight});
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('a public constructor redirecting to a private one that forwards '
      'both axes passes', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new.wide({super.size}) : this._(width: 400);

  const new._({super.size, super.customWidth, super.customHeight});
}
''',
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test('a factory delegating to a constructor that forwards both axes '
      'passes', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  factory StratumThing.wide() => StratumThing(customWidth: 400);
}
''',
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test('a sized component in a file no barrel exports is not reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'other.dart';",
      '$_componentsRoot/other.dart': 'class Other {}',
      '$_componentsRoot/internal.dart': _sized('Internal', customHeight: false),
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test('a component exported through a nested barrel is reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'group/group.dart';",
      '$_componentsRoot/group/group.dart': "export 'deep/thing.dart';",
      '$_componentsRoot/group/deep/thing.dart': _sized(
        'StratumThing',
        customHeight: false,
      ),
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/group/deep/thing.dart: StratumThing']);
  });

  test('a large shortcut with no customHeight is reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'large.dart';",
      '$_componentsRoot/large.dart': '''
class StratumLargeShortcut extends StratumStatelessWidget {
  const StratumLargeShortcut({super.key});
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/large.dart: StratumLargeShortcut']);
  });

  test('a large shortcut group forwarding both axes passes', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'large.dart';",
      '$_componentsRoot/large.dart': '''
class StratumLargeShortcutGroup extends StratumStatelessWidget {
  const StratumLargeShortcutGroup({
    super.key,
    super.customWidth,
    super.customHeight,
  });
}
''',
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test('only the class that drops its custom size is reported in a shared '
      'file', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'pair.dart';",
      '$_componentsRoot/pair.dart':
          '${_sized('StratumGood', customHeight: true)}\n'
          '${_sized('StratumBad', customHeight: false)}',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/pair.dart: StratumBad']);
  });

  test(
    'a component reached only through a package self-export is reported',
    () {
      final hits = missingCustomSize({
        _entryBarrel:
            "export 'package:flutter_stratum_ui/src/components/thing.dart';",
        '$_componentsRoot/thing.dart': _sized(
          'StratumThing',
          customHeight: false,
        ),
      }, _entryBarrel);
      expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
    },
  );

  test('an export of another package is not followed', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'package:other/src/components/thing.dart';",
      '$_componentsRoot/thing.dart': _sized(
        'StratumThing',
        customHeight: false,
      ),
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test(
    'a size forwarded through super(size:) without customHeight is reported',
    () {
      final hits = missingCustomSize({
        _entryBarrel: "export 'thing.dart';",
        '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({WidgetSize? size}) : super(size: size);
}
''',
      }, _entryBarrel);
      expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
    },
  );

  test('a generic sized component without customHeight is reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing<T> extends StratumStatelessWidget {
  const StratumThing({super.size});
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('a mark-side class forwarding customSize to the height passes', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumSteps extends StratumStatelessWidget {
  const StratumSteps({super.size, this.customSize})
    : super(customHeight: customSize);

  final double? customSize;
}
''',
    }, _entryBarrel);
    expect(hits, isEmpty);
  });

  test('a mark-side class forwarding no custom size is reported', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumSteps extends StratumStatelessWidget {
  const StratumSteps({super.size, this.customSize});

  final double? customSize;
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumSteps']);
  });
  for (final (forwards, expected) in [
    ('super.customHeight,', <String>[]),
    ('', ['$_componentsRoot/thing.dart: StratumAppStoreButton']),
  ]) {
    test('a height-only class passes only when it forwards customHeight '
        '(${forwards.isEmpty ? 'none' : forwards})', () {
      final hits = missingCustomSize({
        _entryBarrel: "export 'thing.dart';",
        '$_componentsRoot/thing.dart':
            '''
class StratumAppStoreButton extends StratumStatelessWidget {
  const StratumAppStoreButton({super.size, $forwards});
}
''',
      }, _entryBarrel);
      expect(hits, expected);
    });
  }

  test('a customHeight named only in a comment does not count', () {
    final hits = missingCustomSize({
      _entryBarrel: "export 'thing.dart';",
      '$_componentsRoot/thing.dart': '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({
    super.size,
    // super.customHeight,
  });
}
''',
    }, _entryBarrel);
    expect(hits, ['$_componentsRoot/thing.dart: StratumThing']);
  });

  test('every exported sized component takes its custom size', () {
    final tree = _readComponentTree();
    final exported = exportedFiles(tree, _entryBarrel);
    expect(
      exported,
      contains('$_componentsRoot/display/badge_tag/tag.dart'),
      reason: 'the barrel walk lost the component tree',
    );
    final hits = missingCustomSize(tree, _entryBarrel);
    expect(
      hits,
      isEmpty,
      reason:
          'exported sized components without their custom size:\n'
          '${hits.join('\n')}',
    );
  });
}
