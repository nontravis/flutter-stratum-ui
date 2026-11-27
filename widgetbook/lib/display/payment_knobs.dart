import '../kit/preset.dart';

/// One field per knob of the payment page, the `argsType` of its story.
///
/// The size knob offers the sizes of the Icons page's size knob.
class PaymentKnobs {
  const PaymentKnobs({required this.size});

  final Preset<double> size;
}
