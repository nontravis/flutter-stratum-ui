import 'dart:async';
import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';

import 'artwork_catalog_entry.dart';
import 'flags_filter.dart';

/// Lists [entries] as tiles, each placed with `StratumArtworkImage` and named
/// on its tile, above a field that keeps only the tiles whose Thai name,
/// English name, or code holds the typed text.
///
/// A tap, or Enter or Space on a focused tile, copies the constant name
/// [constantOf] gives and announces it. A null [size] leaves the artwork's
/// default size in charge.
class ArtworkTileGrid<T extends ArtworkCatalogEntry> extends StatefulWidget {
  /// Creates a grid of [entries], each tile keyed `'$tileKeyPrefix.<name>'`.
  const ArtworkTileGrid({
    super.key,
    required this.entries,
    required this.filterLabel,
    required this.tileKeyPrefix,
    required this.artworkOf,
    required this.constantOf,
    this.size,
  });

  /// Every tile of the page, before the filter.
  final List<T> entries;

  /// The label of the filter field.
  final SampleText filterLabel;

  /// The prefix of each tile's `ValueKey` string.
  final String tileKeyPrefix;

  /// The artwork a tile draws for an entry.
  final StratumArtwork Function(T entry) artworkOf;

  /// The code that places an entry, such as `StratumCircleFlags.thailand`.
  final String Function(T entry) constantOf;

  /// The size in px of every tile's artwork, or null for the default size.
  final double? size;

  @override
  State<ArtworkTileGrid<T>> createState() => _ArtworkTileGridState<T>();
}

class _ArtworkTileGridState<T extends ArtworkCatalogEntry>
    extends State<ArtworkTileGrid<T>> {
  static const double _tileWidth = 160;

  late var _shown = widget.entries;

  /// The confirmation of the last copy, or null before any copy.
  String? _confirmation;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_measureAgain);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_measureAgain);
    super.dispose();
  }

  /// Rebuilds so the tile height follows a font that loaded after the first
  /// measure.
  void _measureAgain() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Material(
      type: MaterialType.transparency,
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: theme.space.md,
        children: [
          TextField(
            decoration: InputDecoration(
              labelText: widget.filterLabel.of(context),
            ),
            onChanged: (text) =>
                setState(() => _shown = filterArtwork(widget.entries, text)),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => GridViewLayout.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: _tileWidth,
                  mainAxisExtent: _tileHeight(context, constraints.maxWidth),
                ),
                itemCount: _shown.length,
                itemBuilder: (context, index) => _ArtworkTile(
                  tileKey: ValueKey(
                    '${widget.tileKeyPrefix}.${_shown[index].dartName}',
                  ),
                  entry: _shown[index],
                  artwork: widget.artworkOf(_shown[index]),
                  size: widget.size,
                  copiedName: widget.constantOf(_shown[index]),
                  onCopy: _copy,
                ),
              ),
            ),
          ),
          if (_confirmation case final confirmation?)
            Material(
              elevation: 4,
              child: ContainerLayout(
                style: WidgetStyle(padding: EdgeInsets.all(theme.space.sm)),
                child: Text(confirmation),
              ),
            ),
        ],
      ),
    );
  }

  /// Copies [name] to the clipboard, then shows the confirmation below the
  /// grid and announces it.
  Future<void> _copy(String name) async {
    try {
      await Clipboard.setData(ClipboardData(text: name));
    } on PlatformException {
      return;
    }
    if (!mounted) return;
    final confirmation = '${CatalogText.copied.of(context)} $name';
    setState(() => _confirmation = confirmation);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        confirmation,
        Directionality.of(context),
      ),
    );
  }

  /// The height of a tile in a grid [gridWidth] wide: the artwork above the
  /// longest name of the toolbar language wrapped at the tile's width, above
  /// one line for the code, at the text scale in force.
  double _tileHeight(BuildContext context, double gridWidth) {
    final gap = context.theme.space.sm;
    final columns = max(1, (gridWidth / _tileWidth).ceil());
    final textWidth = max(0.0, gridWidth / columns - gap * 2);
    final locale = Localizations.localeOf(context);
    final longestName = widget.entries
        .map((entry) => entry.names.displayName(locale))
        .reduce((a, b) => a.length >= b.length ? a : b);
    final nameHeight = _textHeight(context, longestName, textWidth);
    final codeHeight = _textHeight(context, '0', textWidth);
    final artworkSize = widget.size ?? StratumArtworkImage.defaultSize;
    return artworkSize + gap + nameHeight + gap + codeHeight + gap * 2;
  }

  double _textHeight(BuildContext context, String text, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: StratumTextStyle.body.s12.build(context),
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maxWidth);
    final height = painter.height;
    painter.dispose();
    return height;
  }
}

/// One flag or bank logo: its artwork above its display name and code, a
/// button that hands [copiedName] to [onCopy].
class _ArtworkTile extends StatelessWidget {
  const _ArtworkTile({
    required this.tileKey,
    required this.entry,
    required this.artwork,
    required this.size,
    required this.copiedName,
    required this.onCopy,
  });

  final Key tileKey;
  final ArtworkCatalogEntry entry;
  final StratumArtwork artwork;
  final double? size;
  final String copiedName;
  final Future<void> Function(String name) onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final name = artwork.displayName(Localizations.localeOf(context));
    final code = entry.code;
    return StratumInkWell(
      key: tileKey,
      onTap: () => onCopy(copiedName),
      semantics: SemanticsProperties(
        button: true,
        label: code == null ? name : '$name $code',
      ),
      child: ExcludeSemantics(
        child: ColumnLayout(
          style: WidgetStyle(padding: EdgeInsets.all(theme.space.sm)),
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: theme.space.sm,
          children: [
            StratumArtworkImage.decorative(artwork, size: size),
            Text(
              name,
              textAlign: TextAlign.center,
              style: StratumTextStyle.body.s12.build(context),
            ),
            if (code != null)
              Text(
                code,
                textAlign: TextAlign.center,
                style: StratumTextStyle.body.s12.build(context),
              ),
          ],
        ),
      ),
    );
  }
}
