import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:window_size_check/window_size_check.dart';

const String _probe = 'lib/src/components/probe.dart';

void main() {
  late Directory package;

  setUp(() {
    package = Directory.systemTemp.createTempSync('window_size_check_');
    _writeStubPackage(package.path);
  });

  tearDown(() => package.deleteSync(recursive: true));

  /// Writes [files] into the stub package and returns its hits.
  Future<List<String>> hitsWith(Map<String, String> files) {
    files.forEach((path, content) => _write(package.path, path, content));
    return findWindowSizeHits(package.path);
  }

  group('refuses to pass vacuously', () {
    test(
      'a package whose WindowSize library does not resolve throws',
      () async {
        File(p.join(package.path, '.dart_tool', 'package_config.json'))
            .deleteSync();
        _write(package.path, _probe, '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

bool f(WindowSize w) => w >= WindowSize.desktop;
''');
        await expectLater(
          findWindowSizeHits(package.path),
          throwsA(isA<StateError>()),
        );
      },
    );

    test('a package with no component folder throws', () async {
      await expectLater(
        findWindowSizeHits(package.path),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('order rule', () {
    test('a WindowSize order comparison is a hit with its label', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

bool f(WindowSize w) => w >= WindowSize.desktop;
''',
      });
      expect(hits, [
        '$_probe:3: order comparison w >= WindowSize.desktop (order rule)',
      ]);
    });

    test('an order comparison through the barrel import is a hit', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/src.dart';

bool f(WindowSize w) => w >= WindowSize.desktop;
''',
      });
      expect(hits, [_hitAt(3, 'order comparison', 'order rule')]);
    });

    test('an order comparison by .index is a hit', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

bool f(WindowSize w) => w.index >= WindowSize.desktop.index;
''',
      });
      expect(hits, [_hitAt(3, 'order comparison', 'order rule')]);
    });

    test('a WidgetSize order comparison passes', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

bool f(WidgetSize size) => size >= WidgetSize.large;
''',
      });
      expect(hits, isEmpty);
    });

    test(
      'app code outside the component tree may compare window sizes',
      () async {
        final hits = await hitsWith({
          'lib/src/application/probe.dart': '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

bool f(WindowSize w) => w >= WindowSize.desktop;
''',
          _probe: 'int one() => 1;\n',
        });
        expect(hits, isEmpty);
      },
    );

    test('an order comparison through a typedef of WindowSize is a hit, '
        'of WidgetSize passes', () async {
      const importer = 'lib/src/components/importer.dart';
      const comparison = '''
import 'alias.dart';

bool f(ProbeSize a, ProbeSize b) => a >= b;
''';
      final windowHits = await hitsWith({
        'lib/src/components/alias.dart': '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

typedef ProbeSize = WindowSize;
''',
        importer: comparison,
      });
      final widgetHits = await hitsWith({
        'lib/src/components/alias.dart': '''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

typedef ProbeSize = WidgetSize;
''',
      });
      expect(windowHits, ['$importer:3: order comparison a >= b (order rule)']);
      expect(widgetHits, isEmpty);
    });

    test('a switch over WindowSize with a _ case is a hit', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

String f(WindowSize w) => switch (w) {
      WindowSize.watch => 'watch',
      WindowSize.mobile => 'mobile',
      _ => 'other',
    };
''',
      });
      expect(hits, [_hitAt(3, 'catch-all switch', 'order rule')]);
    });

    test('a catch-all switch through the barrel import is a hit', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/src.dart';

String f(WindowSize w) => switch (w) {
      WindowSize.watch => 'watch',
      _ => 'other',
    };
''',
      });
      expect(hits, [_hitAt(3, 'catch-all switch', 'order rule')]);
    });

    test('a switch statement over WindowSize with default is a hit', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

String f(WindowSize w) {
  switch (w) {
    case WindowSize.watch:
      return 'watch';
    default:
      return 'other';
  }
}
''',
      });
      expect(hits, [_hitAt(4, 'catch-all switch', 'order rule')]);
    });
  });

  group('size table rule', () {
    test(
      'a WindowSize conditional yielding a number is a hit with its label',
      () async {
        final hits = await hitsWith({
          _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

double f(WindowSize w) => w == WindowSize.desktop ? 1 : 2;
''',
        });
        expect(hits, [
          '$_probe:3: size-to-number w == WindowSize.desktop ? 1 : 2 '
              '(size table rule)',
        ]);
      },
    );

    test('a size-to-number conditional through the barrel is a hit', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/src.dart';

double f(WindowSize w) => w == WindowSize.desktop ? 1 : 2;
''',
      });
      expect(hits, [_hitAt(3, 'size-to-number', 'size table rule')]);
    });

    for (final (form, line, source) in [
      (
        'a switch expression',
        3,
        '''
double f(WindowSize w) => switch (w) {
      WindowSize.watch || WindowSize.mobile => 8,
      WindowSize.tablet || WindowSize.desktop || WindowSize.bigDesktop => 16,
    };
''',
      ),
      (
        'a switch statement',
        4,
        '''
double f(WindowSize w) {
  switch (w) {
    case WindowSize.watch:
    case WindowSize.mobile:
      return 8;
    case WindowSize.tablet:
    case WindowSize.desktop:
    case WindowSize.bigDesktop:
      return 16;
  }
}
''',
      ),
      (
        'a map literal',
        3,
        '''
const space = {
  WindowSize.watch: 8.0,
  WindowSize.mobile: 8.0,
  WindowSize.tablet: 16.0,
  WindowSize.desktop: 32.0,
  WindowSize.bigDesktop: 32.0,
};
''',
      ),
      (
        'an if chain, once at its head,',
        4,
        '''
double f(WindowSize w) {
  if (w == WindowSize.desktop) {
    return 32;
  } else if (w == WindowSize.tablet) {
    return 24;
  }
  return 16;
}
''',
      ),
    ]) {
      test('$form that maps a WindowSize to a number is a hit', () async {
        final hits = await hitsWith({_probe: '$_windowImport\n$source'});
        expect(hits, [_hitAt(line, 'size-to-number', 'size table rule')]);
      });
    }

    test('a WidgetSize switch mapping every size to a number passes', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

double side(WidgetSize s) => switch (s) {
      WidgetSize.extraTiny => 8,
      WidgetSize.tiny => 12,
      WidgetSize.small => 16,
      WidgetSize.medium => 20,
      WidgetSize.large => 24,
      WidgetSize.huge => 32,
      WidgetSize.extraHuge => 40,
    };
''',
      });
      expect(hits, isEmpty);
    });

    test('a map literal, switch statement, or if chain mapping a size to text '
        'passes', () async {
      final hits = await hitsWith({
        _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

const names = {WindowSize.watch: 'watch', WindowSize.mobile: 'mobile'};

String f(WidgetSize s) {
  switch (s) {
    case WidgetSize.tiny:
      return 'tiny';
    default:
      return 'other';
  }
}

String g(WindowSize w) {
  if (w == WindowSize.desktop) return 'desktop';
  return 'other';
}
''',
      });
      expect(hits, isEmpty);
    });

    test(
      'a number returned by a closure inside a size branch passes',
      () async {
        final hits = await hitsWith({
          _probe: '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

String f(WindowSize w) {
  if (w == WindowSize.desktop) {
    final double Function() read = () {
      return 1;
    };
    return '\${read()}';
  }
  return 'other';
}
''',
        });
        expect(hits, isEmpty);
      },
    );
  });
}

const String _windowImport =
    "import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';\n";

/// Matches one hit of [kind] under [rule] at [line] of the probe file.
Matcher _hitAt(int line, String kind, String rule) =>
    allOf(startsWith('$_probe:$line: $kind '), endsWith('($rule)'));

void _write(String root, String path, String content) {
  File(p.join(root, path))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(content);
}

/// Writes a package named `flutter_stratum_ui` with stub size enums at their
/// real library paths and a barrel exporting both.
void _writeStubPackage(String root) {
  _write(root, 'pubspec.yaml', '''
name: flutter_stratum_ui
environment:
  sdk: ^3.14.0
''');
  _write(root, '.dart_tool/package_config.json', '''
{
  "configVersion": 2,
  "packages": [
    {
      "name": "flutter_stratum_ui",
      "rootUri": "../",
      "packageUri": "lib/",
      "languageVersion": "3.14"
    }
  ]
}
''');
  _write(root, 'lib/src/themes/constant/window_size.dart', '''
enum WindowSize {
  watch,
  mobile,
  tablet,
  desktop,
  bigDesktop;

  bool operator <(WindowSize other) => index < other.index;

  bool operator <=(WindowSize other) => index <= other.index;

  bool operator >(WindowSize other) => index > other.index;

  bool operator >=(WindowSize other) => index >= other.index;
}
''');
  _write(root, 'lib/src/themes/constant/widget_size.dart', '''
enum WidgetSize {
  extraTiny,
  tiny,
  small,
  medium,
  large,
  huge,
  extraHuge;

  bool operator >=(WidgetSize other) => index >= other.index;
}
''');
  _write(root, 'lib/src/src.dart', '''
export 'themes/constant/widget_size.dart';
export 'themes/constant/window_size.dart';
''');
}
