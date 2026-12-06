import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `LinkifiedText` constructor param, the `argsType` of its
/// stories.
///
/// `onLinkPressed` has no field: the story passes a callback that reports
/// `onLinkPressed called`.
class LinkifiedTextKnobs {
  const LinkifiedTextKnobs({
    required this.text,
    required this.isExternal,
    required this.externalLabel,
    required this.style,
    this.disabled = false,
    this.themeMode,
  });

  final RequiredPreset<String> text;
  final Preset<bool Function(Uri uri)> isExternal;
  final Preset<String> externalLabel;
  final Preset<TextStyle> style;
  final bool disabled;
  final ThemeMode? themeMode;
}
