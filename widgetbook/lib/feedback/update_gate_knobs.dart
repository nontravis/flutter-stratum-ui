import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_checker.dart';
import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_gate_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumUpdateGate` constructor param, the `argsType` of
/// its stories.
class UpdateGateKnobs {
  const UpdateGateKnobs({
    required this.checker,
    required this.builder,
    this.child = SlotPreset.slot,
  });

  final RequiredPreset<UpdateChecker> checker;
  final RequiredPreset<Widget Function(BuildContext, UpdateGateState)> builder;
  final SlotPreset child;
}
