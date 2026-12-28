import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `UnsavedChangesGuard` constructor param, the `argsType` of
/// its stories.
///
/// `controller` has no field: the story's form page owns its controller.
class UnsavedChangesGuardKnobs {
  const UnsavedChangesGuardKnobs({
    required this.title,
    required this.description,
    required this.leaveLabel,
    required this.stayLabel,
    this.child = SlotPreset.none,
  });

  final Preset<String> title;
  final Preset<String> description;
  final Preset<String> leaveLabel;
  final Preset<String> stayLabel;
  final SlotPreset child;
}
