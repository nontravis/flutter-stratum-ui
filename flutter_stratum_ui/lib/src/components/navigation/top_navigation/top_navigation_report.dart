import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

/// Reports [notes] as one error of the bar named [widgetName], or nothing when
/// there are none. Returns true so an `assert` can call it; the bar keeps
/// building.
bool reportTopNavigation(String widgetName, List<String> notes) {
  if (notes.isEmpty) return true;
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: FlutterError('$widgetName: ${notes.join(' ')}'),
      library: 'stratum_ui',
    ),
  );
  return true;
}

/// What is wrong with the look of a minimize [button]: it should be ghost and
/// large.
List<String> minimizeButtonNotes(StratumIconButton? button) {
  if (button == null) return const [];
  final size = button.size;
  final sizeName = size?.name ?? 'the default';
  final wrongStyle =
      'minimizeButton uses style ${button.style.name}; it should use the '
      'ghost style.';
  final wrongSize =
      'minimizeButton uses size $sizeName; it should use the large size.';
  return [
    if (button.style != StratumButtonStyle.ghost) wrongStyle,
    if (size != WidgetSize.large) wrongSize,
  ];
}

/// What is wrong with the look of a search [field]: it should be outline, and
/// medium or unsized.
List<String> searchFieldNotes(StratumTextInput field) {
  final size = field.size;
  final wrongStyle =
      'searchField uses style ${field.style.name}; it should use the outline '
      'style.';
  return [
    if (field.style != StratumFieldStyle.outline) wrongStyle,
    if (size != null && size != WidgetSize.medium)
      'searchField uses size ${size.name}; it should use the medium size.',
  ];
}
