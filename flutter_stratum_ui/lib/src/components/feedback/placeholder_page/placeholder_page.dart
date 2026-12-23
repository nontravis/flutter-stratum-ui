import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A page to place where a screen is not built yet: a title, and an icon
/// and a message only when passed, centered in the space its parent gives
/// it, with no app bar and no back action of its own.
///
/// The title defaults to the built-in placeholder page title, in Thai for
/// a Thai locale and in English otherwise. The text wraps, and the page
/// scrolls when it is taller than its space. The page fixes [icon]'s slot
/// at [iconSize] whatever size the icon itself asks for; the theme's
/// secondary icon color is only a default an icon with its own color
/// overrides.
class StratumPlaceholderPage extends StatelessWidget {
  const new({super.key, this.title, this.message, this.icon})
    : assert(
        title != '',
        'StratumPlaceholderPage.title must not be empty; pass null for the '
        'built-in title.',
      ),
      assert(
        message != '',
        'StratumPlaceholderPage.message must not be empty; pass null for no '
        'message.',
      );

  /// Replaces the built-in placeholder page title, on screen and for a
  /// screen reader; null shows the default title. An empty string asserts in
  /// debug builds; a release build shows it as given.
  final String? title;

  /// Shown below the title only when passed; it has no built-in text. An
  /// empty string asserts in debug builds, so pass null for no message; a
  /// release build shows it as given.
  final String? message;

  /// Shown above the title only when passed, laid out at [iconSize]
  /// whatever size [icon] itself asks for, and skipped by a screen reader.
  ///
  /// The page's secondary icon color is only a default: an [icon] that
  /// sets its own `color` keeps it.
  final Widget? icon;

  /// The size the page gives [icon], whatever the text scale.
  static const double iconSize = 48;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final icon = this.icon;
    final message = this.message;
    return ColumnLayout(
      style: const WidgetStyle(width: double.infinity, height: double.infinity),
      scroll: const Scroll(fillViewport: true),
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          ExcludeSemantics(
            child: ContainerLayout(
              style: const WidgetStyle(width: iconSize, height: iconSize),
              fit: BoxFit.contain,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: iconSize,
                  color: theme.color.icon.defaults.secondary,
                ),
                child: icon,
              ),
            ),
          ),
          Space.gap(theme.space.md),
        ],
        Semantics(
          container: true,
          header: true,
          child: Text(
            title ?? builtInLabelsOf(context).placeholderPageTitle,
            textAlign: TextAlign.center,
            style: StratumTextStyle.header.s20.colorPrimary.build(context),
          ),
        ),
        if (message != null) ...[
          Space.gap(theme.space.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: StratumTextStyle.body.s16.colorPrimary.build(context),
          ),
        ],
      ],
    );
  }
}
