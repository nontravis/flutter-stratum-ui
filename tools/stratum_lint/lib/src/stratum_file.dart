import 'package:analyzer/analysis_rule/rule_context.dart';

/// The package of this repository that a file belongs to.
enum StratumApp {
  /// The `flutter_stratum_ui` package, and any package not named below.
  library,

  /// The component catalog at `apps/widgetbook`.
  widgetbook,

  /// The example app at `apps/example`.
  example,
}

/// Where a file under analysis sits: its package and its package-relative path.
final class StratumFile {
  /// Creates a file of [app] at the package-relative posix [path].
  const StratumFile(this.app, this.path);

  /// The package the file belongs to.
  final StratumApp app;

  /// The posix path relative to the package root, such as `lib/src/a.dart`.
  final String path;

  /// Whether the file is under the package's `lib/` folder.
  bool get isLib => path.startsWith('lib/');

  /// Whether the file is under the package's `test/` folder.
  bool get isTest => path.startsWith('test/');

  /// Locates [filePath] inside [packageRoot]; null when it lies outside it.
  static StratumFile? at({
    required String packageRoot,
    required String filePath,
  }) {
    final root = _posix(packageRoot);
    final file = _posix(filePath);
    final prefix = '$root/';
    if (!file.startsWith(prefix)) return null;
    return StratumFile(_appAt(root), file.substring(prefix.length));
  }

  /// Locates the library under analysis; null when it lives in no package.
  static StratumFile? of(RuleContext context) {
    final package = context.package;
    if (package == null) return null;
    return at(
      packageRoot: package.root.path,
      filePath: context.definingUnit.file.path,
    );
  }

  static String _posix(String path) => path.replaceAll(r'\', '/');

  static StratumApp _appAt(String root) {
    if (root.endsWith('/apps/widgetbook')) return StratumApp.widgetbook;
    if (root.endsWith('/apps/example')) return StratumApp.example;
    return StratumApp.library;
  }
}
