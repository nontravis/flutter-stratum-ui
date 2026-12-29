import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name of the slider.
const sliderFixtureLabel = 'Volume';

/// Fixture for the slider: one named `Volume` that starts at 40 on a scale of
/// 0 to 100 and steps by 10.
class SliderFixture extends StatefulWidget {
  const SliderFixture({super.key});

  @override
  State<SliderFixture> createState() => _SliderFixtureState();
}

class _SliderFixtureState extends State<SliderFixture> {
  double _value = 40;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HitOnlyRegion(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: StratumHorizontalSlider(
            value: _value,
            step: 10,
            semanticLabel: sliderFixtureLabel,
            onChanged: (value) => setState(() => _value = value),
          ),
        ),
      ),
    );
  }
}
