import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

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
    this.semanticLabel = 'Product tour',
    required this.poster,
    required this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    this.showIcon = true,
    required this.label,
    required this.kindLabel,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    required this.removeLabel,
    required this.child,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    required this.spinnerMetrics,
    this.load = SampleLoad.instant,
    this.removable = false,
  });

  final String semanticLabel;
  final Preset<ImageProvider> poster;
  final Preset<String> thumbHash;
  final StratumMediaRatio ratio;
  final bool portrait;
  final bool showIcon;
  final Preset<String> label;
  final Preset<String> kindLabel;
  final StratumMediaLoadingLook loadingLook;
  final Preset<String> removeLabel;
  final Preset<Widget> child;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumMediaStyle> customStyle;
  final Preset<StratumMediaMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final SampleLoad load;
  final bool removable;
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
          icon: PhosphorIconsFill.play,
          semanticLabel: 'Play',
          size: WidgetSize.small,
          onPressed: _noop,
        ),
        StratumIconButton(
          icon: PhosphorIconsFill.pause,
          semanticLabel: 'Pause',
          size: WidgetSize.small,
          onPressed: _noop,
        ),
      ],
    ),
  );
}

void _noop() {}
