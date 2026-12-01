import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_pane.dart';

/// The gap above every docs section heading.
const docsSectionGap = 24.0;

/// The gap between a docs section heading and its content.
const docsHeadingGap = 8.0;

/// A docs section title in the docs pane's heading style.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: docsSectionGap, bottom: docsHeadingGap),
    child: Semantics(
      header: true,
      child: Text(text, style: docsPaneLook(context).heading),
    ),
  );
}
