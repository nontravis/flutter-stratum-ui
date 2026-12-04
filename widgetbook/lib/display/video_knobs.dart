import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import 'image_knobs.dart';
import 'sample_load.dart';

/// One field per `StratumVideo` constructor param the page shows a knob
/// for, the `argsType` of its stories.
///
/// `onRemove` has no field: `removable` decides whether the story passes a
/// callback that reports `onRemove called`. `load` is the catalog's own knob:
/// it decides how the poster arrives, so the loading look has time to show.
class VideoKnobs {
  const VideoKnobs({
    required this.poster,
    this.load = SampleLoad.instant,
    this.semanticLabel = 'Product tour',
    required this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    this.showIcon = true,
    required this.label,
    required this.kindLabel,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    this.loading = false,
    this.removable = false,
    required this.removeLabel,
    required this.child,
    required this.metrics,
    required this.spinnerMetrics,
    required this.customStyle,
  });

  final Preset<ImageProvider> poster;
  final SampleLoad load;
  final String semanticLabel;
  final Preset<String> thumbHash;
  final StratumMediaRatio ratio;
  final bool portrait;
  final bool showIcon;
  final Preset<String> label;
  final Preset<String> kindLabel;
  final StratumMediaLoadingLook loadingLook;
  final bool loading;
  final bool removable;
  final Preset<String> removeLabel;
  final Preset<Widget> child;
  final Preset<StratumMediaMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final Preset<StratumMediaStyle> customStyle;
}

/// The sample pictures, `None`, then a poster that fails to load; a failed
/// poster is the only state that shows the `label` knob.
final posterPresets = <Preset<ImageProvider>>[
  ...imagePresets,
  Preset('Broken', (context) => MemoryImage(Uint8List(0))),
];

/// `None`, then a word of the app's own to read before the name.
final kindLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample kind', (context) => 'Clip'),
];

/// `None`, then a stand-in player with two controls.
final playerPresets = <Preset<Widget>>[
  const Preset.none(),
  Preset('Stub player', (context) => const StubPlayer()),
];

/// A stand-in for a player: a play and a pause button along the bottom.
class StubPlayer extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Align(
    alignment: AlignmentDirectional.bottomCenter,
    child: RowLayout(
      mainAxisSize: MainAxisSize.min,
      gap: 8,
      children: [
        StratumIconButton(
          icon: StratumIcons.playFill,
          semanticLabel: 'Play',
          size: WidgetSize.small,
          onPressed: _noop,
        ),
        StratumIconButton(
          icon: StratumIcons.pauseFill,
          semanticLabel: 'Pause',
          size: WidgetSize.small,
          onPressed: _noop,
        ),
      ],
    ),
  );
}

void _noop() {}
