import 'dart:io';

import 'package:test/test.dart';

/// The bases a rule's path is relative to: the checked package, two folders
/// above the rule package, and the repository that holds it.
const _bases = ['../..', '../../..'];

/// A whole string literal that is a path under one of [_bases]; a
/// message's closing period is not part of it.
final RegExp _pathLiteral = RegExp(r"'((?:lib|test|tools)/[^'$\s]*?)\.?'");

void main() {
  test('every path the rules name exists', () {
    final sources = [
      File('lib/src/elek_list.dart'),
      ...Directory('lib/src/rules').listSync().whereType<File>(),
    ];
    final paths = {
      for (final source in sources)
        for (final match in _pathLiteral.allMatches(source.readAsStringSync()))
          match.group(1)!,
    };
    // Guards against a scan that stops matching and passes on nothing.
    expect(paths, contains('test/src/leak_tracking.dart'));

    final missing = paths.where(
      (path) => _bases.every(
        (base) =>
            FileSystemEntity.typeSync('$base/$path') ==
            FileSystemEntityType.notFound,
      ),
    );

    expect(missing, isEmpty);
  });
}
