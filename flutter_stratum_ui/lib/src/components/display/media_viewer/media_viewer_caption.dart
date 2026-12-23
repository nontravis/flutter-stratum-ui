import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_box.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The current item's caption at the viewer's bottom.
///
/// Grows with the text scale and scrolls once taller than one third of the
/// viewer's height. The text is capped at the theme's reading width and
/// centered, and stays left-aligned.
class MediaViewerCaption extends StatelessWidget {
  const new({super.key, required this.text});

  /// The caption's text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final gap = theme.space.md;
    final style = StratumTextStyle.body.s14.darkTheme.colorPrimary.build(
      context,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height / 3,
      ),
      child: MediaViewerScrollBox(
        child: Padding(
          padding: EdgeInsets.all(gap),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: theme.layouts.maxWidthRead),
              child: SizedBox(
                width: double.infinity,
                child: Text(text, style: style),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
