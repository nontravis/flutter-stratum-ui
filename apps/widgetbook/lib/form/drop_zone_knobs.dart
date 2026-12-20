import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/drop_zone/stratum_drop_zone_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumDropZone` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`, and `pressable` switches it on, since a zone with no
/// tap callback is no tap target and shows no hover or press look.
/// `onFilesDropped` has no field: the story passes a callback that reports
/// `onFilesDropped called`, together with `onPressed`, since a zone that takes
/// drops must be pressable too; with `pressable` off the zone has neither.
class DropZoneKnobs {
  const DropZoneKnobs({
    required this.label,
    required this.dragLabel,
    this.showIcon = true,
    required this.helperText,
    required this.errorText,
    this.primary = false,
    this.style = StratumDropZoneStyle.outline,
    this.size = WidgetSize.large,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.pressable = true,
  });

  final Preset<String> label;
  final Preset<String> dragLabel;
  final bool showIcon;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final bool primary;
  final StratumDropZoneStyle style;
  final WidgetSize size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool disabled;
  final bool pressable;
}

/// The `customWidth` presets of the drop zone: `None`, then 280 px, the width
/// of the Figma variants, and 480 px.
final dropZoneCustomWidthPresets = customSizePresets(const [280.0, 480.0]);

/// The `customHeight` presets of the drop zone: `None`, then 160 and 240 px,
/// the least height of the zone.
final dropZoneCustomHeightPresets = customSizePresets(const [160.0, 240.0]);
