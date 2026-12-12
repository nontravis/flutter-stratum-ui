import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;

import 'src/policy_visitor.dart';

/// The folder under the package root whose files the rules cover.
const String componentsFolder = 'lib/src/components';

/// Resolves every analyzed Dart file under [componentsFolder] of the package
/// at [packageRoot] and returns its rule hits, sorted, one
/// `path:line: <description>` each, with `path` relative to [packageRoot].
///
/// The analyzer's own file set keeps `analysis_options.yaml` excludes.
Future<List<String>> findWindowSizeHits(String packageRoot) async {
  final root = p.normalize(p.absolute(packageRoot));
  final components = p.join(root, componentsFolder);
  final collection = AnalysisContextCollection(includedPaths: [components]);
  try {
    final hits = <String>[];
    for (final context in collection.contexts) {
      for (final file in context.contextRoot.analyzedFiles()) {
        if (p.extension(file) != '.dart') continue;
        final result = await context.currentSession.getResolvedUnit(file);
        if (result is! ResolvedUnitResult) continue;
        final visitor = PolicyVisitor();
        result.unit.accept(visitor);
        final path = p.relative(file, from: root);
        for (final hit in visitor.hits) {
          final line = result.lineInfo.getLocation(hit.offset).lineNumber;
          hits.add('$path:$line: ${hit.description}');
        }
      }
    }
    return hits..sort();
  } finally {
    await collection.dispose();
  }
}
