import 'package:build/build.dart';
import 'package:dart_style/dart_style.dart';
import 'package:stratum_ui_widgetbook/builder/usage_source.dart';

final _formatter = DartFormatter(
  languageVersion: DartFormatter.latestLanguageVersion,
);

/// Builds the `*.stories.usage.g.dart` part of each stories file that marks usage examples.
Builder usageBuilder(BuilderOptions options) => _UsageBuilder();

final class _UsageBuilder implements Builder {
  @override
  final buildExtensions = const {
    '.stories.dart': ['.stories.usage.g.dart'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    final input = buildStep.inputId;
    final part = usagePart(
      await buildStep.readAsString(input),
      storiesFileName: input.pathSegments.last,
    );
    if (part == null) return;
    await buildStep.writeAsString(
      input.changeExtension('.usage.g.dart'),
      _formatter.format(part),
    );
  }
}
