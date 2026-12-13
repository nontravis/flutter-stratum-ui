import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_bundle.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';

/// Draws the file the active theme sets for [name] under `illustrations.files`.
///
/// With no size the art draws at its own size, shrunk to fit; one of [width]
/// and [height] sets that side and the other follows the art's ratio; both fit
/// the art inside that box. Missing art draws an empty box that reads like the
/// art, and a debug build reports the key.
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as one image node, in every look: the art, the empty
///   box of missing or failed art, and the art not yet parsed; an empty label
///   stops a debug build
/// - Adds no node for [StratumIllustration.decorative]; use it only beside text
///   that says what the art shows
class StratumIllustration extends StatefulWidget {
  const new(
    this.name, {
    super.key,
    this.width,
    this.height,
    required String this.semanticLabel,
  }) : assert(
         semanticLabel != '',
         'StratumIllustration.semanticLabel must not be empty; use '
         'StratumIllustration.decorative for art screen readers skip.',
       );

  /// Places art that adds nothing a screen reader needs, such as art beside
  /// text that already says what it shows; screen readers skip it.
  const new decorative(this.name, {super.key, this.width, this.height})
    : semanticLabel = null;

  /// The illustration to draw: a standard name or a project's own.
  final StratumIllustrationName name;

  /// A width in px; null follows [height] by the art's ratio, else the art's
  /// own width.
  final double? width;

  /// A height in px; null follows [width] by the art's ratio, else the art's
  /// own height.
  final double? height;

  /// The text a screen reader reads with the art as an image; null only for a
  /// [StratumIllustration.decorative] one, which adds no node.
  final String? semanticLabel;

  @override
  State<StratumIllustration> createState() => _StratumIllustrationState();
}

class _StratumIllustrationState extends State<StratumIllustration> {
  /// The art a parse is under way for, until that parse settles.
  IllustrationArtEntry? _awaiting;

  /// The size of the art of [_sizedKey] when the cache last held it, so an
  /// eviction does not collapse the box before the art parses again.
  Size? _size;
  String? _sizedKey;

  /// The message of the last missing-art error reported, so a rebuild with the
  /// same cause reports nothing more.
  String? _reported;

  @override
  Widget build(BuildContext context) {
    final data = context.themeData();
    final tint = IllustrationTint.maybeOf(context);
    final ref = _artFor(data, isTinted: tint != null);
    if (ref != null && _needsParse(ref)) _prepare(context, ref);
    if (ref == null || IllustrationArtCache.failed(ref.key, ref.roles)) {
      if (kDebugMode) _reportMissing(data, ref);
      return _emptyBox();
    }
    _reported = null;
    final size = _sizeOf(ref.key);
    if (size == null) return _emptyBox();
    final art = IllustrationArtCache.art(ref.key, ref.roles);
    final box = ContainerLayout(
      style: WidgetStyle(width: widget.width, height: widget.height),
      fit: BoxFit.contain,
      child: SizedBox.fromSize(
        size: size,
        child: CustomPaint(
          painter: _ArtPainter(ref, art?.picture, _handleMissingArt),
        ),
      ),
    );
    return _read(
      tint == null
          ? box
          : ColorFiltered(
              colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
              child: box,
            ),
    );
  }

  /// The empty box of the requested size, read like the art.
  Widget _emptyBox() =>
      _read(SizedBox(width: widget.width, height: widget.height));

  /// [box] as one image node of the label, or skipped by screen readers for a
  /// decorative illustration.
  Widget _read(Widget box) {
    final label = widget.semanticLabel;
    if (label == null) return ExcludeSemantics(child: box);
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: box,
    );
  }

  /// Reports why [ref] has no art, once per cause.
  void _reportMissing(StratumThemeData data, IllustrationArtEntry? ref) {
    final key = widget.name.key;
    final keys = data.illustrationFiles.keys.toList()..sort();
    final sets = keys.isEmpty
        ? 'it sets no illustration'
        : 'it sets: ${keys.join(', ')}';
    final message = ref == null
        ? 'The active theme sets no file for the illustration "$key". Add '
              'the key under `illustrations.files` of the theme; $sets.'
        : 'The file "${ref.key}" that the theme sets for the illustration '
              '"$key" under `illustrations.files` failed to load or parse.';
    if (_reported == message) return;
    _reported = message;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: FlutterError(message),
        library: 'flutter_stratum_ui',
        context: ErrorDescription('while building a StratumIllustration'),
      ),
    );
  }

  /// The art's size from the cache, else the last one seen for [key].
  Size? _sizeOf(String key) {
    final cached = IllustrationArtCache.sizeOf(key);
    if (cached != null) {
      _size = cached;
      _sizedKey = key;
    }
    return cached ?? (_sizedKey == key ? _size : null);
  }

  /// The art of the active color set: a one-file illustration in the set's
  /// role colors, or opaque under a tint, and a pair's half by the set's
  /// brightness unmapped.
  IllustrationArtEntry? _artFor(
    StratumThemeData data, {
    required bool isTinted,
  }) => switch (data.illustrationFiles[widget.name.key]) {
    StratumSingleIllustrationFile(:final path) => (
      key: path,
      roles: isTinted
          ? StratumIllustrationRoles.opaque
          : data.illustrationRoles,
    ),
    // Null roles: a pair's file draws unmapped.
    StratumPairIllustrationFile(:final light, :final dark) => (
      key: data.themeMode == ThemeMode.dark ? dark : light,
      roles: null,
    ),
    null => null,
  };

  /// Whether [ref] is neither parsed nor failed. The cache can drop art at
  /// any time, so a build asks again rather than remembering.
  bool _needsParse(IllustrationArtEntry ref) =>
      IllustrationArtCache.art(ref.key, ref.roles) == null &&
      !IllustrationArtCache.failed(ref.key, ref.roles);

  /// Parses [ref] and builds again when that settles, unless the art
  /// changed meanwhile.
  void _prepare(BuildContext context, IllustrationArtEntry ref) {
    if (_awaiting == ref) return;
    _awaiting = ref;
    final bundle =
        themeAssetBundleOf(context) ?? DefaultAssetBundle.of(context);
    unawaited(
      IllustrationArtCache.prepare(bundle, [ref]).then((_) {
        if (!mounted || _awaiting != ref) return;
        setState(() => _awaiting = null);
      }),
    );
  }

  /// Builds again after a paint found its art dropped from the cache, so the
  /// build parses it again; a parse under way or a failed file needs none.
  void _handleMissingArt(IllustrationArtEntry ref) {
    if (_awaiting != null || IllustrationArtCache.failed(ref.key, ref.roles)) {
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }
}

/// Paints the cached art at the size it is given.
///
/// It reads the cache on each paint and draws what the cache holds then,
/// since the cache disposes the art it drops and a disposed picture cannot
/// draw. The picture it keeps from build time only tells new art from old.
class _ArtPainter extends CustomPainter {
  const new(this.ref, this.picture, this.onMissing);

  final IllustrationArtEntry ref;

  /// The picture the cache held at build time, compared by identity to find
  /// new art and never drawn, since the cache may have disposed it by paint.
  final Picture? picture;

  /// Called when the cache holds no art for [ref] at paint time.
  final void Function(IllustrationArtEntry ref) onMissing;

  @override
  void paint(Canvas canvas, Size size) {
    final art = IllustrationArtCache.art(ref.key, ref.roles);
    if (art == null) {
      onMissing(ref);
      return;
    }
    canvas
      ..clipRect(Offset.zero & size)
      ..drawPicture(art.picture);
  }

  @override
  bool shouldRepaint(_ArtPainter oldDelegate) =>
      ref != oldDelegate.ref || !identical(picture, oldDelegate.picture);
}
