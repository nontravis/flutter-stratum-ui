import 'package:stratum_lint/src/stratum_file.dart';
import 'package:test/test.dart';

void main() {
  test(
    'a file of the package is a library file with a package-relative path',
    () {
      final file = StratumFile.at(
        packageRoot: '/r/flutter_stratum_ui',
        filePath: '/r/flutter_stratum_ui/lib/src/a.dart',
      )!;
      expect(file.app, StratumApp.library);
      expect(file.path, 'lib/src/a.dart');
      expect(file.isLib, isTrue);
      expect(file.isTest, isFalse);
    },
  );
  test('the catalog and the example app are told apart by their root', () {
    expect(
      StratumFile.at(
        packageRoot: '/r/apps/widgetbook',
        filePath: '/r/apps/widgetbook/test/a_test.dart',
      )!.app,
      StratumApp.widgetbook,
    );
    expect(
      StratumFile.at(
        packageRoot: '/r/apps/example',
        filePath: '/r/apps/example/lib/a.dart',
      )!.app,
      StratumApp.example,
    );
  });
  test('a test file is a test file', () {
    expect(
      StratumFile.at(
        packageRoot: '/r/p',
        filePath: '/r/p/test/a_test.dart',
      )!.isTest,
      isTrue,
    );
  });
  test('a Windows path is read as posix', () {
    expect(
      StratumFile.at(
        packageRoot: r'C:\r\p',
        filePath: r'C:\r\p\lib\a.dart',
      )!.path,
      'lib/a.dart',
    );
  });
  test('a file outside the package root has no StratumFile', () {
    expect(
      StratumFile.at(packageRoot: '/r/p', filePath: '/r/q/lib/a.dart'),
      isNull,
    );
  });
}
