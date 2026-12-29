import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumAddressText` constructor param, the `argsType` of its
/// stories.
class AddressTextKnobs {
  const AddressTextKnobs({
    required this.code,
    this.layout = StratumAddressTextLayout.short,
    required this.fontSize,
    required this.prefix,
    this.startLength = 4,
    this.endLength = 4,
    this.showCopyButton = false,
    this.copiesOnPress = true,
    required this.name,
    required this.copyLabel,
    required this.copiedLabel,
    required this.copyFailedLabel,
    this.themeMode,
    required this.customStyle,
  });

  final RequiredPreset<String> code;
  final StratumAddressTextLayout layout;

  /// A preset, since the component draws four of the sizes only.
  final RequiredPreset<FontSize> fontSize;

  final Preset<String> prefix;
  final int startLength;
  final int endLength;
  final bool showCopyButton;
  final bool copiesOnPress;
  final Preset<String> name;
  final Preset<String> copyLabel;
  final Preset<String> copiedLabel;
  final Preset<String> copyFailedLabel;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;
}
