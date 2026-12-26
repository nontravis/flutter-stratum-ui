import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';

/// Whether the primary focus sits on a preview.
bool previewHasFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumMediaPreview>() !=
    null;
