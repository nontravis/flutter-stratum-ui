import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name of the slider.
const sliderFixtureLabel = 'Volume';

/// The words before the number of changes the slider reported.
const sliderFixtureChangesPrefix = 'Volume changes:';

/// Fixture for the slider: one named `Volume` that starts at 40 on a scale of
/// 0 to 100 and steps by 10, plus the line `Volume changes: <n>`, which counts
/// the changes it reported.
class SliderFixture extends StatefulWidget {
  const SliderFixture({super.key});

  @override
  State<SliderFixture> createState() => _SliderFixtureState();
}

class _SliderFixtureState extends State<SliderFixture> {
  double _value = 40;
  int _changes = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HitOnlyRegion(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumHorizontalSlider(
                value: _value,
                step: 10,
                semanticLabel: sliderFixtureLabel,
                onChanged: (value) => setState(() {
                  _value = value;
                  _changes++;
                }),
              ),
              Semantics(
                container: true,
                identifier: 'control.slider.changes',
                child: Text('$sliderFixtureChangesPrefix $_changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
