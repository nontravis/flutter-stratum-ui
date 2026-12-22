import 'dart:async';
import 'dart:convert';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:build/build.dart';
import 'package:dart_style/dart_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/builder/usage_builder.dart';
import 'package:stratum_ui_widgetbook/builder/usage_source.dart';

const _stories = 'sample.stories.dart';

String _part(String source) => usagePart(source, storiesFileName: _stories)!;

/// The string the first generated `code:` literal evaluates to.
String _codeOf(String part) {
  final finder = _FirstStringFinder();
  parseString(content: part).unit.accept(finder);
  return finder.first!;
}

final class _FirstStringFinder extends RecursiveAstVisitor<void> {
  String? first;

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    if (node.thisOrAncestorOfType<Directive>() != null) return;
    first ??= node.value;
  }
}

final class _FakeBuildStep implements BuildStep {
  _FakeBuildStep(this.inputId, this.contents);

  @override
  final AssetId inputId;
  final String contents;
  final written = <AssetId, String>{};

  @override
  Future<String> readAsString(AssetId id, {Encoding encoding = utf8}) async =>
      contents;

  @override
  Future<void> writeAsString(
    AssetId id,
    FutureOr<String> contents, {
    Encoding encoding = utf8,
  }) async {
    written[id] = await contents;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('an unmarked file yields no part', () {
    const source = 'Widget f(BuildContext c) => const SizedBox();';
    expect(usagePart(source, storiesFileName: _stories), isNull);
  });

  test('each marked function becomes one entry in source order', () {
    const source = '''
@UsageExample.show()
Widget a(BuildContext c) => const SizedBox();

@UsageExample.run(host: _host)
void b(BuildContext c) {}

@UsageExample.setup()
Widget d() => const SizedBox();
''';
    final part = _part(source);
    final show = part.indexOf('ShowUsage(');
    final run = part.indexOf('RunUsage(');
    final setup = part.indexOf('SetupUsage(');
    expect(show, greaterThan(-1));
    expect(run, greaterThan(show));
    expect(setup, greaterThan(run));
    expect(part, contains('build: a'));
    expect(part, contains('run: b, host: _host'));
    expect(part, contains('source: d'));
    expect(part, contains("part of '$_stories';"));
  });

  test('an expression body shows the expression exactly', () {
    const source = '''
@UsageExample.show()
Widget a(BuildContext c) => StratumArtworkImage(StratumBankLogos.bualuang);
''';
    expect(
      _codeOf(_part(source)),
      'StratumArtworkImage(StratumBankLogos.bualuang)',
    );
  });

  test('an expression body that starts after the arrow keeps its own '
      'nesting, whatever the function name', () {
    const source = '''
@UsageExample.show()
Widget aVeryLongFunctionNameThatMakesTheFormatterBreakAfterTheArrow(
  BuildContext context,
) =>
    StratumFoo(
      a: 1,
      b: [
        Bar(),
      ],
    );
''';
    expect(
      _codeOf(_part(source)),
      'StratumFoo(\n  a: 1,\n  b: [\n    Bar(),\n  ],\n)',
    );
  });

  for (final body in [
    "Text('it''s')",
    r"Text('+$hidden')",
    r"Text('a\\b')",
    "Text('''one\n'two'\n\$three''')",
  ]) {
    test('quotes, dollars, and backslashes survive: $body', () {
      final source =
          '@UsageExample.show()\nWidget a(BuildContext c) => $body;\n';
      expect(_codeOf(_part(source)), body);
    });
  }

  test('a block body is dedented and keeps blank lines and comments', () {
    const source = '''
@UsageExample.show()
Widget a(BuildContext c) {
    final x = 1;

    // note
    return Text('\$x');
}
''';
    expect(
      _codeOf(_part(source)),
      "final x = 1;\n\n// note\nreturn Text('\$x');",
    );
  });

  test('the doc comment becomes the caption', () {
    const documented = '''
/// One cap in your own layout.
@UsageExample.show()
Widget a(BuildContext c) => const SizedBox();
''';
    const plain = '''
@UsageExample.show()
Widget a(BuildContext c) => const SizedBox();
''';
    expect(
      _part(documented),
      contains("caption: 'One cap in your own layout.'"),
    );
    expect(_part(plain), contains('caption: null'));
  });

  test('fill passes through', () {
    const source = '''
@UsageExample.show(fill: true)
Widget a(BuildContext c) => const SizedBox();
''';
    expect(_part(source), contains('ShowUsage('));
    expect(_part(source), contains('fill: true'));
  });

  test('the generated list is a constant', () {
    const source = '''
@UsageExample.show()
Widget a(BuildContext c) => const SizedBox();

@UsageExample.setup()
Widget d() => const SizedBox();
''';
    final part = _part(source);
    final unit = parseString(content: part).unit;
    final declaration = unit.declarations
        .whereType<TopLevelVariableDeclaration>()
        .single;
    final variables = declaration.variables;
    expect(variables.keyword?.lexeme, 'const');
    expect(variables.variables.single.name.lexeme, r'_$usage');
    final list = variables.variables.single.initializer! as ListLiteral;
    expect(list.typeArguments?.toSource(), '<CatalogUsage>');
    expect(part, isNot(contains('new ')));
    expect(part, isNot(contains('final ')));
  });

  test('a block body with quotes, dollars, backslashes, and CRLF survives', () {
    const statement = r"final a = 'it\'s $x \\ b';";
    const source =
        '@UsageExample.show()\r\nWidget a(BuildContext c) {\r\n'
        '  $statement\r\n  return Text(a);\r\n}\r\n';
    expect(_codeOf(_part(source)), '$statement\nreturn Text(a);');
  });

  test('a block body keeps trailing spaces inside a multi-line string', () {
    const quotes = "'''";
    const source =
        '@UsageExample.show()\nWidget a(BuildContext c) {\n'
        '    final s = $quotes\n    a  \n    b$quotes;\n'
        '    return Text(s);\n}\n';
    expect(
      _codeOf(_part(source)),
      'final s = $quotes\na  \nb$quotes;\nreturn Text(s);',
    );
  });

  test('a block doc comment becomes a caption without delimiters', () {
    const source = '''
/**
 * One cap in your own layout.
 * Second line.
 */
@UsageExample.show()
Widget a(BuildContext c) => const SizedBox();
''';
    expect(
      _part(source),
      contains(r"caption: 'One cap in your own layout.\nSecond line.'"),
    );
  });

  test('a block doc comment keeps the blank line between two paragraphs', () {
    const source = '''
/**
 * First paragraph.
 *
 * Second paragraph.
 */
@UsageExample.show()
Widget a(BuildContext c) => const SizedBox();
''';
    expect(
      _part(source),
      contains(r"caption: 'First paragraph.\n\nSecond paragraph.'"),
    );
  });

  test('a block body keeps a blank line shorter than the indent as it is', () {
    const quotes = "'''";
    const source =
        '@UsageExample.show()\nWidget a(BuildContext c) {\n'
        '    final s = $quotes\n    a\n  \n    b$quotes;\n'
        '    return Text(s);\n}\n';
    expect(
      _codeOf(_part(source)),
      'final s = $quotes\na\n  \nb$quotes;\nreturn Text(s);',
    );
  });

  test('a function marked with an unknown kind is skipped, body or not', () {
    const source = '''
@UsageExample.other()
external Widget missing(BuildContext c);
''';
    expect(usagePart(source, storiesFileName: _stories), isNull);
  });

  test('a marked function with no expression or block body throws', () {
    const source = '''
@UsageExample.show()
external Widget missing(BuildContext c);
''';
    expect(
      () => usagePart(source, storiesFileName: _stories),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('missing'),
        ),
      ),
    );
  });

  test('the builder writes the usage part beside the stories file', () async {
    final input = AssetId('pkg', 'lib/display/badge.stories.dart');
    final step = _FakeBuildStep(input, '''
@UsageExample.show()
Widget a(BuildContext c) => const SizedBox();
''');
    await usageBuilder(BuilderOptions.empty).build(step);
    expect(
      step.written.keys.single.path,
      'lib/display/badge.stories.usage.g.dart',
    );
    expect(
      step.written.values.single,
      contains("part of 'badge.stories.dart';"),
    );
  });

  test('the builder writes a part that dart format leaves unchanged', () async {
    final input = AssetId('pkg', 'lib/display/badge.stories.dart');
    final step = _FakeBuildStep(input, '''
@UsageExample.show(fill: true)
Widget a(BuildContext c) => const SizedBox();
''');
    await usageBuilder(BuilderOptions.empty).build(step);
    final written = step.written.values.single;
    expect(
      written,
      DartFormatter(languageVersion: DartFormatter.latestLanguageVersion)
          .format(written),
    );
  });
}
