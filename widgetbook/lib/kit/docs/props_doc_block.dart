import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/section_heading.dart';
import 'package:stratum_ui_widgetbook/kit/docs/toolbar_locale.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// The prop table under its heading; nothing when [args] is empty.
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
        ArgsDocBlock(args: args),
      ],
    );
  }
}
