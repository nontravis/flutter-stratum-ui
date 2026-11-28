import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// One field per `StratumLoadingMore` constructor param, the `argsType` of its
/// stories.
class LoadingMoreKnobs {
  const LoadingMoreKnobs({
    this.size = WidgetSize.small,
    this.themeMode,
    this.colored = false,
  });

  final WidgetSize? size;
  final ThemeMode? themeMode;
  final bool colored;
}
