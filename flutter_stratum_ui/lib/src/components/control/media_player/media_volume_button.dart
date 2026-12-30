import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_volume.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart'
    show tooltipLeaveDelay;
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_key_focus.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_reach.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// What the volume button draws from a playback value. The phase is part of
/// it since a controller says whether it can set the volume by the time it
/// reports the clip ready.
@immutable
final class _VolumeState {
  new(MediaPlaybackController controller)
    : isSilent = MediaVolume.audible(controller) == 0,
      phase = controller.value.phase;

  final bool isSilent;
  final MediaPlaybackPhase phase;

  @override
  bool operator ==(Object other) =>
      other is _VolumeState &&
      other.isSilent == isSilent &&
      other.phase == phase;

  @override
  int get hashCode => Object.hash(isSilent, phase);
}

/// The volume button of a media player: a press mutes, or brings the last
/// volume back. On a desktop or the web, where the volume can be set, a hover
/// or focus that Tab or an arrow key moved there also opens an upright volume
/// slider above it, which comes right after the button in the Tab order, and
/// Escape closes it.
///
/// Internal: no barrel exports this file.
@internal
class MediaVolumeButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.labels,
    this.opensSlider = true,
    this.icon,
    required super.size,
    super.themeMode,
    this.onSliderChanged,
    this.customStyle,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerLabels? labels;

  /// Whether a hover or a key's focus may open the slider; false for a player
  /// that draws a volume track of its own.
  final bool opensSlider;

  /// The glyph of a clip that sounds, in place of the speaker.
  final IconData? icon;

  final StratumIconButtonCustomStyle? customStyle;

  /// Told whether the slider is open, also as the button leaves the tree.
  final ValueChanged<bool>? onSliderChanged;

  @override
  State<MediaVolumeButton> createState() => _MediaVolumeButtonState();
}

class _MediaVolumeButtonState extends State<MediaVolumeButton> {
  // MARK: - Properties

  final StratumOverlayController _overlay = StratumOverlayController();
  final FocusNode _buttonNode = FocusNode(debugLabel: 'MediaVolumeButton');

  /// Holds the focus of the button and of the slider it opens.
  final FocusNode _partNode = FocusNode(
    debugLabel: 'MediaVolumeButton.part',
    canRequestFocus: false,
    skipTraversal: true,
  );

  late final MediaKeyFocus _keyFocus = MediaKeyFocus(_partNode);

  Timer? _leave;
  bool _isOverButton = false;
  bool _isOverSlider = false;

  /// The pointers down on the slider, which each keep it open.
  final Set<int> _pressed = {};

  bool _isFocused = false;

  /// Set by a swapped controller, and by every close this button did not ask
  /// for, such as Escape or an opening menu; the slider stays shut until the
  /// mouse or the focus comes again.
  bool _isDismissed = false;

  bool _isClosing = false;

  /// The side the slider took, which the name of the button stays off.
  StratumOverlaySide _sliderSide = StratumOverlaySide.top;

  bool get _isHovered => _isOverButton || _isOverSlider || _pressed.isNotEmpty;

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    _keyFocus.addListener(_sync);
    _overlay.addListener(_handleOverlay);
    _listenTo(widget.controller);
  }

  @override
  void didUpdateWidget(MediaVolumeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_sync);
    _listenTo(widget.controller);
    _isDismissed = true;
    _syncAfterFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A player that turns disabled shuts its slider.
    StratumDisabledScope.of(context);
    _syncAfterFrame();
  }

  @override
  void dispose() {
    _leave?.cancel();
    _keyFocus.dispose();
    widget.controller.removeListener(_sync);
    widget.onSliderChanged?.call(false);
    _overlay.dispose();
    _buttonNode.dispose();
    _partNode.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    // The button, then its slider, which sits above it on screen.
    policy: OrderedTraversalPolicy(),
    child: Focus(
      focusNode: _partNode,
      includeSemantics: false,
      onFocusChange: _handleFocus,
      // A node for each overlay, the slider's and the tooltip's, or a screen
      // reader loses the slider from the player.
      child: TapTargetRoom(
        child: AnchoredOverlay(
          controller: _overlay,
          kind: OverlayKind.popover,
          side: StratumOverlaySide.top,
          onEscape: _handleEscape,
          keepsTriggerTooltip: true,
          overlayBuilder: _buildSlider,
          child: TapTargetRoom(
            child: MouseRegion(
              onEnter: (_) => _hoverButton(isOver: true),
              onExit: (_) => _hoverButton(isOver: false),
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: MediaValuePart<_VolumeState>(
                  controller: widget.controller,
                  select: (_) => _VolumeState(widget.controller),
                  builder: _buildButton,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildButton(BuildContext context, _VolumeState state) {
    final words = MediaPlayerWords.of(context, widget.labels);
    return IconButtonFrame(
      host: widget,
      steps: IconButtonFrame.threeSteps,
      metricsOf: IconButtonFrame.threeStepMetricsOf,
      semanticLabel: state.isSilent ? words.unmute : words.mute,
      // The box keeps its drawn height, and the hit area still grows.
      tapTargetSize: TapTargetSize.hitOnly,
      // The name stays off the slider: under the button while the slider is
      // above it, and beside it where the slider flipped below, since a window
      // with no room for the slider above may have none for the name either.
      tooltipSide: !_canOpen
          ? StratumOverlaySide.top
          : _sliderSide == StratumOverlaySide.top
          ? StratumOverlaySide.bottom
          : StratumOverlaySide.start,
      look: buttonLookOf(
        StratumButtonStyle.ghost,
        StratumTheme.of(context, themeMode: widget.themeMode),
      ),
      isShaded: false,
      content: (context, foreground, glyphSide) => Icon(
        state.isSilent
            ? PhosphorIconsFill.speakerSimpleSlash
            : widget.icon ?? PhosphorIconsFill.speakerSimpleHigh,
        size: glyphSide,
        color: foreground,
      ),
      customStyle: widget.customStyle,
      focusNode: _buttonNode,
      onPressed: () => unawaited(MediaVolume.toggleMute(widget.controller)),
    );
  }

  Widget _buildSlider(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final gap = theme.space.xs2;
    _followSide(side);
    return FocusTraversalOrder(
      order: const NumericFocusOrder(2),
      child: MediaVolumeSides(
        // The gap to the button is part of the region, so the mouse crosses it.
        child: MouseRegion(
          onEnter: (_) => _hoverSlider(isOver: true),
          onExit: (_) => _hoverSlider(isOver: false),
          child: Listener(
            onPointerDown: (event) => _press(event.pointer, isDown: true),
            onPointerUp: (event) => _press(event.pointer, isDown: false),
            onPointerCancel: (event) => _press(event.pointer, isDown: false),
            child: ContainerLayout(
              style: WidgetStyle(
                padding: side == StratumOverlaySide.bottom
                    ? EdgeInsets.only(top: gap)
                    : EdgeInsets.only(bottom: gap),
              ),
              child: MediaVolumeReach(
                child: ContainerLayout(
                  style: WidgetStyle(
                    padding: EdgeInsets.all(theme.space.xs),
                    backgroundColor: theme.color.background.control.input,
                    borderRadius: BorderRadius.circular(theme.radius.md),
                    border: Border.all(
                      color: theme.color.border.defaults.normal,
                      width: theme.border.md,
                    ),
                  ),
                  child: MediaVolumeSlider(
                    controller: widget.controller,
                    words: MediaPlayerWords.of(context, widget.labels),
                    themeMode: widget.themeMode,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // MARK: - Private Methods

  /// On Android and iOS the device's own keys set the volume.
  bool get _canOpen {
    final isPhone =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    return widget.opensSlider &&
        !isPhone &&
        widget.controller.canSetVolume &&
        !widget.controller.isDisposed &&
        !StratumDisabledScope.of(context);
  }

  /// Layout gives the side, so the button builds again after the frame.
  void _followSide(StratumOverlaySide side) {
    if (side == _sliderSide) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && side != _sliderSide) setState(() => _sliderSide = side);
    });
  }

  void _listenTo(MediaPlaybackController controller) {
    if (!controller.isDisposed) controller.addListener(_sync);
  }

  void _handleFocus(bool isFocused) {
    if (isFocused && !_isFocused) _isDismissed = false;
    _isFocused = isFocused;
    _sync();
  }

  void _hoverButton({required bool isOver}) {
    if (isOver && !_isHovered) _isDismissed = false;
    _isOverButton = isOver;
    _sync();
  }

  void _hoverSlider({required bool isOver}) {
    _isOverSlider = isOver;
    _sync();
  }

  void _press(int pointer, {required bool isDown}) {
    isDown ? _pressed.add(pointer) : _pressed.remove(pointer);
    _sync();
  }

  void _handleOverlay() {
    widget.onSliderChanged?.call(_overlay.isOpen);
    if (_overlay.isOpen || _isClosing) return;
    _isDismissed = true;
    // A slider that left the screen reports no exit of the mouse.
    _isOverSlider = false;
    _pressed.clear();
    _leave?.cancel();
  }

  void _close() {
    _isClosing = true;
    _overlay.close();
    _isClosing = false;
  }

  void _handleEscape() {
    // The focus on a slider that goes would fall to the page.
    if (_partNode.hasFocus) _buttonNode.requestFocus();
  }

  void _syncAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _sync();
  });

  /// Opens or closes the slider. A mouse that leaves gets a moment to come
  /// back before it closes; a change of the clip leaves that moment running.
  void _sync() {
    if (!mounted) return;
    final mayShow = _canOpen && !_isDismissed;
    if (mayShow && !_isHovered && !_keyFocus.isOn) {
      if (_overlay.isOpen && !(_leave?.isActive ?? false)) {
        _leave = Timer(tooltipLeaveDelay, _close);
      }
      return;
    }
    _leave?.cancel();
    mayShow ? _overlay.open() : _close();
  }
}
