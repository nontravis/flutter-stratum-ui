import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `ModalLayout` constructor param, the `argsType` of its
/// stories; each slot param is a [SlotPreset].
class ModalLayoutKnobs {
  const ModalLayoutKnobs({
    this.top = SlotPreset.slot,
    this.tab = SlotPreset.slot,
    this.body = SlotPreset.slot,
    this.type,
    this.size = ModalLayoutSize.medium,
    this.showClose = true,
    this.onClose = true,
    required this.borderRadius,
    this.safeArea,
    this.fullHeight,
    this.scrollBody = true,
    this.inverseBackground = false,
    required this.customStyle,
  });

  final SlotPreset top;
  final SlotPreset tab;
  final SlotPreset body;

  /// Null lets the window size pick the type.
  final ModalLayoutType? type;
  final ModalLayoutSize size;
  final bool showClose;

  /// Whether the layout reports each close.
  final bool onClose;
  final Preset<BorderRadiusGeometry> borderRadius;
  final bool? safeArea;
  final bool? fullHeight;
  final bool scrollBody;

  /// The `showModalLayout` knob of the same name: the scrim behind the
  /// Playground's modal is light with it.
  final bool inverseBackground;
  final Preset<ModalLayoutStyle> customStyle;
}
