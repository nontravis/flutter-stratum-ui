// ignore_for_file: implementation_imports, invalid_use_of_internal_member
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';

/// Makes Widgetbook's own chrome follow the keyboard-only focus ring rule.
///
/// Its navigation panel draws focus through Material `InkWell`, which reads
/// Flutter's highlight mode; a mouse press leaves that mode at traditional.
/// A hidden ring sets the touch mode, and a shown one hands the mode back.
abstract final class CatalogFocusMode {
  static VoidCallback? _uninstall;

  /// Starts following the rule; a second call does nothing.
  static void install() {
    if (_uninstall != null) return;
    final rule = FocusVisibility.instance;
    void follow() => _setStrategy(rule.value);
    // The rule reads a hidden strategy as hidden whatever the input, so the
    // first key after a press hands the mode back, then the rule decides.
    bool onKey(KeyEvent event) {
      if (!rule.value && rule.countsAsKeyInput(event)) {
        scheduleMicrotask(() {
          _setStrategy(true);
          rule.refresh();
          follow();
        });
      }
      return false;
    }

    rule.addListener(follow);
    HardwareKeyboard.instance.addHandler(onKey);
    follow();
    _uninstall = () {
      rule.removeListener(follow);
      HardwareKeyboard.instance.removeHandler(onKey);
      _setStrategy(true);
      _uninstall = null;
    };
  }

  /// Stops following the rule and hands the highlight mode back to Flutter.
  static void uninstall() => _uninstall?.call();

  static void _setStrategy(bool ringShown) {
    FocusManager.instance.highlightStrategy = ringShown
        ? FocusHighlightStrategy.automatic
        : FocusHighlightStrategy.alwaysTouch;
  }
}
