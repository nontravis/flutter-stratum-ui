import 'package:flutter/foundation.dart';

/// The platform an action runs on, which a test sets instead of the host's.
///
/// Read [isWeb] first: on the web [targetPlatform] names the browser's host
/// system.
final class MediaViewerPlatform {
  /// Creates the running platform; a set value replaces the detected one.
  const new({bool? isWeb, TargetPlatform? targetPlatform})
    : _isWeb = isWeb,
      _targetPlatform = targetPlatform;

  final bool? _isWeb;
  final TargetPlatform? _targetPlatform;

  /// Whether the app runs in a browser.
  bool get isWeb => _isWeb ?? kIsWeb;

  /// The system the app, or its browser, runs on.
  TargetPlatform get targetPlatform => _targetPlatform ?? defaultTargetPlatform;
}
