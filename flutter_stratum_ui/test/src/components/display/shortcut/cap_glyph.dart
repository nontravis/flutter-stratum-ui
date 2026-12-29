import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_key_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// What a cap draws for [glyph]: the text, or the key icon of that symbol.
Finder capGlyph(String glyph) => find.byWidgetPredicate(
  (widget) =>
      (widget is Text && widget.data == glyph) ||
      (widget is ShortcutKeyIcon && widget.symbol == glyph),
);

/// The style [capGlyph] draws [glyph] in.
TextStyle capGlyphStyle(WidgetTester tester, String glyph) =>
    glyphStyleOf(tester.widget(capGlyph(glyph)));

/// The style a cap's [glyph] widget, a text or a key icon, draws in.
TextStyle glyphStyleOf(Widget glyph) => switch (glyph) {
  Text(:final style?) || ShortcutKeyIcon(:final style) => style,
  _ => fail('$glyph draws no styled glyph'),
};

/// Every cap's glyph: each text and each key icon.
Finder get anyCapGlyph => find.byWidgetPredicate(
  (widget) => widget is Text || widget is ShortcutKeyIcon,
);
