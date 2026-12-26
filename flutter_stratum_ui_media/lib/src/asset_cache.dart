import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Takes assets by their full key, so with no `assets/` prefix of its own.
@internal
AudioCache assetCache = AudioCache(prefix: '');
