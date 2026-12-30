import 'package:flutter/foundation.dart' show ValueListenable;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's position text in a pill of the band color on its own row,
/// a gap under the top band, centered on the viewer's axis and wrapping whole
/// at a large text scale.
class MediaViewerCounter extends StatelessWidget {
  const new({
    super.key,
    required this.items,
    required this.index,
    this.positionLabelBuilder,
  });

  /// The items the viewer holds.
  final List<MediaViewerItem> items;

  /// The zero-based place of the item in view.
  final ValueListenable<int> index;

  /// Words the position of an item; null reads the built-in text.
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final builtIn = builtInLabelsOf(context).mediaPositionPhrase;
    final theme = StratumTheme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: theme.space.md,
        top: theme.space.sm,
        end: theme.space.md,
      ),
      child: Center(
        child: ContainerLayout(
          style: WidgetStyle(
            backgroundColor: mediaViewerPillColor(theme),
            borderRadius: BorderRadius.circular(theme.radius.full),
            padding: EdgeInsets.symmetric(
              horizontal: theme.space.sm,
              vertical: theme.space.xs2,
            ),
          ),
          child: ValueListenableBuilder<int>(
            valueListenable: index,
            builder: (context, index, _) => Text(
              _text(index, builtIn),
              textAlign: TextAlign.center,
              softWrap: true,
              style: StratumTextStyle.body.s14.medium.darkTheme.colorPrimary
                  .build(context)
                  .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ),
      ),
    );
  }

  String _text(int index, String Function(int position, int count) builtIn) {
    final position = index + 1;
    final count = items.length;
    return positionLabelBuilder?.call(position, count, items[index]) ??
        builtIn(position, count);
  }
}
