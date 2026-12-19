import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'preset.dart';

/// The styles a layout `style` knob and a `WidgetStyle` `customStyle` knob
/// offer, built from theme tokens so no layout page writes a raw style field.
final List<Preset<WidgetStyle>> widgetStylePresets = [
  const Preset.none(),
  Preset(
    'Card',
    (context) => WidgetStyle(
      backgroundColor: context.theme.color.background.color.gray,
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
      padding: EdgeInsets.all(context.theme.space.md),
    ),
  ),
  Preset(
    'Outlined',
    (context) => WidgetStyle(
      border: Border.all(color: context.theme.color.border.color.gray),
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
    ),
  ),
  Preset(
    'Padded',
    (context) => WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  ),
];

/// The style preset of [widgetStylePresets] named [name], such as `Card`.
Preset<WidgetStyle> stylePreset(String name) =>
    widgetStylePresets.firstWhere((preset) => preset.name == name);

/// A raised style for a dragged item: a `shadow.level3` drop shadow over the
/// floating-layer surface fill, with no padding.
final Preset<WidgetStyle> liftedStylePreset = Preset(
  'Lifted',
  (context) => WidgetStyle(
    backgroundColor: context.theme.color.background.control.popover,
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    padding: EdgeInsets.zero,
    dropShadow: context.theme.shadow.level3,
  ),
);
