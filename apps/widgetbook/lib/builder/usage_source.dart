import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

const _markerName = 'UsageExample';

/// The part file of [source]'s marked usage examples, or null when it marks none.
String? usagePart(String source, {required String storiesFileName}) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  final entries = <String>[
    for (final function in unit.declarations.whereType<FunctionDeclaration>())
      ?_entry(source, function),
  ];
  if (entries.isEmpty) return null;
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln()
    ..writeln("part of '$storiesFileName';")
    ..writeln()
    ..writeln(r'const _$usage = <CatalogUsage>[');
  for (final entry in entries) {
    buffer.write(entry);
  }
  buffer.writeln('];');
  return buffer.toString();
}

String? _entry(String source, FunctionDeclaration function) {
  for (final annotation in function.metadata) {
    final kind = _kindOf(annotation);
    if (kind == null) continue;
    final name = function.name.lexeme;
    final arguments = [
      for (final argument in annotation.arguments?.arguments ?? <Argument>[])
        source.substring(argument.offset, argument.end),
    ];
    final head = switch (kind) {
      'show' => ['build: $name', ...arguments],
      'run' => ['run: $name', ...arguments],
      'setup' => ['source: $name'],
      _ => null,
    };
    if (head == null) return null;
    final code = _codeOf(source, name, function.functionExpression.body);
    final type = switch (kind) {
      'show' => 'ShowUsage',
      'run' => 'RunUsage',
      _ => 'SetupUsage',
    };
    final caption = _captionOf(function);
    return '  $type(\n'
        '    code: ${_literal(code)},\n'
        '    caption: ${caption == null ? 'null' : _literal(caption)},\n'
        '    ${head.join(', ')},\n'
        '  ),\n';
  }
  return null;
}

/// The constructor name of a `UsageExample` annotation, else null.
String? _kindOf(Annotation annotation) {
  final name = annotation.name;
  if (name is PrefixedIdentifier) {
    if (name.prefix.name != _markerName) return null;
    return name.identifier.name;
  }
  if (name.name != _markerName) return null;
  return annotation.constructorName?.name;
}

String _codeOf(String source, String name, FunctionBody body) {
  if (body is ExpressionFunctionBody) {
    return _expressionOf(source, body.expression);
  }
  if (body is BlockFunctionBody) {
    final block = body.block;
    return _dedent(
      source.substring(block.leftBracket.end, block.rightBracket.offset),
    );
  }
  throw StateError(
    'Usage example "$name" needs an expression or block body to show.',
  );
}

/// The source of [expression], its lines after the first dedented by the
/// indent of the line it starts on, so the nesting does not depend on whether
/// the formatter broke the line after `=>`.
String _expressionOf(String source, Expression expression) {
  final text = source.substring(expression.offset, expression.end);
  final lineStart = source.lastIndexOf('\n', expression.offset - 1) + 1;
  final line = source.substring(lineStart, expression.offset);
  if (line.trim().isNotEmpty) return text;
  final lines = text.split('\n');
  return [
    lines.first,
    for (final rest in lines.skip(1))
      rest.startsWith(line) ? rest.substring(line.length) : rest,
  ].join('\n');
}

String _dedent(String text) {
  final lines = text
      .split('\n')
      .map(
        (line) =>
            line.endsWith('\r') ? line.substring(0, line.length - 1) : line,
      )
      .toList();
  while (lines.isNotEmpty && lines.first.trim().isEmpty) {
    lines.removeAt(0);
  }
  while (lines.isNotEmpty && lines.last.trim().isEmpty) {
    lines.removeLast();
  }
  final indents = lines
      .where((line) => line.trim().isNotEmpty)
      .map((line) => line.length - line.trimLeft().length);
  final common = indents.isEmpty ? 0 : indents.reduce((a, b) => a < b ? a : b);
  return lines
      .map(
        (line) => line.trim().isEmpty && line.length < common
            ? line
            : line.substring(common),
      )
      .join('\n');
}

String? _captionOf(FunctionDeclaration function) {
  final comment = function.documentationComment;
  if (comment == null) return null;
  final lines = [
    for (final token in comment.tokens) ..._captionLines(token.lexeme),
  ];
  return lines.join('\n');
}

/// The text lines of one doc comment token, `///` or `/** */` delimiters dropped.
List<String> _captionLines(String lexeme) {
  if (!lexeme.startsWith('/**')) {
    return [lexeme.replaceFirst(RegExp(r'^///\s?'), '')];
  }
  final inner = lexeme.substring(3, lexeme.length - 2);
  final lines = [
    for (final line in inner.split('\n'))
      line.replaceFirst(RegExp(r'^\s*\*?\s?'), '').trimRight(),
  ];
  while (lines.isNotEmpty && lines.first.isEmpty) {
    lines.removeAt(0);
  }
  while (lines.isNotEmpty && lines.last.isEmpty) {
    lines.removeLast();
  }
  return lines;
}

String _literal(String value) {
  final escaped = value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll('\r', r'\r')
      .replaceAll('\n', r'\n');
  return "'$escaped'";
}
