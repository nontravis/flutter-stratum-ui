import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart' show Color;

part 'generated/slider_track_look.freezed.dart';

/// The colors of a track.
///
/// Internal: no barrel exports this file.
@internal
@valueModel
class SliderTrackLook with _$SliderTrackLook {
  const new({
    required this.rail,
    required this.fill,
    required this.handle,
    required this.handleHovered,
    required this.handlePressed,
    required this.ring,
  });

  /// The brand tokens of [colors] while [colored], else the neutral ones.
  factory of(StratumColorTokens colors, {required bool colored}) {
    final button = colors.button;
    final normal = colored ? button.primary.normal : button.filled.normal;
    return SliderTrackLook(
      rail: colors.background.defaults.surfaceStrong,
      fill: normal,
      handle: normal,
      handleHovered: colored ? button.primary.hover : button.filled.hover,
      handlePressed: colored ? button.primary.active : button.filled.active,
      ring: colors.background.defaults.normal,
    );
  }

  // MARK: - Properties

  final Color rail;
  final Color fill;
  final Color handle;
  final Color handleHovered;
  final Color handlePressed;

  /// The band around a handle that cuts it out of the track.
  final Color ring;
}
