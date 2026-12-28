import 'dart:ui' show Offset;

/// The places of a moving finger or wheel, and its speed over the last
/// [window].
///
/// The speed is the travel over the time it took, so it never points against
/// the travel, as a curve fitted through uneven frames can.
class MediaViewerTravel {
  new({required this.window});

  /// How far back from the last place the speed looks.
  final Duration window;

  final _places = <_Place>[];

  /// When the last place was noted; null before the first.
  Duration? get lastAt => _places.lastOrNull?.at;

  /// Notes the place [offset], counted from anywhere, at [at].
  void add(Duration at, Offset offset) {
    _places.add(_Place(at, offset));
    while (_places.length > 2 && at - _places.first.at > window) {
      _places.removeAt(0);
    }
  }

  /// Forgets every place.
  void clear() => _places.clear();

  /// The longest time between two places noted since [from]; zero when there
  /// are none.
  Duration longestGapSince(Duration from) {
    var longest = Duration.zero;
    for (var i = 1; i < _places.length; i++) {
      final gap = _places[i].at - _places[i - 1].at;
      if (_places[i].at >= from && gap > longest) longest = gap;
    }
    return longest;
  }

  /// The speed over the last [window], in px per ms; zero before two places.
  Offset get speed {
    if (_places.length < 2) return Offset.zero;
    final last = _places.last;
    final first = _places.firstWhere((place) => last.at - place.at <= window);
    final time = last.at - first.at;
    if (time <= Duration.zero) return Offset.zero;
    return (last.offset - first.offset) *
        (Duration.microsecondsPerMillisecond / time.inMicroseconds);
  }
}

class _Place {
  const new(this.at, this.offset);

  final Duration at;
  final Offset offset;
}
