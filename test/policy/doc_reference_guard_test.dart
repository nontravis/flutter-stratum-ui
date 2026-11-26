import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'doc_references.dart';

void main() {
  final root = Directory.current;
  final allowlistFile = File('${root.path}/$docReferenceAllowlistPath');
  final allowlist = allowlistFile.existsSync()
      ? allowlistFile.readAsLinesSync()
      : <String>[];
  final shallow = shallowState(root);
  List<String>? ceiling;
  String? ceilingError;
  try {
    ceiling = allowlistCeiling(root);
  } on AllowlistHistoryException catch (error) {
    ceilingError = error.message;
  }
  final tracked = trackedFiles(root);
  final publicMarkdownNames = {
    for (final path in tracked)
      if (path.endsWith('.md')) path.split('/').last,
  };

  final hitsByPath = <String, List<DocReferenceHit>>{};
  for (final path in tracked) {
    if (docReferenceGuardFiles.contains(path)) continue;
    final text = readText(File('${root.path}/$path'));
    if (text == null) continue;
    final hits = findDocReferences(
      path,
      text,
      publicMarkdownNames: publicMarkdownNames,
    );
    if (hits.isNotEmpty) hitsByPath[path] = hits;
  }

  final allowed = allowlist.toSet();
  final hitsOutsideAllowlist = [
    for (final entry in hitsByPath.entries)
      if (!allowed.contains(entry.key)) ...entry.value,
  ];
  final trackedSet = tracked.toSet();
  final staleAllowlistEntries = [
    for (final path in allowlist)
      if (!trackedSet.contains(path) || !hitsByPath.containsKey(path)) path,
  ];

  group('the doc reference matcher', () {
    test('flags each kind of doc reference', () {
      const flagged = {
        '/// (FO-05 US-05 FR-04)': 'doc id',
        "testWidgets('NFR-U03: one frame', (t) async {});": 'doc id',
        'F-01 US-13': 'doc id',
        "test('fo05/us05/s7: keeps', () {});": 'slash id',
        '[sequences.fo10_cold_restart]': 'slash id',
        "test('s03/inv23: no order', () {});": 'slash id',
        "testWidgets(\n    'R66: an Alt+Down', (t) async {});":
            'scenario label',
        "group('d3 seam 3: a slot', () {});": 'scenario label',
        'see docs/specs/x/USER_STORY.md': 'doc path',
        'tmp/device-round/device-results.md': 'doc path',
        'per SKILL.md:81': 'doc line pointer',
        '`DOMAIN.md` holds it': 'doc file',
        'review-r27.edge.review.md': 'doc file',
        'GNFR row': 'doc file',
        '(spec section 7.3)': 'spec pointer',
        '(spec G21)': 'spec pointer',
        "the plan's rule table": 'spec pointer',
        'Scenarios 16 and 17': 'spec pointer',
        'planned (stratum-control-base)': 'roadmap slug',
        "/// the plan's\n/// rule table": 'spec pointer',
        '/// spec\n/// section 7.3': 'spec pointer',
        '// Scenarios\n// 16': 'spec pointer',
        '/// planned (stratum-\n/// control-base)': 'roadmap slug',
        'void test_us05_keeps() {}': 'slash id',
        'final x_fo10_y = 1;': 'slash id',
        'us05_x': 'slash id',
        'see ../docs/specs/x/': 'doc path',
        'cd ws/docs/prds/': 'doc path',
      };
      for (final MapEntry(key: text, value: rule) in flagged.entries) {
        final hits = findDocReferences(
          'a.dart',
          text,
          publicMarkdownNames: {'README.md', 'SKILL.md'},
        );
        expect(hits.map((hit) => hit.rule), contains(rule), reason: text);
      }
    });

    test('passes text that only looks like a reference', () {
      const clean = [
        "import '../kit/docs/catalog_docs.dart';",
        '* https://developer.mozilla.org/en-US/docs/Web/HTML/Element/base',
        'https://pub.dev/packages/archive',
        'context.theme.space.md, light.border.md, radius.md',
        'README.md, report.md, summary.md, references/setup.md, ../SKILL.md',
        '"resolved": "https://registry.npmjs.org/fast-fifo/-/fast-fifo-1.3.2.tgz"',
        'UTF-8, a spec-level rule',
        "testWidgets('a11y labels read', (t) async {});",
        "test('shows the label', () {});",
        "the plan's\n\n/// rule table",
      ];
      for (final text in clean) {
        expect(
          findDocReferences(
            'a.dart',
            text,
            publicMarkdownNames: {'README.md', 'SKILL.md', 'setup.md'},
          ),
          isEmpty,
          reason: text,
        );
      }
    });

    test('reports the line where a multi-line match starts', () {
      final hits = findDocReferences(
        'a.dart',
        "void main() {\n  testWidgets(\n    'R66: x', (t) async {});\n}",
        publicMarkdownNames: const {},
      );
      expect(hits.single.line, 2);
    });
  });

  group('the tracked files', () {
    late Directory temp;
    late File textFile;
    late File nulFile;
    late File badUtf8File;
    late File link;
    late File missing;

    setUpAll(() {
      temp = Directory.systemTemp.createTempSync('doc_reference_guard_');
      textFile = File('${temp.path}/text.txt')
        ..writeAsStringSync('plain text\n');
      nulFile = File('${temp.path}/nul.bin')
        ..writeAsBytesSync([0x61, 0x00, 0x62]);
      badUtf8File = File('${temp.path}/bad.txt')
        ..writeAsBytesSync([0xC3, 0x28]);
      link = File('${temp.path}/link.txt');
      Link(link.path).createSync(textFile.path);
      missing = File('${temp.path}/never_written.txt');
    });

    tearDownAll(() => temp.deleteSync(recursive: true));

    test('reads only regular text files', () {
      expect(readText(textFile), 'plain text\n');
      expect([
        readText(nulFile),
        readText(badUtf8File),
        readText(link),
        readText(missing),
      ], everyElement(isNull));
    });

    test(
      'every tracked text file outside the allowlist names no private doc',
      () {
        expect(
          hitsOutsideAllowlist,
          isEmpty,
          reason: hitsOutsideAllowlist.join('\n'),
        );
      },
    );

    test('every allowlisted file is tracked and still names a private doc', () {
      expect(
        staleAllowlistEntries,
        isEmpty,
        reason:
            'remove these lines from $docReferenceAllowlistPath:\n'
            '${staleAllowlistEntries.join('\n')}',
      );
    });

    test('the allowlist is sorted and holds each path once', () {
      expect(
        allowlist,
        [
          ...{...allowlist},
        ]..sort(),
      );
    });

    test(
      'the allowlist only shrinks',
      () {
        expect(ceilingError, isNull);
        expect(allowlist.toSet().difference(ceiling!.toSet()), isEmpty);
      },
      skip: shallow == 'true'
          ? 'a shallow clone hides history; a full clone is needed'
          : shallow != 'false'
          ? 'git gave an unknown shallow state: ${shallow ?? 'git failed'}'
          : ceiling == null && ceilingError == null
          ? 'no git history for the allowlist'
          : false,
    );
  });

  group('the allowlist ceiling', () {
    late Directory repo;
    late Directory package;

    void git(List<String> arguments) {
      final result = Process.runSync('git', [
        '-c',
        'user.name=test',
        '-c',
        'user.email=test@example.com',
        '-c',
        'commit.gpgsign=false',
        ...arguments,
      ], workingDirectory: repo.path);
      expect(result.exitCode, 0, reason: '${result.stderr}');
    }

    void commitAllowlist(String content) {
      File('${package.path}/$docReferenceAllowlistPath')
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
      git(['add', '-A']);
      git(['commit', '-m', 'allowlist']);
    }

    setUpAll(() {
      repo = Directory.systemTemp.createTempSync('doc_reference_ceiling_');
      package = Directory('${repo.path}/nested/package')
        ..createSync(recursive: true);
      git(['init', '-q']);
      commitAllowlist('a.dart\nb.dart\n');
      commitAllowlist('a.dart\n');
      commitAllowlist('a.dart\nb.dart\n');
    });

    tearDownAll(() => repo.deleteSync(recursive: true));

    test('keeps only the paths every committed version holds', () {
      final ceiling = allowlistCeiling(package);
      expect(ceiling, ['a.dart']);
      expect({'a.dart', 'b.dart'}.difference(ceiling!.toSet()), {'b.dart'});
    });

    test('reports that a full clone is not shallow', () {
      expect(shallowState(package), 'false');
    });
  });
}
