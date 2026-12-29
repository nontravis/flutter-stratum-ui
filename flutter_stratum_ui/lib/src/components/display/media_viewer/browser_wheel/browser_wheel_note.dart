import 'dart:ui' show Offset;

/// What a browser tells of one wheel event and Flutter does not pass on.
class BrowserWheelNote {
  const new({
    required this.timeStamp,
    this.isMomentum,
    this.isTrackpad = false,
    this.travelScale = 1,
    this.notches = Offset.zero,
  });

  /// The time stamp Flutter gives its event of the same wheel event.
  final Duration timeStamp;

  /// Whether momentum moved the wheel, with the fingers off the trackpad; null
  /// when the browser does not say.
  final bool? isMomentum;

  /// Whether a trackpad surely sent the event, whatever Flutter calls it.
  final bool isTrackpad;

  /// How many times Flutter's own delta the event travelled, in logical px.
  final double travelScale;

  /// How far a mouse wheel turned, in notches; zero when nothing tells.
  final Offset notches;
}
