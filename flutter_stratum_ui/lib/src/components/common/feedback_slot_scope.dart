import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The defaults a feedback surface hands to the controls in its slots, and the
/// slot widgets whose press it follows.
///
/// Package-internal: a `StratumButton` below it takes the style, size, and
/// theme mode it sets none of from the scope, a `StratumLinkText` below it
/// takes its outside mark, size, theme mode, and colors the same way, and
/// either runs one [afterPress] after its own press: that of the nearest
/// scope whose [slots] hold it and whose [afterPress] is set. A
/// `StratumTextInput` below it takes the size it sets none of. A scope below
/// another takes each default it leaves null from the nearer scope above.
class FeedbackSlotScope extends InheritedWidget {
  const new({
    super.key,
    required super.child,
    this.buttonStyle,
    this.buttonSize,
    this.buttonThemeMode,
    this.fieldSize,
    this.linkIsExternal,
    this.linkSize,
    this.linkThemeMode,
    this.linkStyle,
    this.slots,
    this.afterPress,
  });

  /// The style of a button that sets none; null leaves the button's own.
  final StratumButtonStyle? buttonStyle;

  /// The size of a button that sets none; null leaves the button's own.
  final WidgetSize? buttonSize;

  /// The theme mode of a button that sets none; null leaves the button's own.
  final ThemeMode? buttonThemeMode;

  /// The size of a text input that sets none; null leaves the field's own.
  final WidgetSize? fieldSize;

  /// Whether a link below opens outside the app; null leaves the link's own.
  final bool? linkIsExternal;

  /// The size of a link that sets none; null leaves the link's own.
  final WidgetSize? linkSize;

  /// The theme mode of a link that sets none; null leaves the link's own.
  final ThemeMode? linkThemeMode;

  /// The colors of a link, each under the ones its own `customStyle` sets;
  /// merged field by field with the scopes above.
  final StratumLinkTextStyle? linkStyle;

  /// The slot widgets that run [afterPress]; matched by identity.
  final List<Widget>? slots;

  /// Runs once after the press of a button that is one of [slots].
  final VoidCallback? afterPress;

  /// This scope's defaults over those of the [outer] scope above it.
  FeedbackSlotScope _over(FeedbackSlotScope outer) => FeedbackSlotScope(
    buttonStyle: buttonStyle ?? outer.buttonStyle,
    buttonSize: buttonSize ?? outer.buttonSize,
    buttonThemeMode: buttonThemeMode ?? outer.buttonThemeMode,
    fieldSize: fieldSize ?? outer.fieldSize,
    linkIsExternal: linkIsExternal ?? outer.linkIsExternal,
    linkSize: linkSize ?? outer.linkSize,
    linkThemeMode: linkThemeMode ?? outer.linkThemeMode,
    linkStyle: linkStyle?.over(outer.linkStyle) ?? outer.linkStyle,
    child: child,
  );

  /// This scope's defaults with [slots] and [afterPress] taken from [hook], the
  /// scope whose hook a control runs; a null [hook] clears both.
  FeedbackSlotScope _withHook(FeedbackSlotScope? hook) => FeedbackSlotScope(
    buttonStyle: buttonStyle,
    buttonSize: buttonSize,
    buttonThemeMode: buttonThemeMode,
    fieldSize: fieldSize,
    linkIsExternal: linkIsExternal,
    linkSize: linkSize,
    linkThemeMode: linkThemeMode,
    linkStyle: linkStyle,
    slots: hook?.slots,
    afterPress: hook?.afterPress,
    child: child,
  );

  bool _runsHookOf(Widget slot) =>
      afterPress != null &&
      (slots?.any((held) => identical(held, slot)) ?? false);

  /// The nearest scope above [context] with the defaults of the scopes above
  /// it filled in, or null when none stands.
  ///
  /// - [slot]: the control asking; the result's [slots] and [afterPress] are
  ///   those of the nearest scope that holds it with a hook, else null.
  static FeedbackSlotScope? maybeOf(BuildContext context, {Widget? slot}) {
    final nearest = context
        .getElementForInheritedWidgetOfExactType<FeedbackSlotScope>();
    if (nearest == null) return null;
    final scopes = [nearest];
    nearest.visitAncestorElements((ancestor) {
      if (ancestor is InheritedElement &&
          ancestor.widget is FeedbackSlotScope) {
        scopes.add(ancestor);
      }
      return true;
    });
    scopes.forEach(context.dependOnInheritedElement);
    final widgets = [
      for (final element in scopes) element.widget as FeedbackSlotScope,
    ];
    final hook = slot == null
        ? null
        : widgets.where((scope) => scope._runsHookOf(slot)).firstOrNull;
    return widgets.reversed
        .reduce((outer, inner) => inner._over(outer))
        ._withHook(hook);
  }

  @override
  bool updateShouldNotify(FeedbackSlotScope oldWidget) =>
      buttonStyle != oldWidget.buttonStyle ||
      buttonSize != oldWidget.buttonSize ||
      buttonThemeMode != oldWidget.buttonThemeMode ||
      fieldSize != oldWidget.fieldSize ||
      linkIsExternal != oldWidget.linkIsExternal ||
      linkSize != oldWidget.linkSize ||
      linkThemeMode != oldWidget.linkThemeMode ||
      linkStyle != oldWidget.linkStyle ||
      afterPress != oldWidget.afterPress ||
      !_sameSlots(slots, oldWidget.slots);

  static bool _sameSlots(List<Widget>? a, List<Widget>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }
}
