import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/elek_path_reader_listed.dart';
import 'package:stratum_lint/src/rules/no_own_barrel_import.dart';

/// Every Stratum lint rule; the plugin and the runner both read this list.
final List<AbstractAnalysisRule> stratumRules = [
  NoOwnBarrelImport(),
  ElekPathReaderListed(),
];

/// Repo-relative non-Dart files a rule reads; a change to one moves the
/// runner's cache.
const List<String> ruleReadFiles = ['tools/elek_always_run.txt'];
