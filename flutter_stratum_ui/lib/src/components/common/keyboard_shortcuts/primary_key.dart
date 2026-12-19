import 'package:flutter/foundation.dart';

/// Whether `primary` means command on [platform]: macOS and iOS.
bool primaryIsCommand(TargetPlatform platform) =>
    platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;
