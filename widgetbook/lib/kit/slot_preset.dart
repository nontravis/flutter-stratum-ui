import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'sample_text.dart';

/// What a slot knob puts in a `Widget` param.
enum SlotPreset { none, icon, text, slot }

/// Builds the widget [preset] names for a slot called [name].
///
/// Returns null for [SlotPreset.none]; [text] is the sample text the
/// [SlotPreset.text] preset shows.
Widget? slotFor(
  BuildContext context,
  SlotPreset preset, {
  required String name,
  SampleText text = SampleTexts.label,
}) => switch (preset) {
  SlotPreset.none => null,
  SlotPreset.icon => const Icon(PhosphorIconsRegular.star),
  SlotPreset.text => Text(text.resolve(Localizations.localeOf(context))),
  SlotPreset.slot => StratumSlot(name: name),
};
