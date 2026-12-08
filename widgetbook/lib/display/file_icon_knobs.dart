import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumFileIcon` constructor param, the `argsType` of its
/// stories.
class FileIconKnobs {
  const FileIconKnobs({
    required this.file,
    required this.semanticsLabel,
    this.style = StratumFileStyle.outline,
    this.loading = false,
    required this.customStyle,
  });

  final RequiredPreset<String> file;
  final Preset<String> semanticsLabel;
  final StratumFileStyle style;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}
