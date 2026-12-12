import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

const String _windowSizeUri =
    'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

const String _widgetSizeUri =
    'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

/// Whether [element] is the `WindowSize` enum, matched by its declaring
/// library so every import path and alias resolves to it.
bool isWindowSizeElement(Element? element) =>
    _isEnum(element, 'WindowSize', _windowSizeUri);

bool isWindowSize(DartType? type) =>
    type is InterfaceType && isWindowSizeElement(type.element);

bool isWidgetSize(DartType? type) =>
    type is InterfaceType &&
    _isEnum(type.element, 'WidgetSize', _widgetSizeUri);

bool isNumeric(DartType? type) =>
    type is InterfaceType &&
    (type.isDartCoreNum || type.isDartCoreInt || type.isDartCoreDouble);

bool _isEnum(Element? element, String name, String libraryUri) =>
    element is EnumElement &&
    element.name == name &&
    element.library.uri.toString() == libraryUri;
