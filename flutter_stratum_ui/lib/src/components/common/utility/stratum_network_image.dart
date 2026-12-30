import 'dart:async' show scheduleMicrotask, unawaited;

import 'package:cached_network_image/cached_network_image.dart'
    show CachedNetworkImageProvider;
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart'
    show ImageRenderMethodForWeb;
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';

/// Loads a picture from a web address and keeps it on device platforms; on the
/// web the browser's cache serves it.
///
/// Every component that takes an [ImageProvider] takes it unchanged.
@immutable
class StratumNetworkImage extends ImageProvider<StratumNetworkImage> {
  /// Creates a source for the picture at [url].
  new(this.url, {this.cacheKey, Map<String, String>? headers})
    : headers = headers == null ? null : Map.unmodifiable(headers);

  /// The picture's web address.
  final String url;

  /// The name of the saved copy; null names it by [url].
  ///
  /// The copy is keyed by this name or [url], never by [headers]: when the
  /// headers differ per user, give each user their own key.
  final String? cacheKey;

  /// The headers sent with each download.
  ///
  /// The saved copy ignores them: see [cacheKey]. On the web, the server must
  /// allow them through CORS.
  ///
  /// They follow cross-origin redirects: send a credential in `Authorization`,
  /// which a cross-origin hop drops, or point [url] at the final host.
  final Map<String, String>? headers;

  /// The provider that downloads and saves the picture.
  late final CachedNetworkImageProvider _inner = CachedNetworkImageProvider(
    url,
    cacheKey: cacheKey,
    headers: headers,
    // A browser image request carries no headers, so only a picture with
    // some headers takes the HTTP request; the rest keep the browser's
    // cache.
    imageRenderMethodForWeb: headers == null || headers!.isEmpty
        ? ImageRenderMethodForWeb.HtmlImage
        : ImageRenderMethodForWeb.HttpGet,
  );

  @override
  Future<StratumNetworkImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<StratumNetworkImage>(this);

  @override
  ImageStreamCompleter loadImage(
    StratumNetworkImage key,
    ImageDecoderCallback decode,
  ) {
    // The inner provider evicts only its own key on a failure, so the image
    // cache would keep the failed completer under this source's key. The
    // ephemeral listener goes away on the first picture or the first error, so
    // a failed refresh never evicts a picture that already showed, nor
    // removes the stored copy that showed. A load that ends with no picture
    // may have stored a body that is no picture, which would fail every later
    // load until it expires, so the stored copy goes too. A picture a guard
    // refuses is one, so its copy stays and the next load downloads nothing.
    return _inner.loadImage(_inner, decode)..addEphemeralErrorListener(
      (error, _) => scheduleMicrotask(() {
        PaintingBinding.instance.imageCache.evict(key);
        if (error is! PictureRefusedError) unawaited(_dropStoredCopy());
      }),
    );
  }

  /// Removes the stored copy of this picture; a failure to remove it is
  /// dropped, since the next load downloads again.
  Future<void> _dropStoredCopy() async {
    try {
      await CachedNetworkImageProvider.defaultCacheManager.removeFile(
        cacheKey ?? url,
      );
    } on Object {
      // The store may not hold the copy, or may not exist on this platform.
    }
  }

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is StratumNetworkImage &&
      other.url == url &&
      other.cacheKey == cacheKey &&
      mapEquals(other.headers, headers);

  @override
  int get hashCode => Object.hash(
    url,
    cacheKey,
    headers == null
        ? null
        : Object.hashAllUnordered(
            headers!.entries.map((e) => Object.hash(e.key, e.value)),
          ),
  );
}
