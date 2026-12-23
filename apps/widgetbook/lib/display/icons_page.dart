import 'dart:async';
import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/stratum_duotone_icon.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';

import 'icons_catalog.g.dart';
import 'icons_catalog_entry.dart';
import 'icons_filter.dart';

/// Lists every glyph of the Figma icon set, each placed with `Icon`, or with
/// `StratumDuotoneIcon` in duotone, and named on its tile, above a field that
/// keeps only the glyphs whose name or Figma keywords hold the typed text.
///
/// Draws each tile in [weight]; a null [size] or [color] leaves the theme's
/// icon look in charge.
class IconsPage extends StatefulWidget {
  /// Creates the Icons page.
  const IconsPage({
    super.key,
    this.weight = IconWeight.regular,
    this.size,
    this.color,
  });

  /// The weight every tile draws.
  final IconWeight weight;

  /// The size in px of every glyph, or null for the theme's icon size.
  final double? size;

  /// The color of every glyph, or null for the theme's icon color.
  final Color? color;

  @override
  State<IconsPage> createState() => _IconsPageState();
}

class _IconsPageState extends State<IconsPage> {
  static const double _tileWidth = 200;

  /// The size `Icon` falls back to when neither it nor the theme sets one.
  static const double _fallbackGlyphSize = 24;

  /// The longest name of the set: the one that needs the most lines.
  static final String _longestName = iconsCatalog
      .map((entry) => entry.dartName)
      .reduce((a, b) => a.length >= b.length ? a : b);

  var _shown = iconsCatalog;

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
              labelText: CatalogText.filterGlyphs.of(context),
            ),
            onChanged: (text) =>
                setState(() => _shown = filterIcons(iconsCatalog, text)),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => GridViewLayout.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: _tileWidth,
                  mainAxisExtent: _tileHeight(context, constraints.maxWidth),
                ),
                itemCount: _shown.length,
                itemBuilder: (context, index) => _GlyphTile(
                  _shown[index],
                  weight: widget.weight,
                  size: widget.size,
                  color: widget.color,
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

  /// The height of a tile in a grid [gridWidth] wide: the glyph above the
  /// longest name wrapped at the tile's width, at the text scale in force.
  double _tileHeight(BuildContext context, double gridWidth) {
    final gap = context.theme.space.sm;
    final columns = max(1, (gridWidth / _tileWidth).ceil());
    final nameWidth = max(0.0, gridWidth / columns - gap * 2);
    final glyphSize =
        widget.size ?? IconTheme.of(context).size ?? _fallbackGlyphSize;
    final painter = TextPainter(
      text: TextSpan(
        text: _longestName,
        style: StratumTextStyle.body.s12.build(context),
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: nameWidth);
    final nameHeight = painter.height;
    painter.dispose();
    return glyphSize + gap + nameHeight + gap * 2;
  }
}

/// One glyph set: its glyph in [weight] above its Dart name, a button that
/// hands the name a copy carries to [onCopy].
class _GlyphTile extends StatelessWidget {
  const _GlyphTile(
    this.entry, {
    required this.weight,
    required this.size,
    required this.color,
    required this.onCopy,
  });

  final IconsCatalogEntry entry;
  final IconWeight weight;
  final double? size;
  final Color? color;
  final Future<void> Function(String name) onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final copiedName = '${weight.holder}.${entry.dartName}';
    return StratumInkWell(
      key: ValueKey('icons.tile.${entry.dartName}'),
      onTap: () => onCopy(copiedName),
      semantics: SemanticsProperties(button: true, label: copiedName),
      child: ExcludeSemantics(
        child: ColumnLayout(
          style: WidgetStyle(padding: EdgeInsets.all(theme.space.sm)),
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: theme.space.sm,
          children: [
            if (weight == IconWeight.duotone)
              StratumDuotoneIcon(entry.duotone, size: size, color: color)
            else
              Icon(entry.glyph(weight), size: size, color: color),
            Text(
              entry.dartName,
              textAlign: TextAlign.center,
              style: StratumTextStyle.body.s12.build(context),
            ),
          ],
        ),
      ),
    );
  }
}
