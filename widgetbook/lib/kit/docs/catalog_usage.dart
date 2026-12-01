import 'package:flutter/widgets.dart';

/// One usage example of a component page: its code and how the page runs it.
sealed class CatalogUsage {
  const CatalogUsage({required this.code, this.caption});

  /// The exact source of the example, shown highlighted.
  final String code;

  /// The one-line note above the code, or null.
  final String? caption;
}

/// An example whose result the page draws live above [code].
final class ShowUsage extends CatalogUsage {
  const ShowUsage({
    required super.code,
    super.caption,
    required this.build,
    this.fill = false,
  });

  final WidgetBuilder build;

  /// Whether the stage has a fixed height.
  final bool fill;
}

/// An example the page runs from a Run button.
final class RunUsage extends CatalogUsage {
  const RunUsage({
    required super.code,
    super.caption,
    required this.run,
    this.host,
  });

  final void Function(BuildContext context) run;

  /// Wraps the Run button's context, for an example that needs an ancestor.
  final Widget Function(BuildContext context, Widget child)? host;
}

/// An example shown as code alone.
final class SetupUsage extends CatalogUsage {
  const SetupUsage({required super.code, super.caption, required this.source});

  /// Keeps the function compiled; the page never calls it.
  final Widget Function() source;
}
