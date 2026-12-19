import 'package:flutter/widgets.dart';

/// Marks a top-level function of a stories file as one usage example.
final class UsageExample {
  /// Previews what `Widget f(BuildContext context)` draws; [fill] gives the
  /// stage a fixed height for a screen-filling component.
  const UsageExample.show({this.fill = false}) : host = null;

  /// Previews `void f(BuildContext context)` as a Run button, under [host].
  const UsageExample.run({this.host}) : fill = true;

  /// Shows `Widget f()` as code alone, with no preview.
  const UsageExample.setup() : fill = false, host = null;

  /// Whether the stage has a fixed height.
  final bool fill;

  /// Wraps the Run button's context, for an example that needs an ancestor.
  final Widget Function(BuildContext context, Widget child)? host;
}
