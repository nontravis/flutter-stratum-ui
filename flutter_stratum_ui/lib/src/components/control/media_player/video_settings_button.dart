import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// Whether a video player has a settings button to show: a caption track to
/// turn on, or a second speed to pick.
///
/// Internal: no barrel exports this file.
@internal
bool hasVideoSettings({
  required List<MediaCaptionTrack> tracks,
  required List<double> speeds,
}) => tracks.isNotEmpty || speeds.length > 1;

/// What the menu marks, read from a playback value.
@immutable
final class _Marked {
  new(MediaPlaybackValue value)
    : speed = value.speed,
      captionTrack = value.captionTrack;

  final double speed;
  final MediaCaptionTrack? captionTrack;

  @override
  bool operator ==(Object other) =>
      other is _Marked &&
      other.speed == speed &&
      other.captionTrack == captionTrack;

  @override
  int get hashCode => Object.hash(speed, captionTrack);
}

/// The settings button of a video player: it opens a menu of the speeds and
/// the caption tracks, with the current ones marked. The menu closes when the
/// controller is swapped or disposed of, and does not open for a disposed one.
///
/// Internal: no barrel exports this file.
@internal
class VideoSettingsButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.labels,
    required this.captionTracks,
    required this.speeds,
    required super.size,
    super.themeMode,
    this.onMenuChanged,
    this.customStyle,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerLabels? labels;
  final List<MediaCaptionTrack> captionTracks;
  final List<double> speeds;
  final StratumIconButtonCustomStyle? customStyle;

  /// Told whether the menu is open, also as the button leaves the tree.
  final ValueChanged<bool>? onMenuChanged;

  @override
  State<VideoSettingsButton> createState() => _VideoSettingsButtonState();
}

class _VideoSettingsButtonState extends State<VideoSettingsButton> {
  // MARK: - Properties

  final StratumOverlayController _menu = StratumOverlayController();

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    _menu.addListener(_handleMenu);
    _listenTo(widget.controller);
  }

  @override
  void didUpdateWidget(VideoSettingsButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_handleController);
    _listenTo(widget.controller);
    // A sheet cannot be popped while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _menu.close();
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleController);
    widget.onMenuChanged?.call(false);
    _menu.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => MediaValuePart<_Marked>(
    controller: widget.controller,
    select: _Marked.new,
    builder: (context, _) => _buildMenu(context),
  );

  Widget _buildMenu(BuildContext context) {
    final words = MediaPlayerWords.of(context, widget.labels);
    return TapTargetRoom(
      child: StratumPopupMenu(
        triggerLabel: words.settings,
        sheetTitle: words.settings,
        controller: _menu,
        themeMode: widget.themeMode,
        items: _items(words),
        child: IconButtonFrame(
          host: widget,
          steps: IconButtonFrame.threeSteps,
          metricsOf: IconButtonFrame.threeStepMetricsOf,
          semanticLabel: words.settings,
          // The box keeps its drawn height, and the hit area still grows.
          tapTargetSize: TapTargetSize.hitOnly,
          look: buttonLookOf(
            StratumButtonStyle.ghost,
            StratumTheme.of(context, themeMode: widget.themeMode),
          ),
          isShaded: false,
          content: (context, foreground, glyphSide) =>
              Icon(PhosphorIconsFill.gear, size: glyphSide, color: foreground),
          customStyle: widget.customStyle,
          // The popup menu opens on the press; a handler keeps the button in
          // the focus order.
          onPressed: () {},
        ),
      ),
    );
  }

  // MARK: - Private Methods

  List<StratumMenuItem> _items(MediaPlayerWords words) {
    final value = widget.controller.value;
    return [
      if (widget.speeds.length > 1) ...[
        StratumMenuItem.groupHeading(words.speed),
        for (final speed in widget.speeds)
          StratumMenuItem.radio(
            label: speed == 1 ? words.normalSpeed : _speedText(speed),
            value: speed == value.speed,
            onChanged: (_) => unawaited(widget.controller.setSpeed(speed)),
          ),
      ],
      if (widget.captionTracks.isNotEmpty) ...[
        StratumMenuItem.groupHeading(words.captions),
        StratumMenuItem.radio(
          label: words.captionsOff,
          value: value.captionTrack == null,
          onChanged: (_) => widget.controller.setCaption(null),
        ),
        for (final track in widget.captionTracks)
          StratumMenuItem.radio(
            label: track.label,
            value: track == value.captionTrack,
            onChanged: (_) => widget.controller.setCaption(track),
          ),
      ],
    ];
  }

  static String _speedText(double speed) =>
      speed == speed.roundToDouble() ? '${speed.round()}' : '$speed';

  void _listenTo(MediaPlaybackController controller) {
    if (!controller.isDisposed) controller.addListener(_handleController);
  }

  void _handleController() {
    if (widget.controller.isDisposed) _menu.close();
  }

  void _handleMenu() {
    // The popup menu hears of the close before it shows anything.
    if (_menu.isOpen && widget.controller.isDisposed) return _menu.close();
    widget.onMenuChanged?.call(_menu.isOpen);
  }
}
