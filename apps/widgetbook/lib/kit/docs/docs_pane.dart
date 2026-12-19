// Widgetbook draws its docs pane under the SDK `Theme`, which `material_ui`'s
// `Theme` never sees, so the pane's look is read from the SDK one; this is the
// only file in lib/ that imports it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The colors and text styles of the docs pane around the doc blocks.
typedef DocsPaneLook = ({
  Brightness brightness,
  Color onSurface,
  Color codeSurface,
  Color accent,
  Color error,
  Color divider,
  TextStyle heading,
  TextStyle columnHeading,
  TextStyle cell,
});

/// The look of the docs pane Widgetbook draws around the doc blocks.
DocsPaneLook docsPaneLook(BuildContext context) {
  final theme = sdk.Theme.of(context);
  final scheme = theme.colorScheme;
  return (
    brightness: theme.brightness,
    onSurface: scheme.onSurface,
    codeSurface: scheme.surfaceContainerHighest,
    accent: scheme.primary,
    error: scheme.error,
    divider: theme.dividerColor,
    heading: theme.textTheme.titleMedium ?? const TextStyle(),
    columnHeading: theme.textTheme.titleSmall ?? const TextStyle(),
    cell: theme.textTheme.bodyMedium ?? const TextStyle(),
  );
}
