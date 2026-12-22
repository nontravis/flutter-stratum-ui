import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The recipe of a section heading.
final _headingStyle = StratumTextStyle.header.s20;

/// The recipe of a cell caption.
final _captionStyle = StratumTextStyle.body.s12.colorTertiary;

/// The gap between cells and between lines of cells.
const _cellGap = 8.0;

/// The gap between sections.
const _sectionGap = 24.0;

/// One cell of a Variants section: a component with its value under it.
final class VariantCell {
  const VariantCell({
    required this.caption,
    required this.child,
    this.onColor = false,
  });

  final String caption;
  final Widget child;

  /// Whether [child] sits on the brand surface, as a look that paints for a
  /// dark or colored surface needs.
  final bool onColor;
}

/// One variant group: its property's name, then its cells.
final class VariantSection {
  const VariantSection({
    required this.title,
    required this.cells,
    this.onColor = false,
  });

  final String title;
  final List<VariantCell> cells;

  /// Whether every cell sits on the brand surface.
  final bool onColor;
}

/// The Variants story body: each section as a heading over a wrapping row of
/// captioned cells, in a column that scrolls.
class VariantsGrid extends StatelessWidget {
  const VariantsGrid({super.key, required this.sections});

  final List<VariantSection> sections;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    scroll: const Scroll(),
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: _sectionGap,
    children: [for (final section in sections) _Section(section: section)],
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.section});

  final VariantSection section;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: _cellGap,
    children: [
      Semantics(
        header: true,
        child: Text(section.title, style: _headingStyle.build(context)),
      ),
      WrapLayout(
        gap: _cellGap,
        runGap: _cellGap,
        children: [
          for (final cell in section.cells)
            _Cell(cell: cell, onColor: section.onColor || cell.onColor),
        ],
      ),
    ],
  );
}

class _Cell extends StatelessWidget {
  const _Cell({required this.cell, required this.onColor});

  final VariantCell cell;
  final bool onColor;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: _cellGap / 2,
    children: [
      if (onColor) onBrandSurface(context, cell.child) else cell.child,
      Text(cell.caption, style: _captionStyle.build(context)),
    ],
  );
}

/// [child] on the brand surface, the surface a white look of a light theme
/// paints for.
Widget onBrandSurface(BuildContext context, Widget child) => ContainerLayout(
  style: WidgetStyle(
    backgroundColor: context.theme.color.brand.normal,
    borderRadius: BorderRadius.circular(context.theme.radius.md),
    padding: SpaceDirectional.insetAll(context.theme.space.sm),
  ),
  child: child,
);
