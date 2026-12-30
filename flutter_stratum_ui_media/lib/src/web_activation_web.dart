import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Whether the person pressed or typed on this page, so that the browser has no
/// reason to refuse a play; null in a browser that does not tell.
bool? hasPageActivation() {
  final navigator = web.window.navigator;
  if (!(navigator as JSObject).has('userActivation')) return null;
  return navigator.userActivation.hasBeenActive;
}
