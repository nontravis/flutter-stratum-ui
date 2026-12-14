import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_pane.dart';
import 'package:stratum_ui_widgetbook/kit/docs/section_heading.dart';
import 'package:stratum_ui_widgetbook/kit/docs/toolbar_locale.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

const _edgePadding = 24.0;
const _columnPadding = 28.0;
const _headingRowHeight = 56.0;
const _rowHeight = 48.0;
const _rowPadding = 12.0;

/// The prop table under its heading; nothing when [args] is empty.
///
/// Each cell wraps its text, so a long value or description never squeezes
/// the column beside it below its heading.
class PropsDocBlock extends DocBlock {
  const PropsDocBlock({required this.args, super.key});

  final List<Arg<dynamic>> args;

  @override
  Widget build(BuildContext context) {
    if (args.isEmpty) return const SizedBox.shrink();
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(CatalogText.props.resolve(toolbarLocale(context))),
        _PropsTable(args: args),
      ],
    );
  }
}

class _PropsTable extends StatelessWidget {
  const _PropsTable({required this.args});

  final List<Arg<dynamic>> args;

  static const _headings = [
    CatalogText.propName,
    CatalogText.propValue,
    CatalogText.propDescription,
  ];

  @override
  Widget build(BuildContext context) {
    final look = docsPaneLook(context);
    final locale = toolbarLocale(context);
    return Table(
      columnWidths: const {
        0: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.3)),
        1: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.3)),
        2: FlexColumnWidth(),
      },
      border: TableBorder(
        bottom: BorderSide(color: look.divider),
        horizontalInside: BorderSide(color: look.divider),
      ),
      children: [
        TableRow(
          children: [
            for (final (column, heading) in _headings.indexed)
              _cell(
                column,
                heading.resolve(locale),
                look.columnHeading,
                height: _headingRowHeight,
                isHeader: true,
              ),
          ],
        ),
        for (final arg in args)
          TableRow(
            children: [
              _cell(0, arg.name, look.cell),
              _cell(1, arg.value.toString(), look.cell),
              _cell(2, arg.description ?? '', look.cell),
            ],
          ),
      ],
    );
  }

  Widget _cell(
    int column,
    String text,
    TextStyle style, {
    double height = _rowHeight,
    bool isHeader = false,
  }) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: column == 0 ? _edgePadding : _columnPadding,
      end: column == _headings.length - 1 ? _edgePadding : _columnPadding,
      top: _rowPadding,
      bottom: _rowPadding,
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: height - 2 * _rowPadding),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          header: isHeader,
          child: Text(text, style: style),
        ),
      ),
    ),
  );
}
