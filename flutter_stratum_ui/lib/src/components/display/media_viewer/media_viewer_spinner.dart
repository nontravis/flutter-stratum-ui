import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_load_wait.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's look of an item on its way: nothing until [wait] is late, then
/// a spinner, which stays unseen while something stands in for the item.
///
/// A screen reader hears once that the item loads either way.
class MediaViewerSpinner extends StatelessWidget {
  const new({
    super.key,
    this.spokenKey,
    this.progress,
    required this.wait,
    required this.isSpoken,
    this.isOverCover = false,
  });

  /// Keeps the spoken spinner as it moves, since a new one speaks again.
  final Key? spokenKey;

  /// The loaded share from 0 to 1; null when it is not known.
  final double? progress;

  /// The page's wait, which this look starts when none runs.
  final MediaViewerLoadWait wait;

  /// Whether a screen reader hears this one, as the one on the page in view.
  final bool isSpoken;

  /// Whether the item's cover lies under it, over which it draws bright on the
  /// chrome's dark ground.
  final bool isOverCover;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: wait,
    builder: (context, _) => _look(context),
  );

  Widget _look(BuildContext context) {
    wait.start();
    final isUnseen = wait.isStoodInFor;
    if (!wait.isLate || (isUnseen && !isSpoken)) return const SizedBox.shrink();
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    final style = isOverCover
        ? WidgetStyle(foregroundColor: theme.color.icon.defaults.primary)
        : null;
    return Opacity(
      opacity: isUnseen ? 0 : 1,
      alwaysIncludeSemantics: true,
      child: MediaQuery(
        // Unseen, it stands still and asks for no frames. Its ticker stays on,
        // since a spinner with none says nothing.
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: isUnseen || context.reducesMotion),
        child: ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsets.all(theme.space.xs2),
            borderRadius: BorderRadius.circular(theme.radius.full),
            backgroundColor: isOverCover ? mediaViewerPillColor(theme) : null,
          ),
          child: isSpoken
              ? StratumSpinner(
                  key: spokenKey,
                  type: progress == null
                      ? StratumSpinnerType.indeterminate
                      : StratumSpinnerType.progress,
                  value: progress,
                  themeMode: ThemeMode.dark,
                  customStyle: style,
                )
              : StratumSpinnerIndeterminate(
                  size: null,
                  themeMode: ThemeMode.dark,
                  customStyle: style,
                ),
        ),
      ),
    );
  }
}
