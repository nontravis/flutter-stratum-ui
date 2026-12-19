import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:vector_graphics/vector_graphics.dart' show BytesLoader;

// The decoded bytes of each artwork, so a rebuild or a second picture of the
// same artwork decodes its base64 data once.
final _decoded = Expando<ByteData>();

/// Hands the compiled data of a [StratumArtwork] to a `VectorGraphic` in the
/// frame that asks, so no placeholder shows.
///
/// Internal: not exported.
final class ConstantBytesLoader extends BytesLoader {
  /// Creates a loader of [artwork]; a canonical `const` artwork shares its
  /// loaded picture across every widget that draws it.
  const new(this.artwork);

  /// The artwork this loader draws.
  final StratumArtwork artwork;

  @override
  Future<ByteData> loadBytes(BuildContext? context) {
    final bytes = _decoded[artwork] ??= ByteData.sublistView(
      base64Decode(artwork.data),
    );
    return SynchronousFuture<ByteData>(bytes);
  }

  @override
  Object cacheKey(BuildContext? context) => _ArtworkKey(artwork);

  @override
  String toString() => 'ConstantBytesLoader(${artwork.name})';
}

// Equal by identity of the artwork, so a rebuild keeps the loaded picture and
// the cache never hashes the data.
@immutable
final class _ArtworkKey {
  const new(this.artwork);

  final StratumArtwork artwork;

  @override
  bool operator ==(Object other) =>
      other is _ArtworkKey && identical(other.artwork, artwork);

  @override
  int get hashCode => identityHashCode(artwork);
}
