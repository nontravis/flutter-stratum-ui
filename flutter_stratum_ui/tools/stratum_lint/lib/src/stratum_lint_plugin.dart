import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:stratum_lint/src/rules.dart';

/// The analyzer plugin that registers every Stratum lint rule.
class StratumLintPlugin extends Plugin {
  @override
  String get name => 'stratum_lint';

  @override
  void register(PluginRegistry registry) {
    stratumRules.forEach(registry.registerLintRule);
  }
}
