import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `ModalLayout` constructor param, the `argsType` of its
/// stories; each slot param is a [SlotPreset].
class ModalLayoutKnobs {
  const ModalLayoutKnobs({
    this.top = SlotPreset.slot,
    this.tab = SlotPreset.slot,
    this.body = SlotPreset.slot,
    this.showClose = true,
    this.showIndicatorSpace = true,
    required this.borderRadius,
    this.safeArea,
    this.reachesTop,
    this.scrollBody = true,
    this.style,
    this.size = ModalLayoutSize.medium,
    required this.customStyle,
    this.closable = true,
    this.inverseBackground = false,
    this.dismissOnDrag = true,
    this.dismissOnTapOutside = true,
  });

  final SlotPreset top;
  final SlotPreset tab;
  final SlotPreset body;

  final bool showClose;
  final bool showIndicatorSpace;
  final Preset<BorderRadiusGeometry> borderRadius;
  final bool? safeArea;

  final bool? reachesTop;
  final bool scrollBody;

  /// Null opens through `showAutoModal`, which lets the window size pick the
  /// look; each value opens through its own show function.
  final ModalLayoutStyle? style;
  final ModalLayoutSize size;
  final Preset<ModalLayoutCustomStyle> customStyle;

  /// Whether the layout reports each close.
  final bool closable;

  /// The show functions' knob of the same name: the scrim behind the
  /// Playground's modal is light with it.
  final bool inverseBackground;

  /// The show functions' knob of the same name: with it false a sheet's
  /// handle takes no tap in the Playground.
  final bool dismissOnDrag;

  /// The show functions' knob of the same name: with it false a tap on the
  /// Playground's scrim does nothing.
  final bool dismissOnTapOutside;
}
