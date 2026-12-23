import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Whether [unit] declares nothing and exports unconditionally.
bool isExportOnly(CompilationUnit unit) {
  final exports = unit.directives.whereType<ExportDirective>().toList();
  return unit.declarations.isEmpty &&
      exports.isNotEmpty &&
      exports.every((export) => export.configurations.isEmpty);
}

/// Tells whether a file is a barrel, reading and parsing each path once.
///
/// A lint run does not edit files, so the first answer for a path stands.
class BarrelCache {
  final Map<String, bool> _byPath = {};

  /// Whether the file at [path] is export-only; [readContent] runs only the
  /// first time [path] is asked about.
  bool isBarrel(String path, String Function() readContent) =>
      _byPath.putIfAbsent(path, () => _parsesAsBarrel(readContent()));

  /// A cheap text check first: only a file that says `export` can be one.
  static bool _parsesAsBarrel(String content) {
    if (!content.contains('export')) return false;
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    return isExportOnly(unit);
  }
}
