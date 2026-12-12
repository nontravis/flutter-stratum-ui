import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/catch_all_switch_rule.dart';
import 'src/number_table_rule.dart';
import 'src/order_comparison_rule.dart';

/// The entry point the analysis server loads.
final plugin = WindowSizeLintsPlugin();

/// Registers the window-size rules on by default, at warning severity.
final class WindowSizeLintsPlugin extends Plugin {
  @override
  String get name => 'window_size_lints';

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerWarningRule(OrderComparisonRule())
      ..registerWarningRule(CatchAllSwitchRule())
      ..registerWarningRule(NumberTableRule());
  }
}
