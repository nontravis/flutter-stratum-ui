import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/curve.dart';
import 'package:stratum_lint/src/rules/custom_size_forwarding.dart';
import 'package:stratum_lint/src/rules/elek_path_reader_listed.dart';
import 'package:stratum_lint/src/rules/leak_tracking_helper.dart';
import 'package:stratum_lint/src/rules/no_deprecated_before_release.dart';
import 'package:stratum_lint/src/rules/no_doc_reference.dart';
import 'package:stratum_lint/src/rules/no_own_barrel_import.dart';
import 'package:stratum_lint/src/rules/no_raw_layout.dart';
import 'package:stratum_lint/src/rules/restricted_import.dart';
import 'package:stratum_lint/src/rules/shortcut_hint.dart';
import 'package:stratum_lint/src/rules/value_model.dart';
import 'package:stratum_lint/src/rules/workaround_shape.dart';

/// Every Stratum lint rule; the plugin and the runner both read this list.
final List<AbstractAnalysisRule> stratumRules = [
  NoOwnBarrelImport(),
  ElekPathReaderListed(),
  RestrictedImport(),
  ValueModel(),
  NoDeprecatedBeforeRelease(),
  LeakTrackingHelper(),
  CustomSizeForwarding(),
  NoRawLayout(),
  StratumCurve(),
  NoDocReference(),
  WorkaroundShape(),
  ShortcutHintRead(),
];
