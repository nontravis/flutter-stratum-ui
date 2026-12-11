import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_pane.dart';
import 'package:stratum_ui_widgetbook/kit/docs/markdown_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/section_heading.dart';
import 'package:stratum_ui_widgetbook/kit/docs/toolbar_locale.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// The pane width from which the two cards sit side by side.
const doDontStackWidth = 560.0;

const _doBorderLight = Color(0xFF2E7D32);
const _doBorderDark = Color(0xFF81C784);
const _cardBorderWidth = 1.5;
const _cardRadius = 8.0;
const _cardPadding = 12.0;
const _cardGap = 12.0;
const _lineGap = 8.0;
const _bullet = '•';

/// The Do and Don't cards, side by side, or stacked when the pane is narrow.
///
/// Draws nothing when both lists are empty.
class DoDontDocBlock extends DocBlock {
  const DoDontDocBlock({required this.dos, required this.donts, super.key});

  final List<String> dos;
  final List<String> donts;

  @override
  Widget build(BuildContext context) {
    if (dos.isEmpty && donts.isEmpty) return const SizedBox.shrink();
    final look = docsPaneLook(context);
    final locale = toolbarLocale(context);
    final doBorder = look.brightness == Brightness.dark
        ? _doBorderDark
        : _doBorderLight;
    final cards = [
      if (dos.isNotEmpty)
        _NoteCard(
          title: CatalogText.doLabel.resolve(locale),
          icon: PhosphorIconsFill.checkCircle,
          color: doBorder,
          lines: dos,
        ),
      if (donts.isNotEmpty)
        _NoteCard(
          title: CatalogText.dontLabel.resolve(locale),
          icon: PhosphorIconsFill.xCircle,
          color: look.error,
          lines: donts,
        ),
    ];
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(CatalogText.doAndDont.resolve(locale)),
        LayoutBuilder(
          builder: (context, constraints) =>
              cards.length == 2 && constraints.maxWidth >= doDontStackWidth
              ? RowLayout(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  gap: _cardGap,
                  children: [for (final card in cards) Expanded(child: card)],
                )
              : ColumnLayout(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  gap: _cardGap,
                  children: cards,
                ),
        ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.lines,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final body = DefaultTextStyle.of(context).style;
    final bulletStyle = body.copyWith(color: docsPaneLook(context).onSurface);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: color, width: _cardBorderWidth),
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_cardPadding),
        child: ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: _lineGap,
          children: [
            RowLayout(
              gap: _lineGap,
              children: [
                Icon(icon, color: color),
                Text(title, style: body.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            for (final line in lines)
              if (lines.length == 1)
                MarkdownText(line)
              else
                _BulletLine(line, bulletStyle),
          ],
        ),
      ),
    );
  }
}

/// One line of a card with several, a bullet before its markdown.
///
/// The bullet is drawn for the eye only, so a screen reader reads the line
/// once, and the line's own column keeps wrapped text under the text.
class _BulletLine extends StatelessWidget {
  const _BulletLine(this.line, this.bulletStyle);

  final String line;
  final TextStyle bulletStyle;

  @override
  Widget build(BuildContext context) => RowLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: _lineGap,
    children: [
      ExcludeSemantics(child: Text(_bullet, style: bulletStyle)),
      Expanded(child: MarkdownText(line)),
    ],
  );
}
