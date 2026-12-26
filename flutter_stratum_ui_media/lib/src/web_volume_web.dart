import 'package:web/web.dart' as web;

/// A volume an element does not have by itself, so reading it back proves the
/// write.
const _probe = 0.3;

/// An iPhone browser answers the written volume at once and 1 again after
/// about 700 ms, so the read waits longer than that.
const _settle = Duration(seconds: 1);

Future<bool>? _answer;

/// Whether this browser keeps a volume a page sets; asked once.
Future<bool> canSetWebVolume() => _answer ??= _ask();

Future<bool> _ask() async {
  final element = web.HTMLAudioElement()..volume = _probe;
  await Future<void>.delayed(_settle);
  return element.volume == _probe;
}
