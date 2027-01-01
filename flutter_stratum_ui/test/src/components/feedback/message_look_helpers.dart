import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderParagraph;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_controls.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_reflow.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';

const _ringSides = 2;

/// One theme of the package default set and the name a contrast-gap map
/// keys it by.
typedef BundledTheme = ({String name, StratumThemeData data});

/// The bundled themes that exist, light first.
List<BundledTheme> get bundledThemes =>
    [
          (name: 'light', data: defaultThemeSet.light),
          (name: 'dark', data: defaultThemeSet.dark),
          (name: 'highContrastLight', data: defaultThemeSet.highContrastLight),
          (name: 'highContrastDark', data: defaultThemeSet.highContrastDark),
        ]
        .where((theme) => theme.data != null)
        .map((theme) => (name: theme.name, data: theme.data!))
        .toList();

/// [child] on the page background of [theme], else [fakeTheme]: text
/// contrast reads against the surface an app paints behind the message.
Widget pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the package default theme set in [themeMode].
Widget defaultSetHost(Widget child, {required ThemeMode themeMode}) =>
    StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: themeMode,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );

/// The package default's dark theme data.
StratumThemeData get darkTheme => defaultThemeSet.dark!;

/// [child] under the package default's high-contrast light theme.
Widget highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [child] on the dark page background of the package default set, in dark
/// mode with the light theme still there to read, as an app has both.
Widget darkModePageHost(Widget child) => pageHost(
  StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.dark,
    child: child,
  ),
  theme: darkTheme,
);

/// Checks that the one strong warning message on screen draws the light
/// theme's content colors on the dark theme's amber fill: title, description,
/// icon, link, and the X, with the text at 4.5:1 or more.
void expectLightContentOnDarkWarning(
  WidgetTester tester,
  Finder subject, {
  required String title,
  required String description,
  required String link,
}) {
  final light = defaultThemeSet.light.color;
  final fill = darkTheme.color.background.color.warning;
  expect(fillColors(tester, subject).first, isSameColorAs(fill));
  for (final text in [title, description]) {
    final color = textStyleOf(tester, text).color!;
    expect(color, isSameColorAs(light.text.defaults.primary));
    final ratio = _contrastOf(Color.alphaBlend(color, fill), fill);
    expect(ratio, greaterThanOrEqualTo(4.5), reason: text);
  }
  final kindIcon = find.byIcon(PhosphorIconsFill.warningDiamond);
  expect(
    tester.widget<Icon>(kindIcon).color ??
        IconTheme.of(tester.element(kindIcon)).color,
    isSameColorAs(light.icon.defaults.primary),
  );
  final linkText = tester.renderObject<RenderParagraph>(
    find.textContaining(link, findRichText: true),
  );
  expect(
    linkText.text.style!.color,
    isSameColorAs(light.text.defaults.primary),
  );
  final x = find.descendant(
    of: find.byType(StratumModalCloseButton),
    matching: find.byIcon(PhosphorIconsRegular.x),
  );
  expect(
    tester.widget<Icon>(x).color,
    isSameColorAs(light.icon.defaults.secondary),
  );
}

double _contrastOf(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

/// The arguments of every [method] call the surface of [subject] paints.
List<List<Object?>> paintCalls(
  WidgetTester tester,
  Finder subject,
  Symbol method,
) {
  final calls = <List<Object?>>[];
  expect(
    tester.renderObject(subject),
    paints..everything((called, arguments) {
      if (called == method) calls.add(arguments);
      return true;
    }),
  );
  return calls;
}

Color _colorOf(List<Object?> call) => call.whereType<Paint>().single.color;

/// The visible fill colors the surface of [subject] paints, in paint order.
List<Color> fillColors(WidgetTester tester, Finder subject) =>
    [for (final call in paintCalls(tester, subject, #drawRRect)) _colorOf(call)]
        .where((color) => color.a > 0)
        .toList();

/// The color and width of each border ring the surface of [subject] paints.
List<({Color color, double width})> borderRings(
  WidgetTester tester,
  Finder subject,
) => [
  for (final call in paintCalls(tester, subject, #drawDRRect))
    (
      color: _colorOf(call),
      width:
          ((call[0]! as RRect).width - (call[1]! as RRect).width) / _ringSides,
    ),
];

TextStyle textStyleOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

/// The color the one icon of a message draws in: its own, else the icon theme
/// the body gives it.
Color iconColorOf(WidgetTester tester) {
  final icon = find.byType(Icon);
  return tester.widget<Icon>(icon).color ??
      IconTheme.of(tester.element(icon)).color!;
}

/// The colors the surface, border, icon, and text of a message draw.
typedef MessageColors = ({
  Color fill,
  Color? border,
  double borderWidth,
  Color icon,
  Color text,
});

/// Checks the fill, border ring, icon, and text colors of the one message
/// on screen against [colors].
void expectMessageColors(
  WidgetTester tester,
  Finder subject,
  MessageColors colors, {
  required String title,
  required String description,
}) {
  expect(fillColors(tester, subject), [isSameColorAs(colors.fill)]);
  final rings = borderRings(tester, subject);
  final border = colors.border;
  if (border == null) {
    expect(rings, isEmpty);
  } else {
    expect(rings, hasLength(1));
    expect(rings.single.color, isSameColorAs(border));
    expect(rings.single.width, colors.borderWidth);
  }
  expect(iconColorOf(tester), isSameColorAs(colors.icon));
  expect(textStyleOf(tester, title).color, isSameColorAs(colors.text));
  expect(textStyleOf(tester, description).color, isSameColorAs(colors.text));
}

/// The one color of [kind] among the four an alert palette holds.
T byKind<T>(FeedbackState kind, T info, T negative, T warning, T positive) =>
    switch (kind) {
      FeedbackState.info => info,
      FeedbackState.negative => negative,
      FeedbackState.warning => warning,
      FeedbackState.positive => positive,
    };

/// What an alert draws for [kind] and [accent], read from [fakeTheme].
MessageColors expectedAlertColors(
  FeedbackState kind,
  StratumFeedbackAccent accent,
) {
  final c = fakeTheme.color;
  final onWarning =
      kind == FeedbackState.warning && accent == StratumFeedbackAccent.strong;
  final softText = c.text.defaults.primary;
  return switch (accent) {
    StratumFeedbackAccent.light => (
      fill: c.background.control.popover,
      border: c.border.defaults.normal,
      borderWidth: MessageLook.lightBorderWidth,
      icon: byKind(
        kind,
        c.icon.color.blue,
        c.icon.color.negative,
        c.icon.color.warning,
        c.icon.color.positive,
      ),
      text: softText,
    ),
    StratumFeedbackAccent.medium => (
      fill: byKind(
        kind,
        c.background.subtle.blue,
        c.background.subtle.negative,
        c.background.subtle.warning,
        c.background.subtle.positive,
      ),
      border: byKind(
        kind,
        c.border.subtle.blue,
        c.border.subtle.negative,
        c.border.subtle.warning,
        c.border.subtle.positive,
      ),
      borderWidth: MessageLook.thinBorderWidth,
      icon: byKind(
        kind,
        c.icon.color.blue,
        c.icon.color.negative,
        c.icon.color.warning,
        c.icon.color.positive,
      ),
      text: softText,
    ),
    StratumFeedbackAccent.strong => (
      fill: byKind(
        kind,
        c.background.color.blue,
        c.background.color.negative,
        c.background.color.warning,
        c.background.color.positive,
      ),
      border: null,
      borderWidth: 0,
      icon: onWarning
          ? c.icon.defaults.primary
          : c.icon.defaults.primaryOnColor,
      text: onWarning ? softText : c.text.defaults.primaryOnColor,
    ),
  };
}

/// Checks the text contrast of every variant in every bundled theme.
///
/// A variant listed in [figmaGaps] under a theme's name draws the Figma
/// colors under the bar; it must fail the guideline there, so a pair listed
/// without a real gap fails the test instead of hiding. Every other pair
/// must pass it. A listed gap that names no bundled theme or no variant
/// fails too.
///
/// With [followsThemeModes] each theme is drawn as its mode of the package
/// default set, so a widget that reads another mode's tokens finds them.
///
/// A widget that reads its text as one merged node gives the default
/// guideline no text to match, so it passes with nothing checked: such a
/// widget passes [texts], the finder of the text widgets to check: large or
/// bold text at the large-text bar, the rest at the regular one, as the
/// default guideline sorts them.
Future<void> expectContrastInBundledThemes<T>(
  WidgetTester tester, {
  required Iterable<T> variants,
  required Widget Function(T variant) build,
  required Map<String, Set<T>> figmaGaps,
  Finder? texts,
  bool followsThemeModes = false,
}) async {
  final handle = tester.ensureSemantics();
  var checkedGaps = 0;
  for (final theme in bundledThemes) {
    for (final variant in variants) {
      final child = build(variant);
      await tester.pumpWidget(
        pageHost(
          followsThemeModes ? _inModeOf(theme.name, child) : child,
          theme: theme.data,
        ),
      );
      await tester.pumpAndSettle();
      final guideline = texts == null
          ? textContrastGuideline
          : _TextWidgetsContrast(texts);
      final isGap = figmaGaps[theme.name]?.contains(variant) ?? false;
      if (isGap) checkedGaps++;
      await expectLater(
        tester,
        isGap ? doesNotMeetGuideline(guideline) : meetsGuideline(guideline),
        reason: '${theme.name}: $variant',
      );
    }
  }
  handle.dispose();
  expect(
    checkedGaps,
    figmaGaps.values.expand((variants) => variants).length,
    reason: 'every listed gap names a bundled theme and a variant',
  );
}

/// [child] under the package default set in the mode of the bundled theme
/// [name].
Widget _inModeOf(String name, Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: name.toLowerCase().endsWith('dark')
      ? ThemeMode.dark
      : ThemeMode.light,
  highContrast: name.startsWith('highContrast')
      ? StratumHighContrastMode.on
      : StratumHighContrastMode.off,
  child: child,
);

/// The contrast of the text widgets the finder finds, each judged at the bar
/// of its own size and weight.
class _TextWidgetsContrast extends AccessibilityGuideline {
  new(Finder finder) : _regular = [], _large = [] {
    for (final element in finder.evaluate()) {
      final text = element.widget as Text;
      final style = DefaultTextStyle.of(element).style.merge(text.style);
      final isLarge =
          (style.fontSize ?? 0) >=
              MinimumTextContrastGuideline.kLargeTextMinimumSize ||
          (style.fontWeight == FontWeight.bold &&
              (style.fontSize ?? 0) >=
                  MinimumTextContrastGuideline.kBoldTextMinimumSize);
      (isLarge ? _large : _regular).add(find.byWidget(text));
    }
  }

  final List<Finder> _regular;
  final List<Finder> _large;

  @override
  String get description => 'Text widgets meet the contrast bars';

  @override
  FutureOr<Evaluation> evaluate(WidgetTester tester) async {
    var result = const Evaluation.pass();
    for (final finder in _regular) {
      result += await CustomMinimumContrastGuideline(finder: finder)
          .evaluate(tester);
    }
    for (final finder in _large) {
      result += await CustomMinimumContrastGuideline(
        finder: finder,
        minimumRatio: MinimumTextContrastGuideline.kMinimumRatioLargeText,
      ).evaluate(tester);
    }
    return result;
  }
}

/// Every kind on each accent.
final List<(FeedbackState, StratumFeedbackAccent)> alertKindsAndAccents = [
  for (final kind in FeedbackState.values)
    for (final accent in StratumFeedbackAccent.values) (kind, accent),
];

/// The kinds whose strong accent draws white or dark text under the 4.5:1
/// bar in each bundled theme, by the theme's name: the Figma colors, kept as
/// drawn.
const Map<String, Set<(FeedbackState, StratumFeedbackAccent)>>
alertFigmaContrastGaps = {
  'light': {
    (FeedbackState.info, StratumFeedbackAccent.strong),
    (FeedbackState.negative, StratumFeedbackAccent.strong),
    (FeedbackState.positive, StratumFeedbackAccent.strong),
  },
  'dark': {(FeedbackState.positive, StratumFeedbackAccent.strong)},
  'highContrastLight': {
    (FeedbackState.info, StratumFeedbackAccent.strong),
    (FeedbackState.negative, StratumFeedbackAccent.strong),
    (FeedbackState.positive, StratumFeedbackAccent.strong),
  },
  'highContrastDark': {(FeedbackState.positive, StratumFeedbackAccent.strong)},
};

/// The action labeled [label]; the link is found by its widget, since an
/// external link splits its words around the mark.
Finder _finderOf(String label) =>
    label == _linkLabel ? find.byType(StratumLinkText) : find.text(label);

enum _Alone { primaryButton, secondaryButton, link }

const _primaryLabel = 'Retry';
const _secondaryLabel = 'Dismiss';
const _linkLabel = 'Learn more';

/// One variant of a message widget, built with the actions a test passes,
/// and the button looks its row draws.
class MessageActionCase {
  const new({
    required this.name,
    required this.build,
    required this.primaryStyle,
    required this.secondaryStyle,
    required this.buttonSize,
    required this.linkSize,
    required this.gap,
    this.linkColor,
  });

  final String name;
  final Widget Function({
    StratumButton? primaryButton,
    StratumButton? secondaryButton,
    StratumLinkText? link,
    ThemeMode? themeMode,
  })
  build;
  final StratumButtonStyle primaryStyle;
  final StratumButtonStyle secondaryStyle;
  final WidgetSize buttonSize;
  final WidgetSize linkSize;

  /// The space between two actions of the row.
  final double gap;

  /// The color the link draws on the solid accent; null keeps the themed
  /// link color.
  final Color? linkColor;
}

/// The tests every message widget shares for its primary action, secondary
/// action, and link, drawn in the [order] of its row.
void messageActionTests({
  required List<MessageActionCase> cases,
  required MessageRowOrder order,
}) {
  final first = cases.first;
  final taps = <String>[];
  StratumButton action(String label) =>
      StratumButton(label: label, onPressed: () => taps.add(label));
  final link = StratumLinkText(
    text: _linkLabel,
    onPressed: () => taps.add(_linkLabel),
  );

  tearDown(taps.clear);

  for (final alone in _Alone.values) {
    testWidgets('shows only the actions that are passed: ${alone.name} alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          first.build(
            primaryButton: alone == _Alone.primaryButton
                ? action(_primaryLabel)
                : null,
            secondaryButton: alone == _Alone.secondaryButton
                ? action(_secondaryLabel)
                : null,
            link: alone == _Alone.link ? link : null,
          ),
        ),
      );

      expect(find.byType(MessageActionRow), findsOneWidget);
      expect(
        find.byType(StratumButton),
        alone == _Alone.link ? findsNothing : findsOneWidget,
      );
      expect(
        find.byType(StratumLinkText),
        alone == _Alone.link ? findsOneWidget : findsNothing,
      );
    });
  }

  for (final variant in cases) {
    testWidgets("a button the developer leaves unstyled takes its slot's "
        'default look: '
        '${variant.name}', (tester) async {
      await tester.pumpWidget(
        themedHost(
          variant.build(
            primaryButton: action(_primaryLabel),
            secondaryButton: action(_secondaryLabel),
            link: link,
          ),
        ),
      );

      final drawn = <String, double?>{};
      for (final (label, style) in [
        (_primaryLabel, variant.primaryStyle),
        (_secondaryLabel, variant.secondaryStyle),
      ]) {
        final button = find.widgetWithText(StratumButton, label);
        final scope = FeedbackSlotScope.maybeOf(tester.element(button))!;
        expect(scope.buttonStyle, style);
        expect(scope.buttonSize, variant.buttonSize);
        drawn[label] = textStyleOf(tester, label).fontSize;
      }
      for (final label in drawn.keys) {
        await tester.pumpWidget(
          themedHost(
            StratumButton(
              label: label,
              size: variant.buttonSize,
              onPressed: () {},
            ),
          ),
        );
        expect(drawn[label], textStyleOf(tester, label).fontSize);
      }
    });
  }

  for (final variant in cases) {
    testWidgets("a link the developer leaves unstyled takes its slot's size "
        'and color, and the row keeps its gap: '
        '${variant.name}', (tester) async {
      await tester.pumpWidget(
        themedHost(
          variant.build(
            primaryButton: action(_primaryLabel),
            secondaryButton: action(_secondaryLabel),
            link: link,
          ),
        ),
      );

      final drawnLink = find.byType(StratumLinkText);
      final scope = FeedbackSlotScope.maybeOf(tester.element(drawnLink))!;
      expect(scope.linkSize, variant.linkSize);
      expect(scope.linkStyle?.color, variant.linkColor);
      final words = tester
          .widget<Text>(
            find.descendant(of: drawnLink, matching: find.byType(Text)).first,
          )
          .style!;
      final linkColor = variant.linkColor;
      if (linkColor != null) expect(words.color, isSameColorAs(linkColor));
      final primary = tester.getRect(
        find.widgetWithText(StratumButton, _primaryLabel),
      );
      final secondary = tester.getRect(
        find.widgetWithText(StratumButton, _secondaryLabel),
      );
      expect(switch (order) {
        MessageRowOrder.block => secondary.left - primary.right,
        MessageRowOrder.inline => primary.left - secondary.right,
      }, variant.gap);
      await tester.pumpWidget(
        themedHost(
          StratumLinkText(text: 'x', size: variant.linkSize, onPressed: () {}),
        ),
      );
      final reference = tester
          .widget<Text>(
            find
                .descendant(
                  of: find.byType(StratumLinkText),
                  matching: find.byType(Text),
                )
                .first,
          )
          .style!;
      expect(words.fontSize, reference.fontSize);
    });
  }

  testWidgets('themeMode: draws the buttons and the link in the look of the '
      "widget's own mode", (tester) async {
    final inAppLink = StratumLinkText(
      text: _linkLabel,
      onPressed: link.onPressed,
      isExternal: false,
    );
    Future<({Color button, Color link})> colors() async {
      await tester.pumpAndSettle();
      return (
        button: textStyleOf(tester, _secondaryLabel).color!,
        link: textStyleOf(tester, _linkLabel).color!,
      );
    }

    Widget build({ThemeMode? themeMode}) => first.build(
      secondaryButton: action(_secondaryLabel),
      link: inAppLink,
      themeMode: themeMode,
    );

    await tester.pumpWidget(
      defaultSetHost(build(), themeMode: ThemeMode.light),
    );
    final light = await colors();
    await tester.pumpWidget(
      defaultSetHost(
        build(themeMode: ThemeMode.dark),
        themeMode: ThemeMode.light,
      ),
    );
    final widgetDark = await colors();
    await tester.pumpWidget(defaultSetHost(build(), themeMode: ThemeMode.dark));
    final appDark = await colors();

    expect(widgetDark.button, isNot(isSameColorAs(light.button)));
    expect(widgetDark.button, isSameColorAs(appDark.button));
    expect(widgetDark.link, isNot(isSameColorAs(light.link)));
    expect(widgetDark.link, isSameColorAs(appDark.link));
  });

  testWidgets(
    'pointer and drag: runs the handler of the action that is pressed by a '
    'tap',
    (tester) async {
      await tester.pumpWidget(
        themedHost(
          first.build(
            primaryButton: action(_primaryLabel),
            secondaryButton: action(_secondaryLabel),
            link: link,
          ),
        ),
      );

      for (final label in [_secondaryLabel, _linkLabel, _primaryLabel]) {
        await tester.tap(_finderOf(label));
        await tester.pump();
      }

      expect(taps, [_secondaryLabel, _linkLabel, _primaryLabel]);
    },
  );

  testWidgets('places the actions in the order of the row', (tester) async {
    await tester.pumpWidget(
      themedHost(
        first.build(
          primaryButton: action(_primaryLabel),
          secondaryButton: action(_secondaryLabel),
          link: link,
        ),
      ),
    );

    final labels = [_linkLabel, _primaryLabel, _secondaryLabel]
      ..sort(
        (a, b) => tester
            .getTopLeft(_finderOf(a))
            .dx
            .compareTo(tester.getTopLeft(_finderOf(b)).dx),
      );

    expect(labels, switch (order) {
      MessageRowOrder.block => [_primaryLabel, _secondaryLabel, _linkLabel],
      MessageRowOrder.inline => [_linkLabel, _secondaryLabel, _primaryLabel],
    });
  });
}

/// The part of a message that holds primary focus: a button's or a link's
/// label, `close` for the close button, else null.
String? focusedPart() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  String? part;
  context.visitAncestorElements((element) {
    part = switch (element.widget) {
      StratumButton(:final label) => label,
      StratumLinkText(:final text) => text,
      StratumModalCloseButton() || ModalLayoutCloseButton() => 'close',
      _ => null,
    };
    return part == null;
  });
  return part;
}

/// Presses Tab until [focusedPart] reads [part], at most [limit] times.
Future<void> tabUntil(
  WidgetTester tester,
  String part, {
  int limit = 10,
}) async {
  for (var i = 0; i < limit && focusedPart() != part; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  expect(focusedPart(), part);
}

/// The [focusedPart] after each of [count] Tab presses.
Future<List<String?>> tabStops(WidgetTester tester, int count) async {
  final stops = <String?>[];
  for (var i = 0; i < count; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    stops.add(focusedPart());
  }
  return stops;
}

/// [child] under an app that binds Tab, so a test can walk the focus order.
Widget keyboardHost(Widget child) =>
    MaterialApp(home: Material(child: themedHost(child)));

/// The width of [surface] that holds its whole inline row with the message on
/// one line, read from a pump on a parent wide enough for one row.
double oneLineRowWidthOf(WidgetTester tester, Finder surface) {
  final reflow = tester.renderObject<RenderBox>(find.byType(MessageReflow));
  RenderBox? message;
  reflow.visitChildren((child) => message ??= child as RenderBox);
  return tester.getSize(surface).width -
      message!.size.width +
      message!.getMaxIntrinsicWidth(double.infinity);
}
