import '../kit/preset.dart';
import 'flags_page.dart';

/// One field per knob of the country flags page, the `argsType` of its
/// story.
///
/// The size knob offers the sizes of the Icons page's size knob.
class FlagsKnobs {
  const FlagsKnobs({this.shape = FlagShape.circle, required this.size});

  final FlagShape shape;
  final Preset<double> size;
}
