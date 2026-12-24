import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Gives each test of the file a system temporary folder of its own.
///
/// The actions list that folder before they copy a file. The machine's own one
/// can hold thousands of entries, more than a widget test pumps through, and
/// test files that run beside each other would remove each other's copies.
void useOwnTempFolder() {
  late Directory folder;
  IOOverrides? outer;

  setUp(() {
    outer = IOOverrides.current;
    folder = Directory.systemTemp.createTempSync('media_actions_test');
    IOOverrides.global = _OwnTempFolder(folder);
  });

  tearDown(() {
    IOOverrides.global = outer;
    folder.deleteSync(recursive: true);
  });
}

final class _OwnTempFolder extends IOOverrides {
  new(this._folder);

  final Directory _folder;

  @override
  Directory getSystemTempDirectory() => _folder;
}
