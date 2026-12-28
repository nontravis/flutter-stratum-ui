/// What a browser tells of one wheel event and Flutter does not pass on.
class BrowserWheelNote {
  const new({
    required this.timeStamp,
    this.isMomentum,
    this.isTrackpad = false,
    this.travelScale = 1,
  });

  /// The time stamp Flutter gives its event of the same wheel event.
  final Duration timeStamp;

  /// Whether momentum moved the wheel, with the fingers off the trackpad; null
  /// when the browser does not say.
  final bool? isMomentum;

  /// Whether a trackpad sent the event though Flutter calls it a mouse.
  final bool isTrackpad;

  /// How many times Flutter's own delta the event travelled.
  final double travelScale;
}
