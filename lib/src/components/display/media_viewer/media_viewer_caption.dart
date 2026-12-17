import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The current item's caption at the viewer's bottom.
///
/// Grows with the text scale and scrolls once taller than one third of the
/// viewer's height.
class MediaViewerCaption extends StatelessWidget {
  const new({super.key, required this.text});

  /// The caption's text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final gap = StratumTheme.of(context).space.md;
    final style = StratumTextStyle.body.s14.darkTheme.colorPrimary.build(
      context,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height / 3,
      ),
      child: ListViewLayout.builder(
        shrinkWrap: true,
        itemCount: 1,
        itemBuilder: (_, _) => Padding(
          padding: EdgeInsets.all(gap),
          child: Text(text, style: style),
        ),
      ),
    );
  }
}
