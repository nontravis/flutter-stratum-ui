/// Where the probe is, for the test that compiles it.
///
/// That test imports this file with the probe as the other branch, so a test
/// cache that reads imports runs it again when the probe, or the code the probe
/// reaches, changes.
const String probePath = 'test/media_viewer_browser_tab_probe.dart';
