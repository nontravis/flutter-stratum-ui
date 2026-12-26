import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// The routes [context] sits under, nearest first, through nested navigators up
/// to the root.
@internal
List<ModalRoute<Object?>> enclosingRoutesOf(BuildContext context) {
  final routes = <ModalRoute<Object?>>[];
  var route = ModalRoute.of(context);
  while (route != null) {
    routes.add(route);
    final navigatorContext = route.navigator?.context;
    route = navigatorContext == null ? null : ModalRoute.of(navigatorContext);
  }
  return routes;
}

/// Whether no route covers any of [routes].
@internal
bool areAllCurrent(List<ModalRoute<Object?>> routes) =>
    routes.every((route) => route.isCurrent);
