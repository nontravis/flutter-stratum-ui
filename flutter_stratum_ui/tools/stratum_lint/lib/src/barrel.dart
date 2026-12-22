import 'package:analyzer/dart/ast/ast.dart';

/// Whether [unit] declares nothing and exports unconditionally.
bool isExportOnly(CompilationUnit unit) {
  final exports = unit.directives.whereType<ExportDirective>().toList();
  return unit.declarations.isEmpty &&
      exports.isNotEmpty &&
      exports.every((export) => export.configurations.isEmpty);
}
