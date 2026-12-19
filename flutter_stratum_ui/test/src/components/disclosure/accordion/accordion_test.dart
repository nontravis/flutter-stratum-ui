import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/show.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_header.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const ValueKey<String> _bodyKey = ValueKey('accordion-body');
const ValueKey<String> _iconKey = ValueKey('accordion-icon');
const ValueKey<String> _rootKey = ValueKey('accordion-root');

String _place(StratumAccordionCaretSide side) =>
    side == StratumAccordionCaretSide.start ? 'first' : 'last';

Finder get _subject => find.byType(StratumAccordion);
Finder get _header => find.byType(AccordionHeader);

StratumThemeData get _light => fakeTheme;
StratumColorTokens get _tokens => _light.color;

Widget _accordion({
  String label = 'Shipping options',
  String? helperText,
  String? helperEndText,
  Widget? icon,
  StratumAccordionCaretSide caretSide = StratumAccordionCaretSide.start,
  bool initiallyExpanded = true,
  StratumAccordionStyle? style,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  StratumAccordionCustomStyle? customStyle,
  String? expandedLabel,
  String? collapsedLabel,
  String? loadingLabel,
}) => StratumAccordion(
  label: label,
  body: const SizedBox(key: _bodyKey, width: 40, height: 48),
  helperText: helperText,
  helperEndText: helperEndText,
  icon: icon,
  caretSide: caretSide,
  initiallyExpanded: initiallyExpanded,
  style: style,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  customStyle: customStyle,
  expandedLabel: expandedLabel,
  collapsedLabel: collapsedLabel,
  loadingLabel: loadingLabel,
);

Widget _textAccordion({
  String content = 'The answer.',
  String? helperText,
  StratumAccordionStyle? style,
  WidgetSize? size,
  bool initiallyExpanded = true,
}) => StratumAccordion.text(
  label: 'Question',
  content: content,
  helperText: helperText,
  style: style,
  size: size,
  initiallyExpanded: initiallyExpanded,
);

/// [child] on the page background of [theme], else the light theme: text
/// contrast reads against the surface an app paints behind the section.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? _light;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// The decorations the section paints under it, in paint order.
Iterable<Decoration> _decorations(WidgetTester tester) {
  final surface = find
      .descendant(of: _header, matching: find.byType(DecoratedBox))
      .evaluate()
      .toSet();
  return find
      .descendant(of: _subject, matching: find.byType(DecoratedBox))
      .evaluate()
      .where((element) => !surface.contains(element))
      .map((element) => (element.widget as DecoratedBox).decoration);
}

/// The fill the section paints behind its header and body, null when none.
Color? _fill(WidgetTester tester) =>
    _decorations(tester).whereType<StyleDecoration>().firstOrNull?.color;

/// The frame the section paints: its border and corner radius, null when it
/// has none.
BoxDecoration? _frame(WidgetTester tester) =>
    _decorations(tester).whereType<BoxDecoration>().firstOrNull;

/// The size the theme resolves for [size] of [base], as a text draws it.
double _sized(WidgetTester tester, FontSize size, {StratumTextStyle? base}) =>
    (base ?? StratumTextStyle.body)
        .copyWith(fontSize: size)
        .build(tester.element(_subject))
        .fontSize!;

/// The WCAG contrast ratio of [foreground] on [background], both opaque.
double _contrastOf(Color foreground, Color background) {
  final light = foreground.computeLuminance();
  final dark = background.computeLuminance();
  final (high, low) = light > dark ? (light, dark) : (dark, light);
  return (high + 0.05) / (low + 0.05);
}

TextStyle _textStyle(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

/// A widget test that runs on a desktop platform: the drawn lengths are the
/// desktop ones, since a phone grows the small header to its tap target,
/// which the behavior group proves.
void desktopTest(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await body(tester);
    });

void main() {
  group('StratumAccordion look and layout', () {
    group('helper texts', () {
      desktopTest('a null helperText and helperEndText show neither', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_accordion()));
        expect(find.text('Cover for your preferred method'), findsNothing);
        expect(find.text('3 selected'), findsNothing);
      });

      desktopTest('a helperText shows below the label', (tester) async {
        await tester.pumpWidget(
          themedHost(_accordion(helperText: 'Cover for your preferred method')),
        );
        final helper = tester.getTopLeft(
          find.text('Cover for your preferred method'),
        );
        final label = tester.getTopLeft(find.text('Shipping options'));
        expect(helper.dy, greaterThan(label.dy));
        expect(helper.dx, label.dx);
      });

      desktopTest('a helperEndText shows at the header end', (tester) async {
        await tester.pumpWidget(
          themedHost(_accordion(helperEndText: '3 selected')),
        );
        final headerRect = tester.getRect(_header);
        final end = tester.getRect(find.text('3 selected'));
        expect(end.right, lessThanOrEqualTo(headerRect.right));
        expect(
          end.left,
          greaterThan(tester.getRect(find.text('Shipping options')).right),
        );
      });

      final emptied = <String, Widget Function()>{
        'label': () => _accordion(label: ''),
        'helperText': () => _accordion(helperText: ''),
        'helperEndText': () => _accordion(helperEndText: ''),
        'content': () => _textAccordion(content: ''),
        'expandedLabel': () => _accordion(expandedLabel: ''),
        'collapsedLabel': () => _accordion(collapsedLabel: ''),
        'loadingLabel': () => _accordion(loadingLabel: ''),
      };
      for (final MapEntry(key: prop, value: build) in emptied.entries) {
        test('an empty $prop fails the empty-text assertion naming it', () {
          expect(build, throwsAssertionNaming(prop));
        });
      }
    });

    group('caret and icon', () {
      for (final direction in TextDirection.values) {
        for (final side in StratumAccordionCaretSide.values) {
          desktopTest(
            'a ${side.name} caret sits ${_place(side)} in the header row '
            'under ${direction.name}',
            (tester) async {
              await tester.pumpWidget(
                themedHost(
                  StratumAccordion(
                    label: 'Shipping options',
                    body: const SizedBox(),
                    icon: const Icon(Icons.check_circle),
                    helperEndText: '3 selected',
                    caretSide: side,
                  ),
                  textDirection: direction,
                ),
              );
              final centers = {
                'caret': tester.getCenter(find.byType(StratumCaret)).dx,
                'icon': tester.getCenter(find.byIcon(Icons.check_circle)).dx,
                'label': tester.getCenter(find.text('Shipping options')).dx,
                'end': tester.getCenter(find.text('3 selected')).dx,
              };
              final order =
                  (centers.entries.toList()
                        ..sort((a, b) => a.value.compareTo(b.value)))
                      .map((entry) => entry.key)
                      .toList();
              final logical = side == StratumAccordionCaretSide.start
                  ? ['caret', 'icon', 'label', 'end']
                  : ['icon', 'label', 'end', 'caret'];
              expect(
                order,
                direction == TextDirection.ltr
                    ? logical
                    : logical.reversed.toList(),
              );
            },
          );
        }
      }

      desktopTest('a null icon shows none and a given icon shows', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_accordion()));
        expect(find.byIcon(Icons.check_circle), findsNothing);
        await tester.pumpWidget(
          themedHost(_accordion(icon: const Icon(Icons.check_circle))),
        );
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
      });

      desktopTest('the icon mirrors to the right of the label under rtl', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _accordion(icon: const Icon(Icons.check_circle)),
            textDirection: TextDirection.rtl,
          ),
        );
        final icon = tester.getCenter(find.byIcon(Icons.check_circle)).dx;
        expect(
          icon,
          greaterThan(tester.getCenter(find.text('Shipping options')).dx),
        );
      });
    });

    group('body', () {
      desktopTest('an open section shows the widget placed in its body', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_accordion()));
        expect(find.byKey(_bodyKey), findsOneWidget);
      });

      desktopTest('a closed section shows no body', (tester) async {
        await tester.pumpWidget(
          themedHost(_accordion(initiallyExpanded: false)),
        );
        expect(find.byKey(_bodyKey), findsNothing);
      });

      desktopTest('a text section draws its content as muted body text', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_textAccordion()));
        final style = _textStyle(tester, 'The answer.');
        expect(
          style.fontSize,
          _sized(tester, FontSize.s14, base: StratumTextStyle.paragraph),
        );
        expect(style.color, isSameColorAs(_tokens.text.defaults.primary));
      });

      desktopTest('a small text section draws its content at 12 px', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_textAccordion(size: WidgetSize.small)),
        );
        expect(
          _textStyle(tester, 'The answer.').fontSize,
          _sized(tester, FontSize.s12),
        );
      });
    });

    group('width and height', () {
      desktopTest('a section fills the 600 px width its parent gives', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(SizedBox(width: 600, child: _accordion())),
        );
        expect(tester.getSize(_subject).width, 600);
      });

      desktopTest('a small header with a helper text is its drawn height', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_accordion(size: WidgetSize.small, helperText: 'Help')),
        );
        expect(tester.getSize(_header).height, 40);
      });

      desktopTest(
        'a long label at twice the text size grows the header without overflow',
        (tester) async {
          const label =
              'A long question about shipping options that wraps over lines';
          Widget host(double scale) => MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              SizedBox(
                width: 220,
                child: _accordion(label: label, helperText: 'Helper words'),
              ),
            ),
          );
          await tester.pumpWidget(host(1));
          final plain = tester.getSize(_header).height;
          await tester.pumpWidget(host(2));
          expect(tester.getSize(_header).height, greaterThan(plain));
          expect(tester.takeException(), isNull);
        },
      );

      desktopTest('a custom width sets the section width', (tester) async {
        await tester.pumpWidget(themedHost(_accordion(customWidth: 300)));
        expect(tester.getSize(_subject).width, 300);
      });

      desktopTest('a custom height below the floor keeps the small header', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_accordion(customHeight: 30)));
        expect(tester.getSize(_header).height, 40);
      });

      desktopTest('a custom height takes the largest step it fits and sets the '
          'header height', (tester) async {
        await tester.pumpWidget(themedHost(_accordion(customHeight: 56)));
        expect(tester.getSize(_header).height, 56);
        expect(
          _textStyle(tester, 'Shipping options').fontSize,
          _sized(tester, FontSize.s14),
        );
      });
    });

    group('section height', () {
      const closed = {
        WidgetSize.large: 66.0,
        WidgetSize.medium: 52.0,
        WidgetSize.small: 40.0,
      };
      const open = {
        StratumAccordionStyle.simple: [130.0, 116.0, 96.0],
        StratumAccordionStyle.outline: [114.0, 100.0, 88.0],
        StratumAccordionStyle.shaded: [122.0, 106.0, 92.0],
      };
      for (final style in StratumAccordionStyle.values) {
        for (final (index, MapEntry(key: size, value: height))
            in closed.entries.indexed) {
          desktopTest(
            'the ${style.name} ${size.name} section is as tall as drawn '
            'closed and open around a 48 px body',
            (tester) async {
              await tester.pumpWidget(
                themedHost(
                  _accordion(
                    style: style,
                    size: size,
                    helperText: 'Help',
                    initiallyExpanded: false,
                  ),
                ),
              );
              expect(tester.getSize(_subject).height, height);
              await tester.pumpWidget(
                themedHost(
                  KeyedSubtree(
                    key: const ValueKey('open'),
                    child: _accordion(
                      style: style,
                      size: size,
                      helperText: 'Help',
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.getSize(_subject).height, open[style]![index]);
            },
          );
        }
      }

      const textOpen = {
        StratumAccordionStyle.simple: [106.0, 92.0, 64.0],
        StratumAccordionStyle.outline: [106.0, 88.0, 64.0],
        StratumAccordionStyle.shaded: [118.0, 98.0, 72.0],
      };
      for (final style in StratumAccordionStyle.values) {
        for (final (index, size) in closed.keys.indexed) {
          desktopTest(
            'the ${style.name} ${size.name} text section is as tall as drawn '
            'open around one line of text',
            (tester) async {
              await tester.pumpWidget(
                themedHost(
                  _textAccordion(style: style, size: size, helperText: 'Help'),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.getSize(_subject).height, textOpen[style]![index]);
            },
          );
        }
      }

      desktopTest('a shaded open section paints its body on a page panel', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_accordion(style: StratumAccordionStyle.shaded)),
        );
        final radii = StratumTheme.of(tester.element(_subject)).radius;
        final panel = _decorations(tester).whereType<StyleDecoration>().where(
          (decoration) =>
              decoration.color?.toARGB32() ==
              _tokens.background.defaults.normal.toARGB32(),
        );
        expect(panel, hasLength(1));
        expect(panel.single.borderRadius, BorderRadius.circular(radii.xs));
      });
    });

    group('style and size', () {
      for (final style in StratumAccordionStyle.values) {
        for (final size in [
          WidgetSize.large,
          WidgetSize.medium,
          WidgetSize.small,
        ]) {
          desktopTest(
            'the ${style.name} ${size.name} section draws its header, label, '
            'and box look',
            (tester) async {
              final metrics = StratumAccordionMetrics.of(style, size);
              await tester.pumpWidget(
                themedHost(
                  _accordion(style: style, size: size, helperText: 'Help'),
                ),
              );
              expect(tester.getSize(_header).height, metrics.headerHeight);
              final label = _textStyle(tester, 'Shipping options');
              expect(label.fontSize, _sized(tester, metrics.labelSize));
              expect(label.fontWeight, FontWeight.w600);
              expect(label.color, isSameColorAs(_tokens.text.defaults.primary));
              final fill = _fill(tester);
              final frame = _frame(tester);
              final radii = StratumTheme.of(tester.element(_subject)).radius;
              final radius = size == WidgetSize.small ? radii.sm : radii.md;
              switch (style) {
                case StratumAccordionStyle.simple:
                  expect(fill, isNull);
                  expect(frame, isNull);
                  return;
                case StratumAccordionStyle.outline:
                  expect(fill, isSameColorAs(_tokens.background.control.input));
                  expect(frame!.borderRadius, BorderRadius.circular(radius));
                  final side = (frame.border! as Border).top;
                  expect(side.width, 1);
                  expect(
                    side.color,
                    isSameColorAs(_tokens.border.defaults.normal),
                  );
                case StratumAccordionStyle.shaded:
                  expect(fill, isSameColorAs(_tokens.button.shaded.normal));
                  expect(frame!.borderRadius, BorderRadius.circular(radius));
                  final side = (frame.border! as Border).top;
                  expect(side.width, 1);
                  expect(
                    side.color,
                    isSameColorAs(_tokens.border.control.shaded),
                  );
              }
            },
          );
        }
      }

      for (final (name, size) in [
        ('medium', WidgetSize.medium),
        ('extraTiny', WidgetSize.extraTiny),
        ('huge', WidgetSize.huge),
      ]) {
        desktopTest(
          'no style or size draws the simple style at large under a theme '
          'default of $name',
          (tester) async {
            final theme = defaultThemeSet.light.copyWith(
              defaultWidgetSize: StratumByWindowSize.all(size),
            );
            await tester.pumpWidget(
              themedHost(_accordion(helperText: 'Help'), theme: theme),
            );
            expect(tester.takeException(), isNull);
            final metrics = StratumAccordionMetrics.of(
              StratumAccordionStyle.simple,
              WidgetSize.large,
            );
            expect(tester.getSize(_header).height, metrics.headerHeight);
            expect(_fill(tester), isNull);
          },
        );
      }

      desktopTest(
        'no size draws large under the bundled theme, whose default is medium',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              _accordion(helperText: 'Help'),
              theme: defaultThemeSet.light,
            ),
          );
          expect(
            StratumTheme.of(tester.element(_subject)).data.defaultWidgetSize
                .valueForWindow(() => WindowSize.values.first),
            WidgetSize.medium,
          );
          expect(
            tester.getSize(_header).height,
            StratumAccordionMetrics.of(
              StratumAccordionStyle.simple,
              WidgetSize.large,
            ).headerHeight,
          );
        },
      );

      desktopTest('a size the design does not draw fails an assertion', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_accordion(size: WidgetSize.tiny)));
        expect(tester.takeException(), isAssertionNaming('size'));
      });
    });
  });

  group('StratumAccordion header layout', () {
    const pad = {
      WidgetSize.large: 12.0,
      WidgetSize.medium: 6.0,
      WidgetSize.small: 4.0,
    };
    const caretFrame = {
      WidgetSize.large: 24.0,
      WidgetSize.medium: 24.0,
      WidgetSize.small: 16.0,
    };
    const labelGap = {
      WidgetSize.large: 2.0,
      WidgetSize.medium: 0.0,
      WidgetSize.small: 0.0,
    };
    const lonelyHeight = {
      WidgetSize.large: 48.0,
      WidgetSize.medium: 36.0,
      WidgetSize.small: 24.0,
    };
    const spinnerSide = {
      WidgetSize.large: 24.0,
      WidgetSize.medium: 24.0,
      WidgetSize.small: 16.0,
    };
    const panelSide = {
      WidgetSize.large: 16.0,
      WidgetSize.medium: 12.0,
      WidgetSize.small: 8.0,
    };
    double gapOf(StratumAccordionStyle style, WidgetSize size) =>
        size != WidgetSize.small
        ? 8
        : style == StratumAccordionStyle.simple
        ? 6
        : 4;
    double insetOf(StratumAccordionStyle style, WidgetSize size) =>
        style == StratumAccordionStyle.outline
        ? const {
            WidgetSize.large: 8.0,
            WidgetSize.medium: 6.0,
            WidgetSize.small: 4.0,
          }[size]!
        : 0;

    Widget cell(
      StratumAccordionStyle style,
      WidgetSize size, {
      bool open = false,
      bool helper = true,
      bool icon = true,
      bool end = false,
      bool loading = false,
      StratumAccordionCaretSide side = StratumAccordionCaretSide.start,
    }) => themedHost(
      SizedBox(
        width: 280,
        child: StratumAccordion(
          key: _rootKey,
          label: 'Label',
          helperText: helper ? 'Help' : null,
          helperEndText: end ? 'End' : null,
          icon: icon ? const Icon(IconData(0xe000), key: _iconKey) : null,
          caretSide: side,
          loading: loading,
          style: style,
          size: size,
          initiallyExpanded: open,
          body: const SizedBox(height: 48),
        ),
      ),
    );

    Widget textCell(
      StratumAccordionStyle style,
      WidgetSize size, {
      bool icon = true,
    }) => themedHost(
      SizedBox(
        width: 280,
        child: StratumAccordion.text(
          label: 'Label',
          helperText: 'Help',
          icon: icon ? const Icon(IconData(0xe000), key: _iconKey) : null,
          style: style,
          size: size,
          initiallyExpanded: true,
          content: 'Content',
        ),
      ),
    );

    for (final style in StratumAccordionStyle.values) {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        final tag = '${style.name} ${size.name}';

        desktopTest('header: $tag pins the caret in its frame, the icon, and '
            'a lone label to the top padding, and hugs a lone label', (
          tester,
        ) async {
          await tester.pumpWidget(cell(style, size));
          final top = tester.getTopLeft(_header).dy;
          final p = pad[size]!;
          expect(
            tester.getRect(find.byType(StratumCaret)).top - top,
            p + (caretFrame[size]! - 16) / 2,
          );
          expect(tester.getTopLeft(find.byKey(_iconKey)).dy - top, p);
          await tester.pumpWidget(cell(style, size, helper: false));
          expect(
            tester.getTopLeft(find.text('Label')).dy -
                tester.getTopLeft(_header).dy,
            p,
          );
          expect(tester.getSize(_header).height, lonelyHeight[size]);
        });

        desktopTest('header: $tag keeps the label-to-helper gap and pins the '
            'end text to the label line', (tester) async {
          await tester.pumpWidget(cell(style, size, end: true));
          final top = tester.getTopLeft(_header).dy;
          final label = tester.getRect(find.text('Label'));
          final helper = tester.getRect(find.text('Help'));
          expect(helper.top - label.bottom, labelGap[size]);
          expect(tester.getTopLeft(find.text('End')).dy - top, pad[size]);
        });

        desktopTest('header: $tag spaces the caret, icon, and label by the '
            'drawn gap', (tester) async {
          await tester.pumpWidget(cell(style, size));
          final caret = tester.getRect(find.byType(StratumCaret));
          final icon = tester.getRect(find.byKey(_iconKey));
          final root = tester.getRect(_subject);
          expect(
            caret.left - root.left,
            StratumAccordionMetrics.of(style, size).boxInset +
                insetOf(style, size),
          );
          expect(icon.left - caret.right, gapOf(style, size));
          expect(
            tester.getTopLeft(find.text('Label')).dx - icon.right,
            gapOf(style, size),
          );
        });

        desktopTest('header: $tag draws the spinner box last before a '
            'trailing caret that ends the row', (tester) async {
          await tester.pumpWidget(
            cell(
              style,
              size,
              end: true,
              loading: true,
              side: StratumAccordionCaretSide.end,
            ),
          );
          final spinner = tester.getRect(
            find.byType(StratumSpinnerIndeterminate),
          );
          final caret = tester.getRect(find.byType(StratumCaret));
          expect(spinner.width, spinnerSide[size]);
          expect(spinner.right, lessThanOrEqualTo(caret.left));
          expect(
            tester.getRect(_subject).right - caret.right,
            StratumAccordionMetrics.of(style, size).boxInset +
                insetOf(style, size),
          );
          expect(
            tester.getTopLeft(find.byType(StratumSpinnerIndeterminate)).dy -
                tester.getTopLeft(_header).dy,
            pad[size],
          );
        });

        desktopTest('body: $tag lines the text under the label with 16 on '
            'the right, or pads a shaded panel at its sides', (tester) async {
          await tester.pumpWidget(textCell(style, size));
          final root = tester.getRect(_subject);
          final content = tester.getRect(find.text('Content'));
          final metrics = StratumAccordionMetrics.of(style, size);
          final g = gapOf(style, size);
          if (style == StratumAccordionStyle.shaded) {
            expect(
              root.right - content.right,
              metrics.boxInset + panelSide[size]!,
            );
            expect(
              content.left - root.left,
              metrics.boxInset + panelSide[size]!,
            );
          } else {
            expect(root.right - content.right, 16);
            expect(
              content.left - root.left,
              insetOf(style, size) + 16 + g + metrics.iconSide + g,
            );
            await tester.pumpWidget(textCell(style, size, icon: false));
            expect(
              tester.getRect(find.text('Content')).left - root.left,
              insetOf(style, size) + 16 + g,
            );
          }
        });
      }
    }
  });

  group('StratumAccordion accessibility gate', () {
    desktopTest(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _pageHost(
            _accordion(
              helperText: 'Cover for your preferred method',
              helperEndText: '3 selected',
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    desktopTest('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _accordion(
              helperText: 'Cover for your preferred method',
              helperEndText: '3 selected',
              icon: const Icon(Icons.check_circle),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final (axis, width, height) in <(String, double?, double?)>[
      ('customWidth', 240, null),
      ('customHeight', null, 52),
    ]) {
      desktopTest('text scale: twice the text size at a $axis shows no '
          'overflow', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              _accordion(
                helperText: 'Cover for your preferred method',
                helperEndText: '3 selected',
                icon: const Icon(Icons.check_circle),
                customWidth: width,
                customHeight: height,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }

    desktopTest('contrast in every theme: header text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        for (final style in StratumAccordionStyle.values) {
          await tester.pumpWidget(
            _pageHost(
              _accordion(style: style, icon: const Icon(Icons.check_circle)),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      }
      handle.dispose();
    });

    desktopTest(
      'contrast in every theme: exception, the custom helper color replaces '
      'the secondary text token',
      (tester) async {
        const accessible = Color(0xFF102030);
        await tester.pumpWidget(
          themedHost(
            _accordion(
              helperText: 'Cover for your preferred method',
              helperEndText: '3 selected',
              customStyle: const StratumAccordionCustomStyle(
                helperColor: accessible,
              ),
            ),
          ),
        );
        for (final text in ['Cover for your preferred method', '3 selected']) {
          expect(_textStyle(tester, text).color, isSameColorAs(accessible));
        }
      },
    );

    desktopTest('contrast in every theme: the themed helper text color stays '
        'under the text contrast bar on every fill', (tester) async {
      final page = defaultThemeSet.light.color.background.defaults.normal;
      final helper = defaultThemeSet.light.color.text.defaults.secondary;
      final fills = [
        page,
        Color.alphaBlend(
          defaultThemeSet.light.color.background.control.input,
          page,
        ),
        Color.alphaBlend(
          defaultThemeSet.light.color.button.shaded.normal,
          page,
        ),
      ];
      for (final fill in fills) {
        expect(
          _contrastOf(Color.alphaBlend(helper, fill), fill),
          lessThan(4.5),
        );
      }
    });

    desktopTest(
      'theme look: the outline fill differs between the light and dark themes',
      (tester) async {
        Future<Color?> fill(StratumThemeData theme) async {
          await tester.pumpWidget(
            _pageHost(
              _accordion(style: StratumAccordionStyle.outline),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          return _fill(tester);
        }

        final light = await fill(defaultThemeSet.light);
        final dark = await fill(defaultThemeSet.dark!);
        expect(light, isNot(isSameColorAs(dark!)));
      },
    );

    desktopTest(
      'custom style: a set field wins and an unset field keeps the theme look',
      (tester) async {
        const fill = Color(0xFF123456);
        await tester.pumpWidget(
          themedHost(
            _accordion(
              style: StratumAccordionStyle.outline,
              customStyle: const StratumAccordionCustomStyle(background: fill),
            ),
          ),
        );
        expect(_fill(tester), isSameColorAs(fill));
        expect(
          (_frame(tester)!.border! as Border).top.color,
          isSameColorAs(_tokens.border.defaults.normal),
        );
      },
    );

    desktopTest(
      'custom style: a foreground recolors the label and keeps the text of a '
      'text section in the themed primary text color',
      (tester) async {
        const brand = Color(0xFF123456);
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion.text(
              label: 'Question',
              content: 'The answer.',
              initiallyExpanded: true,
              customStyle: StratumAccordionCustomStyle(foreground: brand),
            ),
          ),
        );
        expect(_textStyle(tester, 'Question').color, isSameColorAs(brand));
        expect(
          _textStyle(tester, 'The answer.').color,
          isSameColorAs(_tokens.text.defaults.primary),
        );
      },
    );
  });

  group('StratumAccordion behavior', () {
    final body = find.byKey(_bodyKey);
    const label = 'Shipping options';

    Widget section({
      bool? expanded,
      ValueChanged<bool>? onChanged,
      bool initiallyExpanded = false,
      bool disabled = false,
      bool loading = false,
      String? helperText,
      String? helperEndText,
      String? expandedLabel,
      String? collapsedLabel,
      String? loadingLabel,
      Widget? content,
      Key? key,
    }) => StratumAccordion(
      key: key,
      label: label,
      body: content ?? const SizedBox(key: _bodyKey, width: 40, height: 48),
      helperText: helperText,
      helperEndText: helperEndText,
      expanded: expanded,
      onExpansionChanged: onChanged,
      initiallyExpanded: initiallyExpanded,
      disabled: disabled,
      loading: loading,
      expandedLabel: expandedLabel,
      collapsedLabel: collapsedLabel,
      loadingLabel: loadingLabel,
    );

    /// Whether the header's own focus node holds primary focus.
    Finder headerFocused() => find.descendant(
      of: _header,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Focus && (widget.focusNode?.hasPrimaryFocus ?? false),
      ),
    );

    /// [child] under an app, so Tab and Enter reach the focus traversal.
    Widget appHost(Widget child) =>
        MaterialApp(home: Material(child: themedHost(child)));

    Future<void> tapHeader(WidgetTester tester) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    double turns(WidgetTester tester) => tester
        .widget<RotationTransition>(
          find.descendant(
            of: _header,
            matching: find.byType(RotationTransition),
          ),
        )
        .turns
        .value;

    double bodyHeight(WidgetTester tester) =>
        tester.getSize(find.byType(Show)).height;

    double bodyOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.byType(Show),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    StratumThemeData normalLevelTheme() => fakeTheme.copyWith(
      animation: StratumAnimation.fromConfig(
        defaultThemeConfig.animation.copyWith(defaultLevel: 'normal'),
      ),
    );

    group('toggling', () {
      testWidgets('pointer and drag: a tap on the header opens and closes the '
          'section', (tester) async {
        await tester.pumpWidget(themedHost(section()));
        expect(body, findsNothing);
        await tapHeader(tester);
        expect(body, findsOneWidget);
        await tapHeader(tester);
        expect(body, findsNothing);
      });

      testWidgets('a mouse click on the header opens and closes the section', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(section()));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        for (final shown in [true, false]) {
          await mouse.moveTo(tester.getCenter(find.text(label)));
          await mouse.down(tester.getCenter(find.text(label)));
          await mouse.up();
          await tester.pumpAndSettle();
          expect(body, shown ? findsOneWidget : findsNothing);
        }
      });

      for (final (name, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
      ]) {
        testWidgets('keyboard and focus: $name on the focused header opens and '
            'closes the section and focus stays on the header', (tester) async {
          await tester.pumpWidget(appHost(section()));
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(headerFocused(), findsOneWidget);
          for (final shown in [true, false]) {
            await tester.sendKeyEvent(key);
            await tester.pumpAndSettle();
            expect(body, shown ? findsOneWidget : findsNothing);
            expect(headerFocused(), findsOneWidget);
          }
        });
      }
    });

    group('controlled and self-managed', () {
      testWidgets('a controlled closed section reports the open request and '
          'keeps the body hidden', (tester) async {
        final requests = <bool>[];
        await tester.pumpWidget(
          themedHost(section(expanded: false, onChanged: requests.add)),
        );
        await tapHeader(tester);
        expect(requests, [true]);
        expect(body, findsNothing);
      });

      testWidgets('a controlled open section reports the close request and '
          'keeps the body shown', (tester) async {
        final requests = <bool>[];
        await tester.pumpWidget(
          themedHost(section(expanded: true, onChanged: requests.add)),
        );
        await tapHeader(tester);
        expect(requests, [false]);
        expect(body, findsOneWidget);
      });

      testWidgets('a controlled section follows its parent when expanded '
          'changes', (tester) async {
        await tester.pumpWidget(themedHost(section(expanded: false)));
        await tester.pumpWidget(themedHost(section(expanded: true)));
        await tester.pumpAndSettle();
        expect(body, findsOneWidget);
      });

      testWidgets('three taps on a controlled section whose parent ignores '
          'the callback report three requests and never show the body', (
        tester,
      ) async {
        final requests = <bool>[];
        await tester.pumpWidget(
          themedHost(section(expanded: false, onChanged: requests.add)),
        );
        for (var tap = 0; tap < 3; tap++) {
          await tapHeader(tester);
        }
        expect(requests, [true, true, true]);
        expect(body, findsNothing);
      });

      testWidgets('a self-managed section starts closed, opens on a tap, and '
          'reports the new state', (tester) async {
        final requests = <bool>[];
        await tester.pumpWidget(themedHost(section(onChanged: requests.add)));
        expect(body, findsNothing);
        await tapHeader(tester);
        expect(body, findsOneWidget);
        expect(requests, [true]);
      });

      testWidgets('a self-managed section starts from initiallyExpanded', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(section(initiallyExpanded: true)));
        expect(body, findsOneWidget);
        await tapHeader(tester);
        expect(body, findsNothing);
      });

      Widget list(ScrollController controller, {Key? key}) => PageStorage(
        bucket: PageStorageBucket(),
        child: themedHost(
          SizedBox(
            width: 400,
            height: 300,
            child: ListViewLayout.builder(
              controller: controller,
              addAutomaticKeepAlives: false,
              itemCount: 30,
              itemBuilder: (context, index) =>
                  index == 0 ? section(key: key) : const SizedBox(height: 200),
            ),
          ),
        ),
      );

      testWidgets('a self-managed section with a PageStorageKey is still open '
          'after it scrolls out of a list and back', (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          list(controller, key: const PageStorageKey('shipping')),
        );
        await tapHeader(tester);
        expect(body, findsOneWidget);
        controller.jumpTo(3000);
        await tester.pump();
        expect(find.byType(StratumAccordion), findsNothing);
        controller.jumpTo(0);
        await tester.pumpAndSettle();
        expect(body, findsOneWidget);
      });

      testWidgets('a self-managed section with no PageStorageKey is closed '
          'again after it scrolls out of a list and back', (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(list(controller));
        await tapHeader(tester);
        controller.jumpTo(3000);
        await tester.pump();
        controller.jumpTo(0);
        await tester.pumpAndSettle();
        expect(body, findsNothing);
      });
    });

    group('closed body', () {
      Widget fields(FocusNode inside, FocusNode after, {bool? expanded}) =>
          appHost(
            ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 300,
                  child: section(
                    initiallyExpanded: expanded ?? false,
                    content: Focus(
                      focusNode: inside,
                      child: Semantics(
                        label: 'Body field',
                        child: const SizedBox(width: 40, height: 48),
                      ),
                    ),
                  ),
                ),
                Focus(
                  focusNode: after,
                  child: const SizedBox(width: 40, height: 20),
                ),
              ],
            ),
          );

      testWidgets('keyboard and focus: a closed section takes no Tab stop in '
          'its body and hides it from a screen reader, also mid-hide', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final inside = FocusNode();
        final after = FocusNode();
        addTearDown(inside.dispose);
        addTearDown(after.dispose);
        await tester.pumpWidget(fields(inside, after, expanded: true));
        expect(find.semantics.byLabel('Body field'), findsOneWidget);
        await tester.tap(find.text(label));
        await tester.pump(const Duration(milliseconds: 10));
        expect(find.semantics.byLabel('Body field'), findsNothing);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(inside.hasFocus, isFalse);
        expect(after.hasFocus, isTrue);
        expect(find.semantics.byLabel('Body field'), findsNothing);
        handle.dispose();
      });

      testWidgets('keyboard and focus: Tab moves from the header into the '
          'open body', (tester) async {
        final inside = FocusNode();
        final after = FocusNode();
        addTearDown(inside.dispose);
        addTearDown(after.dispose);
        await tester.pumpWidget(fields(inside, after, expanded: true));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(headerFocused(), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(inside.hasFocus, isTrue);
      });

      testWidgets('closing a controlled section drops focus held in its body '
          'with no exception', (tester) async {
        final inside = FocusNode();
        final after = FocusNode();
        addTearDown(inside.dispose);
        addTearDown(after.dispose);
        Widget host({required bool expanded}) => themedHost(
          section(
            expanded: expanded,
            content: Focus(
              focusNode: inside,
              child: const SizedBox(key: _bodyKey, width: 40, height: 48),
            ),
          ),
        );
        await tester.pumpWidget(host(expanded: true));
        inside.requestFocus();
        await tester.pump();
        expect(inside.hasFocus, isTrue);
        await tester.pumpWidget(host(expanded: false));
        await tester.pump();
        expect(inside.hasFocus, isFalse);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    });

    group('motion', () {
      testWidgets('opening runs the body and the caret over the theme default '
          'duration, not the fast one', (tester) async {
        final theme = normalLevelTheme();
        Widget host({required bool expanded}) =>
            themedHost(section(expanded: expanded), theme: theme);
        await tester.pumpWidget(host(expanded: false));
        expect(turns(tester), -0.25);
        await tester.pumpWidget(host(expanded: true));
        await tester.pump(const Duration(milliseconds: 100));
        expect(bodyHeight(tester), greaterThan(0));
        expect(bodyOpacity(tester), inExclusiveRange(0, 1));
        expect(turns(tester), closeTo(-0.125, 0.005));
        await tester.pump(const Duration(milliseconds: 100));
        final full = bodyHeight(tester);
        expect(bodyOpacity(tester), 1);
        expect(turns(tester), 0);
        await tester.pumpWidget(host(expanded: false));
        await tester.pump(const Duration(milliseconds: 64));
        expect(bodyHeight(tester), inExclusiveRange(0, full));
        expect(turns(tester), closeTo(-0.125, 0.005));
        await tester.pump(const Duration(milliseconds: 65));
        expect(turns(tester), -0.25);
        expect(body, findsNothing);
      });

      testWidgets('the closed caret turns the other way under right to left', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(section(), textDirection: TextDirection.rtl),
        );
        expect(turns(tester), 0.25);
      });

      testWidgets('reduced motion: app disableAnimations lands the open size '
          'and the caret angle in one pump but the body still fades', (
        tester,
      ) async {
        final theme = normalLevelTheme();
        Widget host({required bool expanded}) => MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(section(expanded: expanded), theme: theme),
        );
        await tester.pumpWidget(host(expanded: false));
        await tester.pumpWidget(host(expanded: true));
        await tester.pump();
        expect(bodyHeight(tester), greaterThan(48));
        expect(turns(tester), 0);
        await tester.pump(const Duration(milliseconds: 100));
        expect(bodyOpacity(tester), inExclusiveRange(0, 1));
        await tester.pumpAndSettle();
        expect(bodyOpacity(tester), 1);
      });

      testWidgets('reduced motion: platform reduceMotion lands the open size '
          'and the caret angle in one pump but the body still fades', (
        tester,
      ) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final theme = normalLevelTheme();
        await tester.pumpWidget(
          themedHost(section(expanded: false), theme: theme),
        );
        await tester.pumpWidget(
          themedHost(section(expanded: true), theme: theme),
        );
        await tester.pump();
        expect(bodyHeight(tester), greaterThan(48));
        expect(turns(tester), 0);
        await tester.pump(const Duration(milliseconds: 100));
        expect(bodyOpacity(tester), inExclusiveRange(0, 1));
        await tester.pumpAndSettle();
        expect(bodyOpacity(tester), 1);
        await tester.pumpWidget(
          themedHost(section(expanded: false), theme: theme),
        );
        await tester.pump();
        expect(turns(tester), -0.25);
      });

      testWidgets('reduced motion: the hover overlay still fades over the '
          'fast duration', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: themedHost(
              const StratumAccordion(
                label: label,
                body: SizedBox(),
                style: StratumAccordionStyle.shaded,
              ),
            ),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text(label)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        double alpha() => find
            .descendant(of: _header, matching: find.byType(DecoratedBox))
            .evaluate()
            .map((e) => (e.widget as DecoratedBox).decoration)
            .whereType<BoxDecoration>()
            .map((d) => d.color?.a ?? 0)
            .reduce((a, b) => a > b ? a : b);
        final early = alpha();
        await tester.pumpAndSettle();
        expect(early, lessThan(alpha()));
      });
    });

    group('screen reader', () {
      Widget inLocale(Locale locale, Widget child) => themedHost(
        Localizations(
          locale: locale,
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: child,
        ),
      );

      SemanticsNode node(WidgetTester tester) =>
          tester.getSemantics(find.byType(StratumInkWell));

      for (final (locale, expanded, collapsed, busy) in [
        (const Locale('en'), 'Expanded', 'Collapsed', 'Loading'),
        (const Locale('th'), 'ขยายแล้ว', 'ยุบแล้ว', 'กำลังโหลด'),
      ]) {
        for (final open in [true, false]) {
          testWidgets('screen reader: ${open ? 'an open' : 'a closed'} section '
              'reads as a button with its label, helper hint, and the '
              '${locale.languageCode} built-in state', (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              inLocale(
                locale,
                section(
                  initiallyExpanded: open,
                  helperText: 'Cover for your preferred method',
                  helperEndText: '3 selected',
                ),
              ),
            );
            expect(
              node(tester),
              matchesSemantics(
                isButton: true,
                label: label,
                hint: 'Cover for your preferred method\n3 selected',
                value: open ? expanded : collapsed,
                hasExpandedState: true,
                isExpanded: open,
                hasEnabledState: true,
                isEnabled: true,
                isFocusable: true,
                hasTapAction: true,
                hasFocusAction: true,
              ),
            );
            handle.dispose();
          });
        }

        testWidgets('screen reader: a loading section carries a live region '
            'with the ${locale.languageCode} built-in loading label', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(inLocale(locale, section(loading: true)));
          expect(
            find.semantics.byLabel(busy).evaluate().single,
            matchesSemantics(label: busy, isLiveRegion: true),
          );
          handle.dispose();
        });
      }

      testWidgets('screen reader: expandedLabel and collapsedLabel replace the '
          'built-in state in the value', (tester) async {
        final handle = tester.ensureSemantics();
        Widget host({required bool open}) => themedHost(
          section(expanded: open, expandedLabel: 'a', collapsedLabel: 'b'),
        );
        await tester.pumpWidget(host(open: true));
        expect(node(tester).value, 'a');
        await tester.pumpWidget(host(open: false));
        expect(node(tester).value, 'b');
        handle.dispose();
      });

      testWidgets('screen reader: a section with no helper text has no hint', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(section()));
        expect(node(tester).hint, isEmpty);
        handle.dispose();
      });

      testWidgets('screen reader: a loadingLabel replaces the built-in loading '
          'label and loading false builds no live region', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(section(loading: true, loadingLabel: 'c')),
        );
        expect(find.semantics.byLabel('c'), findsOneWidget);
        expect(find.semantics.byLabel('Loading'), findsNothing);
        await tester.pumpWidget(themedHost(section(loadingLabel: 'c')));
        expect(find.semantics.byLabel('c'), findsNothing);
        expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
        handle.dispose();
      });
    });

    group('loading', () {
      testWidgets('a dark themeMode paints the spinner arc in the dark icon '
          'color inside a light app', (tester) async {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: StratumAccordion(
                label: label,
                body: SizedBox(),
                loading: true,
                themeMode: ThemeMode.dark,
              ),
            ),
          ),
        );
        final arc = tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .valueColor!
            .value;
        expect(
          arc,
          isSameColorAs(defaultThemeSet.dark!.color.icon.defaults.tertiary),
        );
      });

      testWidgets('a loading section paints a spinner at the header end and '
          'still toggles', (tester) async {
        await tester.pumpWidget(themedHost(section(loading: true)));
        final spinner = tester.getRect(
          find.byType(StratumSpinnerIndeterminate),
        );
        expect(spinner.right, lessThanOrEqualTo(tester.getRect(_header).right));
        expect(
          spinner.left,
          greaterThan(tester.getRect(find.text(label)).right),
        );
        await tester.tap(find.text(label));
        await tester.pump(const Duration(milliseconds: 400));
        expect(body, findsOneWidget);
      });
    });

    group('disabled', () {
      for (final through in [false, true]) {
        final how = through ? 'a StratumDisabled ancestor' : 'disabled: true';
        testWidgets('$how dims the header, ignores a tap, takes no Tab stop, '
            'keeps the open state, and flags the node disabled', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          final requests = <bool>[];
          await tester.pumpWidget(
            appHost(
              through
                  ? StratumDisabled(
                      disabled: true,
                      child: section(
                        initiallyExpanded: true,
                        onChanged: requests.add,
                      ),
                    )
                  : StratumAccordion(
                      label: label,
                      body: const SizedBox(
                        key: _bodyKey,
                        width: 40,
                        height: 48,
                      ),
                      initiallyExpanded: true,
                      disabled: true,
                      onExpansionChanged: requests.add,
                    ),
            ),
          );
          final dim = StratumThemeApplication.of(tester.element(_subject))
              .opacity
              .disabled;
          final opacities = find
              .ancestor(of: _header, matching: find.byType(AnimatedOpacity))
              .evaluate()
              .map((element) => (element.widget as AnimatedOpacity).opacity);
          expect(opacities, contains(dim));
          await tester.tap(find.text(label), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(requests, isEmpty);
          expect(body, findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(headerFocused(), findsNothing);
          expect(
            tester.getSemantics(find.byType(StratumInkWell)),
            matchesSemantics(
              isButton: true,
              label: label,
              value: 'Expanded',
              hasExpandedState: true,
              isExpanded: true,
              hasEnabledState: true,
              isEnabled: false,
            ),
          );
          handle.dispose();
        });
      }
    });

    group('gate', () {
      testWidgets('keyboard and focus: Tab reaches the header and paints a '
          'ring unlike the idle one', (tester) async {
        await tester.pumpWidget(appHost(section()));
        Color ring() {
          late Color color;
          expect(
            tester.renderObject(find.byType(StratumFocusBorder)),
            paints..everything((method, arguments) {
              if (method == #drawDRRect) {
                color = arguments.whereType<Paint>().single.color;
              }
              return true;
            }),
          );
          return color;
        }

        final idle = ring();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(headerFocused(), findsOneWidget);
        expect(ring(), isNot(isSameColorAs(idle)));
      });

      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      ]) {
        testWidgets('target size: the small header keeps the '
            '${platform.name} target', (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          await tester.pumpWidget(
            themedHost(
              const StratumAccordion(
                label: label,
                body: SizedBox(),
                size: WidgetSize.small,
              ),
            ),
          );
          final minimum = TapTargetSize.minimumFor(platform, web: false);
          final target = tester.getSize(find.byType(StratumInkWell));
          expect(target.width, greaterThanOrEqualTo(minimum.width));
          expect(target.height, greaterThanOrEqualTo(minimum.height));
        });
      }

      testWidgets('text scale: a header with an icon and both helper texts '
          'reflows at twice the text size inside 360 px with no overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            const MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(2)),
              child: SizedBox(
                width: 360,
                child: StratumAccordion(
                  label: label,
                  body: SizedBox(),
                  icon: Icon(Icons.local_shipping),
                  helperText: 'Choose how it arrives',
                  helperEndText: '3 selected',
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final end = tester.getRect(find.text('3 selected'));
        expect(end.right, lessThanOrEqualTo(tester.getRect(_header).right));
        expect(end.left, tester.getRect(find.text(label)).left);
        expect(end.top, greaterThan(tester.getRect(find.text(label)).top));
      });

      testWidgets('text scale: a long end text in a 220 px header wraps inside '
          'it with the spinner shown and no overflow', (tester) async {
        await tester.pumpWidget(
          themedHost(
            const SizedBox(
              width: 220,
              child: StratumAccordion.text(
                label: label,
                content: 'The answer.',
                helperEndText: '128 items selected in this filter group',
                loading: true,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final header = tester.getRect(_header);
        final end = tester.getRect(
          find.text('128 items selected in this filter group'),
        );
        expect(end.left, greaterThanOrEqualTo(header.left));
        expect(end.right, lessThanOrEqualTo(header.right));
        expect(tester.getRect(find.text(label)).width, greaterThan(0));
      });

      testWidgets('text scale: a header with an end text answers an intrinsic '
          'height query', (tester) async {
        await tester.pumpWidget(
          themedHost(
            const SizedBox(
              width: 360,
              child: IntrinsicHeight(
                child: StratumAccordion(
                  label: label,
                  body: SizedBox(),
                  helperEndText: '3 selected',
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('3 selected'), findsOneWidget);
      });

      testWidgets('color-only meaning: open and closed differ in the caret '
          'turn and the visible body under high contrast', (tester) async {
        final theme = defaultThemeSet.highContrastLight!;
        await tester.pumpWidget(
          _pageHost(section(expanded: true), theme: theme),
        );
        expect(turns(tester), 0);
        expect(body, findsOneWidget);
        await tester.pumpWidget(
          _pageHost(section(expanded: false), theme: theme),
        );
        await tester.pumpAndSettle();
        expect(turns(tester), -0.25);
        expect(body, findsNothing);
      });
    });

    group('disabled look', () {
      double effective(Finder of) {
        var product = 1.0;
        for (final element
            in find
                .ancestor(of: of, matching: find.byType(Opacity))
                .evaluate()) {
          product *= (element.widget as Opacity).opacity;
        }
        for (final element
            in find
                .ancestor(of: of, matching: find.byType(AnimatedOpacity))
                .evaluate()) {
          product *= (element.widget as AnimatedOpacity).opacity;
        }
        return product;
      }

      double lowestOpacity(Finder of) {
        var lowest = 1.0;
        for (final element
            in find
                .ancestor(of: of, matching: find.byType(Opacity))
                .evaluate()) {
          final value = (element.widget as Opacity).opacity;
          if (value < lowest) lowest = value;
        }
        return lowest;
      }

      testWidgets('disabled: true fades the label, helper texts, caret, icon, '
          'and widget body as one at the theme disabled opacity', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion(
              label: label,
              helperText: 'Choose how it arrives',
              helperEndText: '3 selected',
              icon: Icon(Icons.local_shipping),
              body: SizedBox(key: _bodyKey, width: 40, height: 48),
              initiallyExpanded: true,
              disabled: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final dim = StratumThemeApplication.of(tester.element(_subject))
            .opacity
            .disabled;
        for (final finder in [
          find.text(label),
          find.byType(StratumCaret),
          find.byIcon(Icons.local_shipping),
          find.text('Choose how it arrives'),
          find.text('3 selected'),
          body,
        ]) {
          expect(effective(finder), closeTo(dim, 0.001));
          expect(lowestOpacity(finder), 1);
        }
      });

      testWidgets('disabled: true fades the text of a text section as one at '
          'the theme disabled opacity', (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion.text(
              label: label,
              content: 'The answer.',
              initiallyExpanded: true,
              disabled: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final dim = StratumThemeApplication.of(tester.element(_subject))
            .opacity
            .disabled;
        for (final finder in [find.text(label), find.text('The answer.')]) {
          expect(effective(finder), closeTo(dim, 0.001));
          expect(lowestOpacity(finder), 1);
        }
      });

      testWidgets('a StratumDisabled ancestor with disabled: true fades each '
          'part once at the theme disabled opacity, with no per-part dim', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            const StratumDisabled(
              disabled: true,
              child: StratumAccordion(
                label: label,
                helperText: 'Choose how it arrives',
                icon: Icon(Icons.local_shipping),
                body: SizedBox(key: _bodyKey, width: 40, height: 48),
                initiallyExpanded: true,
                disabled: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final dim = StratumThemeApplication.of(tester.element(_subject))
            .opacity
            .disabled;
        for (final finder in [
          find.text(label),
          find.byType(StratumCaret),
          find.byIcon(Icons.local_shipping),
          find.text('Choose how it arrives'),
          body,
        ]) {
          expect(effective(finder), closeTo(dim, 0.001));
        }
      });

      testWidgets('a StratumDisabled ancestor fades each part once at the '
          'theme disabled opacity, with no per-part dim on top', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            const StratumDisabled(
              disabled: true,
              child: StratumAccordion(
                label: label,
                helperText: 'Choose how it arrives',
                icon: Icon(Icons.local_shipping),
                body: SizedBox(key: _bodyKey, width: 40, height: 48),
                initiallyExpanded: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final dim = StratumThemeApplication.of(tester.element(_subject))
            .opacity
            .disabled;
        for (final finder in [
          find.text(label),
          find.byType(StratumCaret),
          find.byIcon(Icons.local_shipping),
          find.text('Choose how it arrives'),
          body,
        ]) {
          expect(effective(finder), closeTo(dim, 0.001));
        }
      });

      for (final (name, ancestor) in <(String, Widget Function(Widget))>[
        (
          'opacity: 1',
          (child) => StratumDisabled(disabled: true, opacity: 1, child: child),
        ),
        (
          'dims: false',
          (child) => StratumDisabled(disabled: true, dims: false, child: child),
        ),
      ]) {
        testWidgets('an enabled section under a StratumDisabled ancestor with '
            '$name draws its normal look and refuses a toggle', (tester) async {
          await tester.pumpWidget(
            themedHost(
              ancestor(
                const StratumAccordion(
                  label: label,
                  icon: Icon(Icons.local_shipping),
                  body: SizedBox(key: _bodyKey, width: 40, height: 48),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final finder in [
            find.text(label),
            find.byType(StratumCaret),
            find.byIcon(Icons.local_shipping),
          ]) {
            expect(effective(finder), closeTo(1, 0.001));
            expect(lowestOpacity(finder), 1);
          }
          await tester.tap(find.text(label), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(body, findsNothing);
          expect(
            StratumDisabledScope.of(tester.element(find.text(label))),
            isTrue,
          );
        });
      }

      testWidgets('an enabled section dims no part', (tester) async {
        await tester.pumpWidget(
          themedHost(section(helperText: 'Hint', initiallyExpanded: true)),
        );
        for (final finder in [find.text(label), find.text('Hint'), body]) {
          expect(effective(finder), 1);
          expect(lowestOpacity(finder), 1);
        }
      });
    });

    group('hover and press look', () {
      Color? overlay(WidgetTester tester) {
        final colors = find
            .descendant(of: _header, matching: find.byType(DecoratedBox))
            .evaluate()
            .map((element) => (element.widget as DecoratedBox).decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.color)
            .nonNulls
            .where((color) => color.a > 0);
        return colors.isEmpty ? null : colors.single;
      }

      BoxDecoration overlayBox(WidgetTester tester) => find
          .descendant(of: _header, matching: find.byType(DecoratedBox))
          .evaluate()
          .map((element) => (element.widget as DecoratedBox).decoration)
          .whereType<BoxDecoration>()
          .singleWhere((decoration) => decoration.color != null);

      Future<TestGesture> pointer(WidgetTester tester) async {
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text(label)));
        await tester.pumpAndSettle();
        return mouse;
      }

      for (final style in StratumAccordionStyle.values) {
        testWidgets('the ${style.name} header draws its hover and press '
            'overlay', (tester) async {
          await tester.pumpWidget(
            themedHost(
              StratumAccordion(
                label: label,
                body: const SizedBox(),
                style: style,
              ),
            ),
          );
          expect(overlay(tester), isNull);
          final mouse = await pointer(tester);
          final flat = style == StratumAccordionStyle.simple;
          if (flat) {
            expect(overlay(tester), isNull);
          } else {
            expect(overlay(tester), isSameColorAs(_tokens.state.hoverLight));
          }
          await mouse.down(tester.getCenter(find.text(label)));
          await tester.pumpAndSettle();
          if (flat) {
            expect(overlay(tester), isNull);
          } else {
            expect(overlay(tester), isSameColorAs(_tokens.state.pressLight));
          }
          await mouse.up();
          await tester.pumpAndSettle();
        });
      }

      for (final open in [false, true]) {
        testWidgets('the hovered outline overlay rounds '
            '${open ? 'the top corners only' : 'every corner'} while '
            '${open ? 'open' : 'closed'}', (tester) async {
          await tester.pumpWidget(
            themedHost(
              StratumAccordion(
                label: label,
                body: const SizedBox(),
                style: StratumAccordionStyle.outline,
                initiallyExpanded: open,
              ),
            ),
          );
          await pointer(tester);
          final radius = StratumTheme.of(tester.element(_subject)).radius.md;
          expect(
            overlayBox(tester).borderRadius,
            open
                ? BorderRadius.vertical(top: Radius.circular(radius))
                : BorderRadius.circular(radius),
          );
        });
      }
    });

    group('forced hover and press state', () {
      Color? overlay(WidgetTester tester) {
        final colors = find
            .descendant(of: _header, matching: find.byType(DecoratedBox))
            .evaluate()
            .map((element) => (element.widget as DecoratedBox).decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.color)
            .nonNulls
            .where((color) => color.a > 0);
        return colors.isEmpty ? null : colors.single;
      }

      for (final style in StratumAccordionStyle.values) {
        for (final (forced, expected) in [
          (FullWidgetState.hovered, _tokens.state.hoverLight),
          (FullWidgetState.pressed, _tokens.state.pressLight),
        ]) {
          for (final text in [false, true]) {
            testWidgets('a ${forced.name} ${style.name} '
                '${text ? 'text ' : ''}header draws the overlay of the '
                'state', (tester) async {
              await tester.pumpWidget(
                themedHost(
                  text
                      ? StratumAccordion.text(
                          label: label,
                          content: 'Content',
                          style: style,
                          state: forced,
                        )
                      : StratumAccordion(
                          label: label,
                          body: const SizedBox(),
                          style: style,
                          state: forced,
                        ),
                ),
              );
              await tester.pumpAndSettle();
              if (style == StratumAccordionStyle.simple) {
                expect(overlay(tester), isNull);
              } else {
                expect(overlay(tester), isSameColorAs(expected));
              }
            });
          }
        }
      }

      testWidgets('a hovered header at a modal corner bends its state fill '
          'with the corner', (tester) async {
        const modalRadius = BorderRadius.all(Radius.circular(40));
        await tester.pumpWidget(
          themedHost(
            const ModalLayout(
              type: ModalLayoutType.modal,
              showClose: false,
              scrollBody: false,
              borderRadius: modalRadius,
              customStyle: ModalLayoutStyle(
                surface: WidgetStyle(padding: EdgeInsets.all(4)),
              ),
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(
                  width: 300,
                  child: StratumAccordion(
                    label: label,
                    body: SizedBox(),
                    style: StratumAccordionStyle.shaded,
                    state: FullWidgetState.hovered,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final fill = find
            .descendant(
              of: _header,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is DecoratedBox &&
                    widget.position == DecorationPosition.background &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration as BoxDecoration).color != null,
              ),
            )
            .first;
        final surface = tester.getRect(
          find
              .descendant(
                of: find.byType(ModalLayout),
                matching: find.byWidgetPredicate(
                  (widget) => widget is DecoratedBox,
                ),
              )
              .first,
        );
        final own =
            ((tester.widget<DecoratedBox>(fill).decoration as BoxDecoration)
                    .borderRadius!)
                .resolve(TextDirection.ltr);
        final expected = bendCorners(
          own: own,
          part: tester.getRect(fill).shift(-surface.topLeft),
          shape: ModalShape(corners: modalRadius, size: surface.size),
        );
        expect(expected.topLeft, isNot(own.topLeft));
        final painted = <RRect>[];

        expect(
          tester.renderObject(fill),
          paints..everything((method, arguments) {
            if (method == #drawRRect) painted.add(arguments[0] as RRect);
            return true;
          }),
        );

        expect(painted.first.tlRadius, expected.topLeft);
      });

      testWidgets('a forced hovered outline header rounds the top corners '
          'only while open', (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion(
              label: label,
              body: SizedBox(),
              style: StratumAccordionStyle.outline,
              initiallyExpanded: true,
              state: FullWidgetState.hovered,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final radius = StratumTheme.of(tester.element(_subject)).radius.md;
        final box = find
            .descendant(of: _header, matching: find.byType(DecoratedBox))
            .evaluate()
            .map((element) => (element.widget as DecoratedBox).decoration)
            .whereType<BoxDecoration>()
            .singleWhere((decoration) => decoration.color != null);
        expect(
          box.borderRadius,
          BorderRadius.vertical(top: Radius.circular(radius)),
        );
      });

      testWidgets('a forced state draws a look only: a disabled header draws '
          'no overlay and the semantics match the normal state', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion(
              label: label,
              body: SizedBox(),
              style: StratumAccordionStyle.shaded,
              disabled: true,
              state: FullWidgetState.pressed,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(overlay(tester), isNull);
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion(
              label: label,
              body: SizedBox(),
              style: StratumAccordionStyle.shaded,
              state: FullWidgetState.hovered,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final forced = tester.getSemantics(find.text(label));
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion(
              label: label,
              body: SizedBox(),
              style: StratumAccordionStyle.shaded,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final normal = tester.getSemantics(find.text(label));
        expect(forced.label, normal.label);
        expect(forced.value, normal.value);
        expect(
          forced.getSemanticsData().flagsCollection,
          normal.getSemanticsData().flagsCollection,
        );
        handle.dispose();
      });
    });

    group('header end and state switch', () {
      testWidgets('a loading section with the caret at the end draws the '
          'spinner before the caret, which ends the row', (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumAccordion(
              label: label,
              body: SizedBox(),
              caretSide: StratumAccordionCaretSide.end,
              helperEndText: '3 selected',
              loading: true,
            ),
          ),
        );
        final spinner = tester.getCenter(
          find.byType(StratumSpinnerIndeterminate),
        );
        expect(
          spinner.dx,
          lessThan(tester.getCenter(find.byType(StratumCaret)).dx),
        );
        expect(
          spinner.dx,
          greaterThan(tester.getCenter(find.text('3 selected')).dx),
        );
      });

      testWidgets('a section whose parent stops passing expanded keeps the '
          'state it last showed and toggles from it', (tester) async {
        await tester.pumpWidget(themedHost(section(expanded: true)));
        await tester.pumpWidget(themedHost(section()));
        await tester.pumpAndSettle();
        expect(body, findsOneWidget);
        await tapHeader(tester);
        expect(body, findsNothing);
      });

      testWidgets('mouse cursor: a mouse on the header shows the basic cursor '
          'on a native desktop, the forbidden cursor while disabled', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        await tester.pumpWidget(themedHost(withCursorSentinel(section())));
        expect(
          await cursorAt(tester, tester.getCenter(_header)),
          SystemMouseCursors.basic,
        );

        await tester.pumpWidget(
          themedHost(withCursorSentinel(section(disabled: true))),
        );
        await tester.pumpAndSettle();
        expect(
          await cursorAt(tester, tester.getCenter(_header)),
          SystemMouseCursors.forbidden,
        );
      });
    });
  });
}
