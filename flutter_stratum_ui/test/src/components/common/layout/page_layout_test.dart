import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/announce_recorder.dart';
import '../fakes/fake_stratum_theme.dart';

// Target size: the page draws no target of its own; the loading layer
// covers the whole page, and each slot's children carry their own targets.
// Pointer alternative: the page itself takes no gesture; the drawers and side
// panes it holds answer theirs in the page drawer tests.

const _desktop = Size(1400, 900);
const _tablet = Size(1000, 800);
const _phone = Size(390, 844);
const _landscape = Size(844, 390);

/// A slot 40 px tall that shows [name].
Widget _slot(String name) => SizedBox(height: 40, child: Text(name));

/// A controller whose chosen inline pane widths are [left] and [right],
/// disposed after the test.
PageLayoutController _widths({double? left, double? right}) {
  final controller = PageLayoutController(leftWidth: left, rightWidth: right);
  addTearDown(controller.dispose);
  return controller;
}

/// A test view [size] logical pixels large with [padding] as its system
/// insets and a keyboard [keyboard] px tall, reset after the test.
void _view(
  WidgetTester tester, {
  Size size = _desktop,
  FakeViewPadding padding = FakeViewPadding.zero,
  double keyboard = 0,
}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = padding
    ..viewPadding = padding
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
}

/// [page] under [theme], else [fakeTheme], in [direction], with the app's
/// default Tab and activation keys in a focused scope, and the view's media
/// data edited by [media] below the theme: a sized view and an edit of the
/// context's own media data, never an outer `MediaQuery` the host shadows.
Widget _host(
  Widget page, {
  TextDirection direction = TextDirection.ltr,
  StratumThemeData? theme,
  MediaQueryData Function(MediaQueryData data)? media,
  Map<Type, Object> parts = const {},
  bool highContrast = false,
}) => StratumThemeApplication(
  themes: highContrast
      ? defaultThemeSet
      : StratumThemeSet(light: theme ?? fakeTheme),
  themeMode: ThemeMode.light,
  highContrast: highContrast
      ? StratumHighContrastMode.on
      : StratumHighContrastMode.system,
  componentPartDefaults: (_) => parts,
  child: Directionality(
    textDirection: direction,
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: media == null
              ? page
              : Builder(
                  builder: (context) => MediaQuery(
                    data: media(MediaQuery.of(context)),
                    child: page,
                  ),
                ),
        ),
      ),
    ),
  ),
);

/// The label of every semantics node of the page, in tree order.
List<String> _semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  visit(owner.rootSemanticsNode!);
  return labels;
}

/// Every nullable slot of [PageLayout] as a page with [absent] null, each
/// other slot showing its own name; the side panes open at 200 and 300.
Widget _pageWithout(String? absent, PageLayoutController controller) {
  Widget? slot(String name) => name == absent ? null : _slot(name);
  Widget? pane(String name) => name == absent ? null : Text(name);
  return PageLayout(
    controller: controller,
    header: slot('header'),
    left: pane('left'),
    mainTop: slot('mainTop'),
    top: slot('top'),
    tab: slot('tab'),
    body: const Text('body'),
    bottom: slot('bottom'),
    right: pane('right'),
    footer: slot('footer'),
    snack: slot('snack'),
  );
}

/// The rect every slot of [_pageWithout] takes in the desktop view with
/// [absent] null: the 40 px slots stack, the body takes what is left, and the
/// panes take their widths only while set.
Map<String, Rect> _expectedRects(String? absent) {
  bool has(String name) => name != absent;
  const slotHeight = 40.0;
  final inlineStart = has('left') ? 200.0 : 0.0;
  final inlineEnd = has('right') ? _desktop.width - 300 : _desktop.width;
  var top = 0.0;
  Rect take(double start, double end) {
    final rect = Rect.fromLTRB(start, top, end, top + slotHeight);
    top += slotHeight;
    return rect;
  }

  final rects = <String, Rect>{};
  if (has('header')) rects['header'] = take(0, _desktop.width);
  final paneTop = top;
  if (has('mainTop')) {
    rects['mainTop'] = take(inlineStart, _desktop.width);
  }
  final rightTop = top;
  if (has('top')) rects['top'] = take(inlineStart, inlineEnd);
  if (has('tab')) rects['tab'] = take(inlineStart, inlineEnd);
  final bodyTop = top;
  final footerTop = _desktop.height - (has('footer') ? slotHeight : 0);
  rects['body'] = Rect.fromLTRB(inlineStart, bodyTop, inlineEnd, footerTop);
  if (has('bottom')) {
    final center = (inlineStart + inlineEnd) / 2;
    rects['bottom'] = Rect.fromLTRB(
      center - 240,
      footerTop - 16 - slotHeight,
      center + 240,
      footerTop - 16,
    );
  }
  if (has('footer')) {
    rects['footer'] = Rect.fromLTRB(
      0,
      footerTop,
      _desktop.width,
      _desktop.height,
    );
  }
  if (has('left')) {
    rects['left'] = Rect.fromLTRB(0, paneTop, 200, footerTop);
  }
  if (has('right')) {
    rects['right'] = Rect.fromLTRB(
      inlineEnd,
      rightTop,
      _desktop.width,
      footerTop,
    );
  }
  return rects;
}

Rect _rect(WidgetTester tester, String name) => tester.getRect(find.text(name));

/// The fill box of the slot that shows [name]: its nearest
/// `ContainerLayout`.
Finder _fill(String name) => find
    .ancestor(of: find.text(name), matching: find.byType(ContainerLayout))
    .first;

WidgetStyle _style(WidgetTester tester, String name) =>
    tester.widget<ContainerLayout>(_fill(name)).style!;

/// The page's own box: the first `ContainerLayout` under the page layout.
Finder get _outer => find
    .descendant(
      of: find.byType(PageLayout).first,
      matching: find.byType(ContainerLayout),
    )
    .first;

/// The fill [box] paints this frame, null when it paints none.
Color? _paintedFill(WidgetTester tester, Finder box) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: box, matching: find.byType(DecoratedBox)),
    )
    .map((decoration) => decoration.decoration)
    .whereType<StyleDecoration>()
    .map((decoration) => decoration.color)
    .firstOrNull;

Finder get _loading => find.bySemanticsLabel('Loading');

/// [fakeTheme] whose `loading` asset slot is set.
final StratumThemeData _withLoadingAsset = fakeTheme.copyWith(
  assets: StratumAssetTokens.fromMap({
    'loading': const StratumThemeAsset(
      kind: StratumAssetKind.svg,
      path: 'themes/app/loading.svg',
    ),
  }),
);

/// The opacity the loading layer's fade reaches this frame: the outermost
/// fade, since the spinner inside it holds fades of its own.
double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .descendant(
            of: find.byType(PageLayout),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

/// The loading layer's wash box: the one `ContainerLayout` under the layer's
/// fade, which every test of it shows a static `loadingBuilder` widget in.
Finder get _wash => find.descendant(
  of: find.descendant(
    of: find.byType(PageLayout),
    matching: find.byType(FadeTransition),
  ),
  matching: find.byType(ContainerLayout),
);

Iterable<DecoratedBox> _washBoxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _wash, matching: find.byType(DecoratedBox)),
    );

/// The fill the wash box paints.
Color? _washColor(WidgetTester tester) =>
    _washBoxes(tester)
        .map((box) => box.decoration)
        .whereType<StyleDecoration>()
        .first
        .color;

/// The border the wash box paints, null when it draws none.
Border? _washBorder(WidgetTester tester) =>
    _washBoxes(tester)
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .map((decoration) => decoration.border)
        .whereType<Border>()
        .firstOrNull;

/// The filter the wash blurs the page through, null when it blurs nothing.
ImageFilter? _washFilter(WidgetTester tester) {
  final filter = find.descendant(
    of: _wash,
    matching: find.byType(BackdropFilter),
  );
  return filter.evaluate().isEmpty
      ? null
      : tester.widget<BackdropFilter>(filter).filter;
}

const _loadingLabel = 'Saving your changes';

/// The theme and look pairs whose label measures under 4.5:1 on the page's
/// own fill under the wash, as the Figma tokens give them (the light theme
/// 3.40 without `loadingInverse`, 3.98 with it). Both high-contrast themes
/// pass, since their scrim is darker. The contrast test fails when a pair
/// joins or leaves this set, so a token change shows.
const _labelBelowContrast = <String>{
  'light inverse=false',
  'light inverse=true',
};

/// The pairs whose default spinner ring (the inverse primary icon color, the
/// tertiary one with `loadingInverse`) measures under 3:1 on the page's own
/// fill under the wash: the light and dark `loadingInverse` pairs only, from
/// 1.83 to 2.25; the other pairs measure 3.40 (light) and 5.03 (dark), and
/// both high-contrast themes pass. The contrast test fails when a pair joins or
/// leaves this set.
const _spinnerBelowContrast = <String>{
  'light inverse=true',
  'dark inverse=true',
};

/// The contrast ratio of [text] over the opaque [under].
double _contrast(Color text, Color under) {
  final a = Color.alphaBlend(text, under).computeLuminance();
  final b = under.computeLuminance();
  return ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
}

/// A body text only as large as its glyphs: a full-body text node's rect,
/// grown by the guideline's 4 px margin, would sample the header fill
/// beside it and hide the body's own contrast.
const _centerBody = Center(child: Text('Body'));

/// A body button `Act` that counts its taps in [taps].
Widget _act(List<int> taps, {FocusNode? node}) => TextButton(
  focusNode: node,
  onPressed: () => taps.add(1),
  child: const Text('Act'),
);

void main() {
  group('PageLayout geometry', () {
    testWidgets('header on top, left full height, top '
        'over body, footer at the end', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(left: 200),
            header: _slot('header'),
            left: const Text('left'),
            top: _slot('top'),
            body: const Text('body'),
            footer: _slot('footer'),
          ),
        ),
      );
      expect(_rect(tester, 'header'), const Rect.fromLTRB(0, 0, 1400, 40));
      expect(_rect(tester, 'left'), const Rect.fromLTRB(0, 40, 200, 860));
      expect(_rect(tester, 'top'), const Rect.fromLTRB(200, 40, 1400, 80));
      expect(_rect(tester, 'body'), const Rect.fromLTRB(200, 80, 1400, 860));
      expect(_rect(tester, 'footer'), const Rect.fromLTRB(0, 860, 1400, 900));
    });

    testWidgets('with every other slot null the '
        'body fills the page', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(const PageLayout(body: SizedBox.expand(key: Key('b')))),
      );
      expect(
        tester.getRect(find.byKey(const Key('b'))),
        Offset.zero & _desktop,
      );
    });

    testWidgets('with left null the main column takes the '
        'full width', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _slot('header'),
            top: _slot('top'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'top'), const Rect.fromLTRB(0, 40, 1400, 80));
      expect(_rect(tester, 'body'), const Rect.fromLTRB(0, 80, 1400, 900));
    });

    testWidgets('with mainTop and top null tab and right start under '
        'the header', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(right: 300),
            header: _slot('header'),
            tab: _slot('tab'),
            right: const Text('right'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'tab'), const Rect.fromLTRB(0, 40, 1100, 80));
      expect(_rect(tester, 'right').top, 40);
      expect(_rect(tester, 'body'), const Rect.fromLTRB(0, 80, 1100, 900));
    });

    testWidgets('with right set and mainTop and top null right runs from '
        'under the header to above the footer', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(right: 300),
            header: _slot('header'),
            right: const Text('right'),
            body: const Text('body'),
            bottom: _slot('bottom'),
            footer: _slot('footer'),
          ),
        ),
      );
      expect(_rect(tester, 'right'), const Rect.fromLTRB(1100, 40, 1400, 860));
      expect(_rect(tester, 'bottom'), const Rect.fromLTRB(310, 804, 790, 844));
    });

    testWidgets('mainTop spans the center column and right, above top; top '
        'spans the center column only, above tab', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(right: 300),
            mainTop: _slot('mainTop'),
            top: _slot('top'),
            tab: _slot('tab'),
            right: const Text('right'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'mainTop'), const Rect.fromLTRB(0, 0, 1400, 40));
      expect(_rect(tester, 'top'), const Rect.fromLTRB(0, 40, 1100, 80));
      expect(_rect(tester, 'right'), const Rect.fromLTRB(1100, 40, 1400, 900));
      expect(_rect(tester, 'tab'), const Rect.fromLTRB(0, 80, 1100, 120));
    });

    testWidgets('with drawers the one column stacks mainTop, top, tab, body, '
        'and bottom', (tester) async {
      _view(tester, size: _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            left: const Text('left'),
            right: const Text('right'),
            mainTop: _slot('mainTop'),
            top: _slot('top'),
            tab: _slot('tab'),
            body: const Text('body'),
            bottom: _slot('bottom'),
          ),
        ),
      );
      expect(_rect(tester, 'mainTop'), const Rect.fromLTRB(0, 0, 390, 40));
      expect(_rect(tester, 'top').top, _rect(tester, 'mainTop').bottom);
      expect(_rect(tester, 'tab').top, _rect(tester, 'top').bottom);
      expect(_rect(tester, 'body').top, _rect(tester, 'tab').bottom);
      expect(_rect(tester, 'bottom').bottom, 844);
    });

    testWidgets('with mainTop null and top set, right starts under the '
        'header beside top', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(right: 300),
            header: _slot('header'),
            top: _slot('top'),
            right: const Text('right'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'top'), const Rect.fromLTRB(0, 40, 1100, 80));
      expect(_rect(tester, 'right'), const Rect.fromLTRB(1100, 40, 1400, 900));
    });

    testWidgets('under RTL left sits on the right edge and '
        'right on the left edge', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(left: 200, right: 300),
            left: const Text('left'),
            right: const Text('right'),
            body: const Text('body'),
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(_rect(tester, 'left'), const Rect.fromLTRB(1200, 0, 1400, 900));
      expect(_rect(tester, 'right'), const Rect.fromLTRB(0, 0, 300, 900));
    });

    testWidgets('under RTL mainTop spans the center column and right while '
        'top spans the center column only', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(left: 200, right: 300),
            left: const Text('left'),
            mainTop: _slot('mainTop'),
            top: _slot('top'),
            right: const Text('right'),
            body: const Text('body'),
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(_rect(tester, 'left'), const Rect.fromLTRB(1200, 0, 1400, 900));
      expect(_rect(tester, 'mainTop'), const Rect.fromLTRB(0, 0, 1200, 40));
      expect(_rect(tester, 'right'), const Rect.fromLTRB(0, 40, 300, 900));
      expect(_rect(tester, 'top'), const Rect.fromLTRB(300, 40, 1200, 80));
    });

    testWidgets('under RTL mainTop pads the physical right inset only with no '
        'left pane and the physical left inset always', (tester) async {
      _view(tester, padding: const FakeViewPadding(left: 44, right: 44));
      Widget page({required bool withLeft}) => _host(
        PageLayout(
          controller: _widths(left: 200, right: 300),
          left: withLeft ? const Text('left') : null,
          mainTop: _slot('mainTop'),
          right: const Text('right'),
          body: const Text('body'),
        ),
        direction: TextDirection.rtl,
      );
      await tester.pumpWidget(page(withLeft: true));
      expect(_rect(tester, 'mainTop'), const Rect.fromLTRB(44, 0, 1200, 40));
      expect(_rect(tester, 'left').right, 1400 - 44);
      expect(_rect(tester, 'right').left, 44);

      await tester.pumpWidget(page(withLeft: false));
      expect(
        _rect(tester, 'mainTop'),
        const Rect.fromLTRB(44, 0, 1400 - 44, 40),
      );
    });

    testWidgets('snack floats at the bottom center and the '
        'body keeps its size', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(const PageLayout(body: SizedBox.expand(key: Key('b')))),
      );
      final alone = tester.getRect(find.byKey(const Key('b')));
      await tester.pumpWidget(
        _host(
          const PageLayout(
            body: SizedBox.expand(key: Key('b')),
            snack: SizedBox(width: 100, height: 48, child: Text('snack')),
          ),
        ),
      );
      expect(tester.getRect(find.byKey(const Key('b'))), alone);
      expect(_rect(tester, 'snack'), const Rect.fromLTRB(650, 852, 750, 900));
    });

    testWidgets('snack sits above the bottom inset and the keyboard', (
      tester,
    ) async {
      const snack = SizedBox(width: 100, height: 48, child: Text('snack'));
      _view(tester, size: _phone, padding: const FakeViewPadding(bottom: 34));
      await tester.pumpWidget(
        _host(const PageLayout(body: Text('b'), snack: snack)),
      );
      expect(_rect(tester, 'snack').bottom, 844 - 34);
      _view(tester, size: _phone, keyboard: 300);
      await tester.pumpWidget(
        _host(const PageLayout(body: Text('b'), snack: snack)),
      );
      expect(_rect(tester, 'snack').bottom, 844 - 300);
    });

    testWidgets('a slot hosts a Material widget and draws its text '
        'and ink on the slot fill with no Scaffold', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: const Text('Header'),
            body: ListTile(title: const Text('Row'), onTap: () {}),
          ),
          theme: defaultThemeSet.light,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Header'))).style.color,
        defaultThemeSet.light.color.text.defaults.primary,
      );
      // The ink surface of the row sits inside the body fill, so a splash
      // paints over the fill, not under it.
      expect(
        find.descendant(
          of: _fill('Row'),
          matching: find.ancestor(
            of: find.text('Row'),
            matching: find.byType(Material),
          ),
        ),
        findsWidgets,
      );
    });
  });

  group('PageLayout insets', () {
    const statusBar = FakeViewPadding(top: 44, bottom: 34);

    testWidgets('the header pads by the top inset while '
        'its fill runs under it', (tester) async {
      _view(tester, size: _phone, padding: statusBar);
      await tester.pumpWidget(
        _host(PageLayout(header: _slot('header'), body: const Text('b'))),
      );
      expect(_rect(tester, 'header').top, 44);
      expect(tester.getRect(_fill('header')).top, 0);
      expect(tester.getTopLeft(find.byType(PageLayout)).dy, 0);
    });

    testWidgets('with header null mainTop pads by the top inset and top below '
        'it does not', (tester) async {
      _view(tester, size: _phone, padding: statusBar);
      await tester.pumpWidget(
        _host(
          PageLayout(
            mainTop: _slot('mainTop'),
            top: _slot('top'),
            body: const Text('b'),
          ),
        ),
      );
      expect(_rect(tester, 'mainTop').top, 44);
      expect(tester.getRect(_fill('mainTop')).top, 0);
      expect(_rect(tester, 'top').top, _rect(tester, 'mainTop').bottom);
      expect(tester.getRect(_fill('top')).height, 40);
    });

    testWidgets('with header and mainTop null, top and right pad by the top '
        'inset', (tester) async {
      _view(tester, size: const Size(768, 1024), padding: statusBar);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(right: 100),
            top: _slot('top'),
            right: const Text('right'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'top').top, 44);
      expect(tester.getRect(_fill('top')).top, 0);
      expect(_rect(tester, 'right').top, 44);
    });

    testWidgets('with the drawers shown and header null, mainTop pads by the '
        'top inset and top below it does not', (tester) async {
      _view(tester, size: _phone, padding: statusBar);
      final controller = _widths();
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: controller,
            left: const Text('left'),
            mainTop: _slot('mainTop'),
            top: _slot('top'),
            body: const Text('b'),
          ),
        ),
      );
      controller.openLeft();
      await tester.pumpAndSettle();
      expect(_rect(tester, 'mainTop').top, 44);
      expect(_rect(tester, 'top').top, _rect(tester, 'mainTop').bottom);
    });

    testWidgets('a top padding set in an '
        '.at() override adds to the top inset at that window size', (
      tester,
    ) async {
      _view(tester, size: _tablet, padding: const FakeViewPadding(top: 24));
      await tester.pumpWidget(
        _host(
          PageLayout(
            top: _slot('top'),
            body: const Text('b'),
            customStyle: PageLayoutStyle(
              top: const WidgetStyle(padding: EdgeInsets.all(8))
                  .at(tablet: const WidgetStyle(padding: EdgeInsets.all(16))),
            ),
          ),
        ),
      );

      expect(_rect(tester, 'top').top, 16 + 24);
      expect(_style(tester, 'top').hasWindowOverrides, isFalse);
    });

    testWidgets('a body list scrolls under the home '
        'indicator and its last row scrolls clear of it', (tester) async {
      _view(tester, size: _phone, padding: statusBar);
      late EdgeInsets bodyPadding;
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _slot('header'),
            body: Builder(
              builder: (context) {
                bodyPadding = MediaQuery.paddingOf(context);
                return ListView(
                  children: [
                    for (var i = 0; i < 30; i++)
                      SizedBox(height: 50, child: Text('row $i')),
                  ],
                );
              },
            ),
          ),
        ),
      );
      expect(bodyPadding, const EdgeInsets.only(bottom: 34));
      expect(tester.getRect(_fill('row 0')).bottom, 844);
      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(_rect(tester, 'row 29').bottom, 844 - 34);
    });

    testWidgets('safeArea top false drops the top padding '
        "of every slot, while the top slot's children keep the inset to pad "
        'themselves', (tester) async {
      _view(tester, size: _phone, padding: statusBar);
      late EdgeInsets headerPadding;
      late EdgeInsets topPadding;
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: Builder(
              builder: (context) {
                headerPadding = MediaQuery.paddingOf(context);
                return _slot('header');
              },
            ),
            top: Builder(
              builder: (context) {
                topPadding = MediaQuery.paddingOf(context);
                return _slot('top');
              },
            ),
            safeArea: const PageSafeArea(top: false),
            body: const Text('b'),
          ),
        ),
      );
      expect(_rect(tester, 'header').top, 0);
      expect(headerPadding.top, 44);
      expect(topPadding.top, 0);
    });

    testWidgets('safeArea bottom false leaves the body '
        'list the bottom inset to pad itself', (tester) async {
      _view(tester, size: _phone, padding: statusBar);
      late EdgeInsets bodyPadding;
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _slot('header'),
            safeArea: const PageSafeArea(bottom: false),
            body: Builder(
              builder: (context) {
                bodyPadding = MediaQuery.paddingOf(context);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      expect(bodyPadding, const EdgeInsets.only(bottom: 34));
    });

    testWidgets('under RTL a false left flag leaves the '
        "start inset, on the right edge, to left's children", (tester) async {
      _view(
        tester,
        size: const Size(1024, 768),
        padding: const FakeViewPadding(right: 44),
      );
      late EdgeInsets leftPadding;
      late EdgeInsets bodyPadding;
      await tester.pumpWidget(
        _host(
          PageLayout(
            safeArea: const PageSafeArea(left: false),
            left: Builder(
              builder: (context) {
                leftPadding = MediaQuery.paddingOf(context);
                return const Text('left');
              },
            ),
            body: Builder(
              builder: (context) {
                bodyPadding = MediaQuery.paddingOf(context);
                return const Text('body');
              },
            ),
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(_rect(tester, 'left').right, 1024);
      expect(leftPadding, const EdgeInsets.only(right: 44));
      expect(bodyPadding, EdgeInsets.zero);
    });

    testWidgets('a nested page adds no second top '
        'gap', (tester) async {
      _view(tester, size: _phone, padding: statusBar);
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _slot('outer'),
            body: PageLayout(header: _slot('inner'), body: const Text('b')),
          ),
        ),
      );
      expect(_rect(tester, 'outer').top, 44);
      expect(_rect(tester, 'inner').top, _rect(tester, 'outer').bottom);
    });

    testWidgets('on a landscape phone with left null the '
        'center column pads by the side inset', (tester) async {
      _view(tester, size: _landscape, padding: const FakeViewPadding(left: 44));
      await tester.pumpWidget(
        _host(PageLayout(top: _slot('top'), body: const Text('body'))),
      );
      expect(_rect(tester, 'top').left, 44);
      expect(_rect(tester, 'body').left, 44);
      expect(tester.getRect(_fill('body')).left, 0);
    });

    testWidgets('under RTL the start inset pads left, which '
        'sits on the right edge', (tester) async {
      _view(
        tester,
        size: const Size(1024, 768),
        padding: const FakeViewPadding(right: 44),
      );
      await tester.pumpWidget(
        _host(
          const PageLayout(left: Text('left'), body: Text('body')),
          direction: TextDirection.rtl,
        ),
      );
      expect(_rect(tester, 'left').right, 1024 - 44);
      expect(tester.getRect(_fill('left')).right, 1024);
      expect(_rect(tester, 'body').left, 0);
    });

    testWidgets('bottom never pads the top inset, even with '
        'body null', (tester) async {
      _view(tester, size: _phone, padding: const FakeViewPadding(top: 44));
      await tester.pumpWidget(_host(PageLayout(bottom: _slot('bottom'))));
      expect(_rect(tester, 'bottom'), const Rect.fromLTRB(0, 804, 390, 844));
      expect(tester.getRect(_fill('bottom')).height, 40);
    });

    testWidgets('with header and footer null the inline '
        'sides pad by the top and bottom insets', (tester) async {
      _view(tester, size: const Size(768, 1024), padding: statusBar);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(left: 100, right: 100),
            left: const Text('left'),
            right: const Text('right'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'left'), const Rect.fromLTRB(0, 44, 100, 990));
      expect(_rect(tester, 'right'), const Rect.fromLTRB(668, 44, 768, 990));
      expect(tester.getRect(_fill('left')).top, 0);
    });

    testWidgets('safeArea flags off leave the inline '
        'sides unpadded', (tester) async {
      _view(tester, size: const Size(768, 1024), padding: statusBar);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(left: 100, right: 100),
            left: const Text('left'),
            right: const Text('right'),
            safeArea: const PageSafeArea(top: false, bottom: false),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'left'), const Rect.fromLTRB(0, 0, 100, 1024));
      expect(_rect(tester, 'right'), const Rect.fromLTRB(668, 0, 768, 1024));
    });

    testWidgets('right under mainTop takes no top inset', (tester) async {
      _view(tester, size: const Size(768, 1024), padding: statusBar);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(right: 100),
            mainTop: _slot('mainTop'),
            right: const Text('right'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'mainTop').top, 44);
      expect(_rect(tester, 'right').top, _rect(tester, 'mainTop').bottom);
    });

    testWidgets('left with no header and mainTop set pads by the top inset', (
      tester,
    ) async {
      _view(tester, size: const Size(768, 1024), padding: statusBar);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: _widths(left: 100),
            mainTop: _slot('mainTop'),
            left: const Text('left'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_rect(tester, 'left').top, 44);
      expect(tester.getRect(_fill('left')).top, 0);
      expect(_rect(tester, 'mainTop').top, 44);
    });
  });

  group('PageLayout keyboard', () {
    testWidgets('the keyboard shrinks the body and '
        'bottom rides above it', (tester) async {
      _view(tester, size: _phone, keyboard: 300);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const SizedBox.expand(key: Key('b')),
            bottom: _slot('bottom'),
          ),
        ),
      );
      expect(_rect(tester, 'bottom').bottom, 844 - 300);
      expect(tester.getRect(find.byKey(const Key('b'))).bottom, 844 - 300);
    });

    testWidgets('resizeToAvoidKeyboard false moves nothing', (tester) async {
      _view(tester, size: _phone, keyboard: 300);
      await tester.pumpWidget(
        _host(
          PageLayout(
            resizeToAvoidKeyboard: false,
            body: const SizedBox.expand(),
            bottom: _slot('bottom'),
          ),
        ),
      );
      expect(_rect(tester, 'bottom').bottom, 844);
    });

    testWidgets('a nested page under the '
        'keyboard shrinks once', (tester) async {
      _view(tester, size: _phone, keyboard: 300);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: PageLayout(
              body: const SizedBox.expand(),
              bottom: _slot('inner bottom'),
            ),
          ),
        ),
      );
      expect(_rect(tester, 'inner bottom').bottom, 844 - 300);
    });

    testWidgets('a keyboard no taller than the footer moves '
        'nothing, and the footer stays docked', (tester) async {
      _view(tester, size: _phone, keyboard: 30);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const SizedBox.expand(),
            bottom: _slot('bottom'),
            footer: const SizedBox(height: 48, child: Text('footer')),
          ),
        ),
      );
      expect(_rect(tester, 'bottom').bottom, 844 - 48);
      expect(_rect(tester, 'footer').bottom, 844);
    });

    testWidgets('a keyboard taller than the footer lifts '
        'bottom only by the difference', (tester) async {
      _view(tester, size: _phone, keyboard: 300);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const SizedBox.expand(),
            bottom: _slot('bottom'),
            footer: const SizedBox(height: 48, child: Text('footer')),
          ),
        ),
      );
      expect(_rect(tester, 'bottom').bottom, 844 - 300);
      expect(_rect(tester, 'footer').bottom, 844);
    });
  });

  group('PageLayout style', () {
    testWidgets('the page paints the normal token and no slot paints a '
        'fill of its own', (tester) async {
      _view(tester);
      final colors = defaultThemeSet.light.color.background.defaults;
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _slot('header'),
            left: const Text('left'),
            mainTop: _slot('mainTop'),
            top: _slot('top'),
            tab: _slot('tab'),
            body: const Text('body'),
            bottom: _slot('bottom'),
            right: const Text('right'),
            footer: _slot('footer'),
          ),
          theme: defaultThemeSet.light,
        ),
      );
      expect(_paintedFill(tester, _outer), colors.normal);
      for (final slot in [
        'header',
        'left',
        'mainTop',
        'top',
        'tab',
        'body',
        'bottom',
        'right',
        'footer',
      ]) {
        expect(_paintedFill(tester, _fill(slot)), isNull, reason: slot);
      }
    });

    testWidgets('an app slot style still paints its fill', (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _host(
          PageLayout(
            customStyle: const PageLayoutStyle(
              header: WidgetStyle(backgroundColor: red),
            ),
            header: _slot('header'),
            body: const Text('body'),
          ),
        ),
      );
      expect(_paintedFill(tester, _fill('header')), red);
      expect(_paintedFill(tester, _fill('body')), isNull);
    });

    testWidgets('theme look: the page fill follows the theme', (tester) async {
      _view(tester);
      Widget page(StratumThemeData theme) => _host(
        PageLayout(header: _slot('header'), body: const Text('b')),
        theme: theme,
      );
      await tester.pumpWidget(page(defaultThemeSet.light));
      final outer = _paintedFill(tester, _outer);
      await tester.pumpWidget(page(defaultThemeSet.dark!));
      expect(_paintedFill(tester, _outer), isNot(outer));
    });

    testWidgets('custom style: customStyle sets one field and the '
        'others keep the theme', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            customStyle: const PageLayoutStyle(
              body: WidgetStyle(border: Border.fromBorderSide(BorderSide())),
            ),
            header: _slot('header'),
            body: const Text('b'),
          ),
        ),
      );
      final body = _style(tester, 'b');
      expect(body.border, const Border.fromBorderSide(BorderSide()));
      expect(body.backgroundColor, isNull);
      expect(_style(tester, 'header').backgroundColor, isNull);
    });

    testWidgets('custom style: a mainTop part style sets the mainTop fill and '
        "keeps the other slots' fills", (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _host(
          PageLayout(
            customStyle: const PageLayoutStyle(
              mainTop: WidgetStyle(backgroundColor: red),
            ),
            mainTop: _slot('mainTop'),
            top: _slot('top'),
            body: const Text('b'),
          ),
        ),
      );
      expect(_style(tester, 'mainTop').backgroundColor, red);
      expect(_style(tester, 'top').backgroundColor, isNull);
    });

    testWidgets('customStyle wins over the app-wide default, '
        'which wins over the theme', (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      const green = Color(0xFF00FF00);
      const blue = Color(0xFF0000FF);
      await tester.pumpWidget(
        _host(
          PageLayout(
            customStyle: const PageLayoutStyle(
              body: WidgetStyle(backgroundColor: red),
            ),
            header: _slot('header'),
            body: const Text('b'),
          ),
          parts: const {
            PageLayout: PageLayoutStyle(
              header: WidgetStyle(backgroundColor: green),
              body: WidgetStyle(backgroundColor: blue),
            ),
          },
        ),
      );
      expect(_style(tester, 'b').backgroundColor, red);
      expect(_style(tester, 'header').backgroundColor, green);
    });

    for (final absent in [
      'header',
      'left',
      'mainTop',
      'top',
      'tab',
      'bottom',
      'right',
      'footer',
      'snack',
    ]) {
      testWidgets('with $absent null it takes no space, no gap, and no '
          'semantics node', (tester) async {
        _view(tester);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_pageWithout(null, _widths(left: 200, right: 300))),
        );
        final withAll = _semanticsLabels(tester);
        await tester.pumpWidget(
          _host(_pageWithout(absent, _widths(left: 200, right: 300))),
        );
        // A bottom leaves the tree once its hide motion ends.
        await tester.pumpAndSettle();
        for (final entry in _expectedRects(absent).entries) {
          expect(_rect(tester, entry.key), entry.value, reason: entry.key);
        }
        expect(find.text(absent), findsNothing);
        final expected = withAll.where((label) => label != absent).toList();
        if (absent == 'left' || absent == 'right') {
          // A side pane's divider (two nodes) goes with the pane.
          final divider = expected.lastIndexOf('Resize panes');
          expected.removeRange(divider - 1, divider + 1);
        }
        expect(_semanticsLabels(tester), unorderedEquals(expected));
        handle.dispose();
      });
    }

    testWidgets('a null slot draws nothing', (tester) async {
      _view(tester);
      await tester.pumpWidget(_host(const PageLayout(body: Text('b'))));
      // Each slot box is a system-bar fill under its own focus order.
      final slotBoxes = find.descendant(
        of: find.byType(PageLayout),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is FocusTraversalOrder && widget.child is SystemBarFill,
        ),
      );
      expect(slotBoxes, findsOneWidget);

      await tester.pumpWidget(
        _host(PageLayout(header: _slot('header'), body: const Text('b'))),
      );
      expect(slotBoxes, findsNWidgets(2));
    });
  });

  group('PageLayout loading', () {
    testWidgets('taps do nothing while loading, and '
        'it reads Loading', (tester) async {
      _view(tester);
      final taps = <int>[];
      await tester.pumpWidget(
        _host(PageLayout(loading: true, body: _act(taps))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Act'), warnIfMissed: false);
      expect(taps, isEmpty);
      expect(_loading, findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('the default loading content is the indeterminate spinner as '
        'Figma draws it: large, not colored, '
        'with no announcement of its own', (tester) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(
        _host(const PageLayout(loading: true, body: Text('b'))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final spinner = tester.widget<StratumSpinnerIndeterminate>(
        find.byType(StratumSpinnerIndeterminate),
      );
      expect(spinner.size, WidgetSize.large);
      expect(spinner.colored, isFalse);
      expect(spinner.metrics, isNull);
      expect(find.byType(StratumSpinner), findsNothing);
      // The layer's live region speaks the label; the spinner adds no
      // announcement beside it.
      expect(announced, isEmpty);
    });

    for (final inverse in [false, true]) {
      testWidgets('the default loading spinner draws 48 px with no '
          'spinnerMetrics, ${inverse ? 'light' : 'dark'} wash', (tester) async {
        _view(tester);
        await tester.pumpWidget(
          _host(
            PageLayout(
              loading: true,
              loadingInverse: inverse,
              body: const Text('b'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          tester.getSize(find.byType(StratumSpinnerIndeterminate)),
          const Size.square(48),
        );
      });
    }

    testWidgets('spinnerMetrics reaches the loading spinner, alone and as a '
        "failed asset's stand-in", (tester) async {
      final forwarded = StratumSpinnerMetrics.of(WidgetSize.medium)
          .copyWith(side: 40, stroke: 3);
      final themes = <String, StratumThemeData>{
        'no asset': fakeTheme,
        'failed asset': _withLoadingAsset,
      };
      for (final entry in themes.entries) {
        _view(tester);
        await tester.pumpWidget(
          _host(
            PageLayout(
              loading: true,
              spinnerMetrics: forwarded,
              body: const Text('b'),
            ),
            theme: entry.value,
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        if (entry.key == 'failed asset') await tester.pump();

        final spinners = tester.widgetList<StratumSpinnerIndeterminate>(
          find.byType(StratumSpinnerIndeterminate),
        );
        expect(spinners, isNotEmpty, reason: entry.key);
        for (final spinner in spinners) {
          expect(spinner.metrics, forwarded, reason: entry.key);
        }
        expect(
          tester.getSize(find.byType(StratumSpinnerIndeterminate)),
          const Size.square(40),
          reason: entry.key,
        );
        if (entry.key == 'failed asset') {
          final box = find.ancestor(
            of: find.byType(StratumThemeAssetView),
            matching: find.byType(SizedBox),
          );
          expect(
            tester.getSize(box.first),
            Size.square(StratumSpinnerMetrics.of(WidgetSize.extraHuge).side),
          );
        }
      }
    });

    testWidgets('in Thai the layer reads the Thai built-in '
        'loading label', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('th'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: _host(const PageLayout(loading: true, body: Text('b'))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.bySemanticsLabel(
          builtInLabelsFor(const Locale('th')).loadingLabel,
        ),
        findsOneWidget,
      );
    });

    testWidgets('loading false lets taps through again and '
        'removes the layer', (tester) async {
      _view(tester);
      final taps = <int>[];
      Widget page(bool loading) =>
          _host(PageLayout(loading: loading, body: _act(taps)));
      await tester.pumpWidget(page(true));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(page(false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Act'));
      expect(taps, hasLength(1));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(_loading, findsNothing);
    });

    testWidgets('Tab reaches no body '
        'control while loading, and focus returns after', (tester) async {
      _view(tester);
      final node = FocusNode();
      addTearDown(node.dispose);
      Widget page(bool loading) => _host(
        PageLayout(
          loading: loading,
          body: _act([], node: node),
        ),
      );
      await tester.pumpWidget(page(false));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      await tester.pumpWidget(page(true));
      await tester.pump(const Duration(milliseconds: 200));
      expect(node.hasFocus, isFalse);
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(node.hasFocus, isFalse);
      }

      await tester.pumpWidget(page(false));
      await tester.pump();
      expect(node.hasFocus, isTrue);
    });

    testWidgets('Tab reaches the body once loading ends', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      Widget page(bool loading) => _host(
        PageLayout(
          loading: loading,
          body: Focus(
            focusNode: node,
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      );
      await tester.pumpWidget(page(false));
      await tester.pumpWidget(page(true));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.pumpWidget(page(false));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(node.hasPrimaryFocus, isTrue);
    });

    testWidgets('a dialog opened during loading keeps '
        'its focus when loading ends', (tester) async {
      _view(tester);
      final pageNode = FocusNode();
      final dialogNode = FocusNode();
      final loading = ValueNotifier(false);
      final navigator = GlobalKey<NavigatorState>();
      addTearDown(() {
        pageNode.dispose();
        dialogNode.dispose();
        loading.dispose();
      });
      await tester.pumpWidget(
        _host(
          Navigator(
            key: navigator,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => ValueListenableBuilder(
                valueListenable: loading,
                builder: (_, value, _) => PageLayout(
                  loading: value,
                  body: _act([], node: pageNode),
                ),
              ),
            ),
          ),
        ),
      );
      pageNode.requestFocus();
      await tester.pump();
      loading.value = true;
      await tester.pump();
      navigator.currentState!.push(
        RawDialogRoute<void>(
          pageBuilder: (_, _, _) => Focus(
            focusNode: dialogNode,
            autofocus: true,
            child: const Text('dialog'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(dialogNode.hasFocus, isTrue);

      loading.value = false;
      await tester.pump();
      await tester.pump();
      expect(dialogNode.hasFocus, isTrue);
      expect(pageNode.hasFocus, isFalse);
    });

    testWidgets('a control outside the page focused '
        'during loading keeps its focus when loading ends', (tester) async {
      _view(tester);
      final pageNode = FocusNode();
      final outside = FocusNode();
      addTearDown(() {
        pageNode.dispose();
        outside.dispose();
      });
      Widget page(bool loading) => _host(
        RowLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(focusNode: outside, child: const Text('outside')),
            Expanded(
              child: PageLayout(
                loading: loading,
                body: _act([], node: pageNode),
              ),
            ),
          ],
        ),
      );
      await tester.pumpWidget(page(false));
      pageNode.requestFocus();
      await tester.pump();
      await tester.pumpWidget(page(true));
      await tester.pump();
      outside.requestFocus();
      await tester.pump();

      await tester.pumpWidget(page(false));
      await tester.pump();
      expect(outside.hasFocus, isTrue);
      expect(pageNode.hasFocus, isFalse);
    });

    testWidgets('focus returns to the body control even '
        'when an outside control was focused before it', (tester) async {
      _view(tester);
      final pageNode = FocusNode();
      final outside = FocusNode();
      addTearDown(() {
        pageNode.dispose();
        outside.dispose();
      });
      Widget page(bool loading) => _host(
        RowLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(focusNode: outside, child: const Text('outside')),
            Expanded(
              child: PageLayout(
                loading: loading,
                body: _act([], node: pageNode),
              ),
            ),
          ],
        ),
      );
      await tester.pumpWidget(page(false));
      outside.requestFocus();
      await tester.pump();
      pageNode.requestFocus();
      await tester.pump();

      await tester.pumpWidget(page(true));
      await tester.pump();
      expect(pageNode.hasFocus, isFalse);

      await tester.pumpWidget(page(false));
      await tester.pump();
      expect(pageNode.hasFocus, isTrue);
      expect(outside.hasFocus, isFalse);
    });

    testWidgets('a loadingBuilder replaces the plain spinner '
        'while the layer still blocks', (tester) async {
      _view(tester);
      final taps = <int>[];
      await tester.pumpWidget(
        _host(
          PageLayout(
            loading: true,
            loadingBuilder: (_) => const Text('mine'),
            body: _act(taps),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('mine'), findsOneWidget);
      expect(find.text('Loading'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.text('Act'), warnIfMissed: false);
      expect(taps, isEmpty);
    });

    testWidgets('a loadingLabel draws centered under the default content, '
        'a space md gap below it', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          const PageLayout(
            loading: true,
            loadingLabel: _loadingLabel,
            body: Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final gap = StratumTheme.of(tester.element(find.text(_loadingLabel)))
          .space
          .md;
      final spinner = tester.getRect(find.byType(StratumSpinnerIndeterminate));
      final label = tester.getRect(find.text(_loadingLabel));
      expect(label.top, spinner.bottom + gap);
      expect(label.center.dx, _desktop.width / 2);
      expect(spinner.center.dx, _desktop.width / 2);
    });

    testWidgets('a loadingLabel draws in the paragraph size 18 regular and the '
        'primary inverse text color of each theme', (tester) async {
      _view(tester);
      final colors = <Color?>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await tester.pumpWidget(
          _host(
            const PageLayout(
              loading: true,
              loadingLabel: _loadingLabel,
              body: Text('b'),
            ),
            theme: theme,
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        final style = tester.widget<Text>(find.text(_loadingLabel)).style!;
        final expected = StratumTextStyle.paragraph.s18.regular.build(
          tester.element(find.text(_loadingLabel)),
        );
        expect(style.fontSize, expected.fontSize);
        expect(style.fontFamily, expected.fontFamily);
        expect(style.fontWeight, FontWeight.w400);
        expect(style.color, theme.color.text.defaults.primaryInverse);
        colors.add(style.color);
      }
      expect(colors.first, isNot(colors.last));
    });

    testWidgets('the default spinner paints the inverse primary icon color, '
        'and the tertiary icon color with loadingInverse, in each theme', (
      tester,
    ) async {
      _view(tester);
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        for (final inverse in [false, true]) {
          await tester.pumpWidget(
            _host(
              PageLayout(
                loading: true,
                loadingInverse: inverse,
                body: const Text('b'),
              ),
              theme: theme,
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));
          final ring = inverse
              ? theme.color.icon.defaults.tertiary
              : theme.color.icon.defaults.primaryInverse;
          expect(
            tester.renderObject(
              find
                  .descendant(
                    of: find.byType(CircularProgressIndicator),
                    matching: find.byType(CustomPaint),
                  )
                  .first,
            ),
            // The transparent track is drawn first; the ring follows it.
            paints
              ..arc(color: const Color(0x00000000))
              ..arc(color: ring),
          );
        }
      }
    });

    testWidgets('loadingInverse washes the page in the normal background at '
        'the scrim opacity under blur level 1 and draws the label in the '
        'secondary text color', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          const PageLayout(
            loading: true,
            loadingInverse: true,
            loadingLabel: _loadingLabel,
            body: Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final normal = fakeTheme.color.background.defaults.normal;
      expect(
        _washColor(tester),
        normal.withValues(alpha: normal.a * fakeTheme.opacity.scrim),
      );
      expect(_washFilter(tester), fakeTheme.blur.level1.blur);
      final style = tester.widget<Text>(find.text(_loadingLabel)).style!;
      expect(style.color, fakeTheme.color.text.defaults.secondary);
      expect(
        style.fontSize,
        StratumTextStyle.paragraph.s18.regular
            .build(tester.element(find.text(_loadingLabel)))
            .fontSize,
      );
    });

    testWidgets('loadingInverse still takes a per-instance loading part '
        'style', (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _host(
          PageLayout(
            loading: true,
            loadingInverse: true,
            loadingBuilder: (_) => const SizedBox(),
            customStyle: const PageLayoutStyle(
              loading: WidgetStyle(backgroundColor: red),
            ),
            body: const Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), red);
      expect(_washFilter(tester), fakeTheme.blur.level1.blur);
    });

    testWidgets('a loadingLabel under a loadingBuilder draws no text', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            loading: true,
            loadingLabel: _loadingLabel,
            loadingBuilder: (_) => const Text('mine'),
            body: const Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('mine'), findsOneWidget);
      expect(find.text(_loadingLabel), findsNothing);
    });

    test('an empty loadingLabel is rejected', () {
      expect(() => PageLayout(loadingLabel: ''), throwsAssertionError);
      expect(() => const PageLayout(loadingLabel: 'Saving'), returnsNormally);
    });

    testWidgets('with no loadingLabel the layer draws the built-in loading '
        'label under the spinner and announces it once', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const PageLayout(loading: true, body: Text('b'))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Loading'), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(2));
      expect(
        tester.getSemantics(_loading),
        matchesSemantics(label: 'Loading', isLiveRegion: true),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a loadingLabel replaces the built-in label on screen and in '
        'the announcement', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const PageLayout(
            loading: true,
            loadingLabel: 'Saving',
            body: Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Saving'), findsOneWidget);
      expect(find.text('Loading'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Saving')),
        matchesSemantics(label: 'Saving', isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('showLoadingLabel false draws no text and the layer still '
        'reads the built-in loading label', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const PageLayout(
            loading: true,
            showLoadingLabel: false,
            body: Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Loading'), findsNothing);
      expect(find.byType(Text), findsOneWidget);
      expect(
        tester.getSemantics(_loading),
        matchesSemantics(label: 'Loading', isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('showLoadingLabel false draws no text and the layer still '
        'reads a custom loadingLabel', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const PageLayout(
            loading: true,
            loadingLabel: 'Saving',
            showLoadingLabel: false,
            body: Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Saving'), findsNothing);
      expect(find.byType(Text), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Saving')),
        matchesSemantics(label: 'Saving', isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('the loading layer washes the page in the inverse normal '
        'background at the scrim opacity and blurs it by blur level 1, under '
        'its content', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            loading: true,
            loadingBuilder: (_) => const Text('busy'),
            body: const Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final inverse = fakeTheme.color.background.defaults.normalInverse;
      expect(
        _washColor(tester),
        inverse.withValues(alpha: inverse.a * fakeTheme.opacity.scrim),
      );
      expect(_washFilter(tester), fakeTheme.blur.level1.blur);
      expect(tester.getRect(_wash), Offset.zero & _desktop);

      final stack = tester.widget<StackLayout>(
        find
            .ancestor(of: find.text('busy'), matching: find.byType(StackLayout))
            .first,
      );
      expect(stack.children, hasLength(2));
      expect(
        find.descendant(
          of: find.byWidget(stack.children.first),
          matching: _wash,
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byWidget(stack.children.last),
          matching: find.text('busy'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the wash fades in and out with the layer', (tester) async {
      _view(tester);
      Widget page(bool loading) => _host(
        PageLayout(
          loading: loading,
          loadingBuilder: (_) => const SizedBox(),
          body: const Text('b'),
        ),
        theme: motionTheme(fast: const Duration(milliseconds: 100)),
      );
      await tester.pumpWidget(page(false));
      expect(_wash, findsNothing);
      await tester.pumpWidget(page(true));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_wash, findsOneWidget);
      expect(_opacity(tester), inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_opacity(tester), 1);

      await tester.pumpWidget(page(false));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_wash, findsOneWidget);
      expect(_opacity(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_wash, findsNothing);
    });

    testWidgets('theme look: the loading wash follows the theme', (
      tester,
    ) async {
      _view(tester);
      Widget page(StratumThemeData theme) => _host(
        PageLayout(
          loading: true,
          loadingBuilder: (_) => const SizedBox(),
          body: const Text('b'),
        ),
        theme: theme,
      );
      await tester.pumpWidget(page(defaultThemeSet.light));
      await tester.pump(const Duration(milliseconds: 200));
      final light = _washColor(tester);
      await tester.pumpWidget(page(defaultThemeSet.dark!));
      await tester.pump(const Duration(milliseconds: 200));
      final dark = defaultThemeSet.dark!;
      final inverse = dark.color.background.defaults.normalInverse;
      expect(_washColor(tester), isNot(light));
      expect(
        _washColor(tester),
        inverse.withValues(alpha: inverse.a * dark.opacity.scrim),
      );
    });

    testWidgets('custom style: a per-instance loading part style sets the '
        "wash color and keeps the theme's blur", (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _host(
          PageLayout(
            loading: true,
            loadingBuilder: (_) => const SizedBox(),
            customStyle: const PageLayoutStyle(
              loading: WidgetStyle(backgroundColor: red),
            ),
            body: const Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), red);
      expect(_washFilter(tester), fakeTheme.blur.level1.blur);
    });

    testWidgets('custom style: a loading part with a zero blur paints the '
        'custom color under a blur of sigma 0', (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _host(
          PageLayout(
            loading: true,
            loadingBuilder: (_) => const SizedBox(),
            customStyle: const PageLayoutStyle(
              loading: WidgetStyle(
                backgroundColor: red,
                backgroundBlur: ImageBlurFilter(),
              ),
            ),
            body: const Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), red);
      expect(_washFilter(tester), const ImageBlurFilter().blur);
      expect(_washFilter(tester), isNot(fakeTheme.blur.level1.blur));
    });

    testWidgets('custom style: a loading part with a window override shows '
        'the override at its window size only', (tester) async {
      const red = Color(0xFFFF0000);
      const green = Color(0xFF00FF00);
      Widget page() => _host(
        PageLayout(
          loading: true,
          loadingBuilder: (_) => const SizedBox(),
          customStyle: PageLayoutStyle(
            loading: const WidgetStyle(backgroundColor: green)
                .at(tablet: const WidgetStyle(backgroundColor: red)),
          ),
          body: const Text('b'),
        ),
      );
      _view(tester, size: _tablet);
      await tester.pumpWidget(page());
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), red);

      _view(tester, size: _phone);
      await tester.pumpWidget(page());
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), green);
    });

    testWidgets('an app-wide loading part style restyles the wash and the '
        'per-instance one wins field by field', (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      const green = Color(0xFF00FF00);
      const border = Border.fromBorderSide(BorderSide());
      Widget page(PageLayoutStyle? custom) => _host(
        PageLayout(
          loading: true,
          loadingBuilder: (_) => const SizedBox(),
          customStyle: custom,
          body: const Text('b'),
        ),
        parts: const {
          PageLayout: PageLayoutStyle(
            loading: WidgetStyle(backgroundColor: green),
          ),
        },
      );
      await tester.pumpWidget(page(null));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), green);

      await tester.pumpWidget(
        page(const PageLayoutStyle(loading: WidgetStyle(border: border))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), green);
      expect(_washBorder(tester), border);

      await tester.pumpWidget(
        page(const PageLayoutStyle(loading: WidgetStyle(backgroundColor: red))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_washColor(tester), red);
      expect(_washFilter(tester), fakeTheme.blur.level1.blur);
    });

    testWidgets('UX states: loading shows the theme loading asset in a box the '
        'spinner extra-huge side and reads Loading', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          const PageLayout(loading: true, body: Text('b')),
          theme: _withLoadingAsset,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final box = find.ancestor(
        of: find.byType(StratumThemeAssetView),
        matching: find.byType(SizedBox),
      );
      final side = StratumSpinnerMetrics.of(WidgetSize.extraHuge).side;
      expect(side, 96);
      expect(find.byType(StratumThemeAssetView), findsOneWidget);
      expect(
        tester
            .widget<StratumThemeAssetView>(find.byType(StratumThemeAssetView))
            .fit,
        BoxFit.contain,
      );
      expect(tester.getSize(box.first), Size.square(side));
      expect(_loading, findsOneWidget);
    });

    testWidgets(
      'UX states: loading still shows the plain spinner when the theme '
      'loading asset fails to load',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(
          _host(
            const PageLayout(loading: true, body: Text('b')),
            theme: _withLoadingAsset,
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'UX states: the spinner of a loading asset that fails keeps the size it '
      'has with no asset, centered in the asset box',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(
          _host(const PageLayout(loading: true, body: Text('b'))),
        );
        await tester.pump(const Duration(milliseconds: 200));
        final plain = tester.getSize(find.byType(StratumSpinnerIndeterminate));

        await tester.pumpWidget(
          _host(
            const PageLayout(loading: true, body: Text('b')),
            theme: _withLoadingAsset,
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump();

        final spinner = find.byType(StratumSpinnerIndeterminate);
        expect(tester.getSize(spinner), plain);
        final box = find.ancestor(
          of: find.byType(StratumThemeAssetView),
          matching: find.byType(SizedBox),
        );
        expect(tester.getCenter(spinner), tester.getCenter(box.first));
      },
    );

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      for (final (look, theme) in [
        ('plain', fakeTheme),
        ('failed asset', _withLoadingAsset),
      ]) {
        testWidgets(
          'reduced motion: with $source reduced motion the $look loading '
          'spinner holds a still partial arc from the first frame',
          (tester) async {
            _view(tester);
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            double? arc() => tester
                .widget<CircularProgressIndicator>(
                  find.byType(CircularProgressIndicator),
                )
                .value;
            await tester.pumpWidget(
              _host(
                const PageLayout(loading: true, body: Text('b')),
                theme: theme,
                media: (data) => data.copyWith(disableAnimations: app),
              ),
            );
            await tester.pump();
            expect(arc(), allOf(isNotNull, greaterThan(0), lessThan(1)));

            await tester.pump(const Duration(seconds: 2));
            expect(arc(), allOf(isNotNull, greaterThan(0), lessThan(1)));
            expect(tester.hasRunningAnimations, isFalse);
          },
        );
      }
    }

    testWidgets(
      'UX states: loading shows the plain spinner when the theme sets no '
      'loading asset',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(
          _host(const PageLayout(loading: true, body: Text('b'))),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(StratumThemeAssetView), findsNothing);
      },
    );

    testWidgets(
      'UX states: a loadingBuilder wins over the theme loading asset',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(
          _host(
            PageLayout(
              loading: true,
              loadingBuilder: (_) => const Text('mine'),
              body: const Text('b'),
            ),
            theme: _withLoadingAsset,
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('mine'), findsOneWidget);
        expect(find.byType(StratumThemeAssetView), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );
  });

  group('PageLayoutController', () {
    test('holds the widths it starts with and notifies once per changed '
        'set', () {
      final controller = PageLayoutController(leftWidth: 280, rightWidth: 320);
      addTearDown(controller.dispose);
      var notes = 0;
      controller.addListener(() => notes++);
      expect(controller.leftWidth, 280);
      expect(controller.rightWidth, 320);
      controller.leftWidth = 300;
      expect(notes, 1);
      controller.leftWidth = 300;
      expect(notes, 1);
      controller.rightWidth = null;
      expect(notes, 2);
      expect(controller.rightWidth, isNull);
    });

    testWidgets('PageLayout.of returns the passed controller, which the '
        'page never disposes', (tester) async {
      _view(tester);
      final controller = PageLayoutController();
      addTearDown(controller.dispose);
      PageLayoutController? found;
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: controller,
            body: Builder(
              builder: (context) {
                found = PageLayout.of(context);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      expect(found, same(controller));
      await tester.pumpWidget(const SizedBox.shrink());
      void listener() {}
      controller
        ..addListener(listener)
        ..removeListener(listener);
    });

    testWidgets('with none passed the page makes its own controller and '
        'disposes it with the page', (tester) async {
      _view(tester);
      PageLayoutController? found;
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: Builder(
              builder: (context) {
                found = PageLayout.of(context);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      expect(found, isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(() => found!.addListener(() {}), throwsFlutterError);
    });

    testWidgets('a passed controller replaces the own one, and the own '
        'one that follows starts from its widths', (tester) async {
      _view(tester);
      final passed = PageLayoutController(leftWidth: 240);
      addTearDown(passed.dispose);
      PageLayoutController? found;
      Widget page(PageLayoutController? controller) => _host(
        PageLayout(
          controller: controller,
          body: Builder(
            builder: (context) {
              found = PageLayout.of(context);
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpWidget(page(null));
      final own = found!;
      await tester.pumpWidget(page(passed));
      expect(found, same(passed));
      expect(() => own.addListener(() {}), throwsFlutterError);
      await tester.pumpWidget(page(null));
      expect(found, isNot(same(passed)));
      expect(found!.leftWidth, 240);
    });

    testWidgets('PageLayout.of throws a FlutterError naming PageLayout '
        'with none above', (tester) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            PageLayout.of(context);
            return const SizedBox.shrink();
          },
        ),
      );
      final error = tester.takeException();
      expect(error, isA<FlutterError>());
      expect('$error', contains('PageLayout'));
    });
  });

  group('PageLayout close glyph', () {
    testWidgets('the overlay drawer close button draws the Figma X glyph', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            rightAsOverlay: true,
            right: const Text('right pane'),
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => PageLayout.of(context).openRight(),
                child: const Text('Open right'),
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);

      await tester.tap(find.text('Open right'));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);
    });
  });

  group('PageLayout inlinePanes', () {
    testWidgets('the default inlinePanes, off with a tablet override that '
        'turns it on, shows the side panes as drawers on a mobile window', (
      tester,
    ) async {
      _view(tester, size: _phone);
      await tester.pumpWidget(
        _host(
          const PageLayout(
            left: Text('left pane'),
            right: Text('right pane'),
            body: Text('body'),
          ),
        ),
      );
      expect(find.text('left pane'), findsNothing);
      expect(find.text('right pane'), findsNothing);
    });

    testWidgets('the same page shows the side panes inline beside the body '
        'on a tablet window', (tester) async {
      _view(tester, size: _tablet);
      await tester.pumpWidget(
        _host(
          const PageLayout(
            left: Text('left pane'),
            right: Text('right pane'),
            body: Text('body'),
          ),
        ),
      );
      expect(find.text('left pane'), findsOneWidget);
      expect(find.text('right pane'), findsOneWidget);
      expect(
        _rect(tester, 'left pane').right,
        lessThanOrEqualTo(_rect(tester, 'body').left),
      );
      expect(
        _rect(tester, 'body').right,
        lessThanOrEqualTo(_rect(tester, 'right pane').left),
      );
    });

    testWidgets('a mobile window widening across the tablet breakpoint '
        'rebuilds the page once, with the side panes inline', (tester) async {
      var builds = 0;
      _view(tester, size: _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            left: Builder(
              builder: (context) {
                builds++;
                return const Text('left pane');
              },
            ),
            body: const Text('body'),
          ),
        ),
      );
      expect(find.text('left pane'), findsNothing);
      expect(builds, 0);
      _view(tester);
      await tester.pumpAndSettle();
      expect(find.text('left pane'), findsOneWidget);
      expect(builds, 1);
      await tester.pump();
      expect(builds, 1);
    });

    testWidgets('a resize inside desktop does not rebuild the left '
        'slot', (tester) async {
      var builds = 0;
      _view(tester);
      await tester.pumpWidget(
        _host(
          PageLayout(
            left: Builder(
              builder: (context) {
                builds++;
                return const Text('left pane');
              },
            ),
            body: const Text('body'),
          ),
        ),
      );
      expect(builds, 1);
      _view(tester, size: const Size(1450, 900));
      await tester.pumpAndSettle();
      expect(builds, 1);
    });
  });

  group('PageLayout accessibility gate', () {
    testWidgets(
      'contrast and labels: slot text on the slot fills passes contrast',
      (tester) async {
        _view(tester, size: _phone);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            const PageLayout(header: Text('Header'), body: _centerBody),
            theme: defaultThemeSet.light,
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab follows header, left, its divider, mainTop, '
      'top, tab, body, bottom, the right divider, right, footer',
      (tester) async {
        _view(tester);
        final order = <String>[];
        Widget stop(String name) => Focus(
          onFocusChange: (focused) {
            if (focused) order.add(name);
          },
          child: Text(name),
        );
        // A divider takes focus on its own node, which no slot stop hears.
        void onFocus() {
          final label = FocusManager.instance.primaryFocus?.debugLabel ?? '';
          if (label.startsWith('SplitLayout divider')) order.add('divider');
        }

        FocusManager.instance.addListener(onFocus);
        addTearDown(() => FocusManager.instance.removeListener(onFocus));
        await tester.pumpWidget(
          _host(
            PageLayout(
              header: stop('header'),
              left: stop('left'),
              mainTop: stop('mainTop'),
              top: stop('top'),
              tab: stop('tab'),
              // Reading order would visit right's top stop before the
              // body's stop at its foot; the slot order puts body first.
              body: Align(
                alignment: Alignment.bottomCenter,
                child: stop('body'),
              ),
              bottom: stop('bottom'),
              right: Align(
                alignment: Alignment.topCenter,
                child: stop('right'),
              ),
              footer: stop('footer'),
            ),
          ),
        );
        for (var i = 0; i < 11; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(order, [
          'header',
          'left',
          'divider',
          'mainTop',
          'top',
          'tab',
          'body',
          'bottom',
          'divider',
          'right',
          'footer',
        ]);
      },
    );

    // The layer only fades, whatever the motion setting: one frame after
    // loading turns true its bounds are the settled ones, and the fade still
    // runs over the theme's fast level.
    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the '
          'loading layer only fades, over the fast level', (tester) async {
        _view(tester);
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget page(bool loading) => _host(
          PageLayout(loading: loading, body: const Text('b')),
          theme: motionTheme(fast: const Duration(milliseconds: 100)),
          media: (data) => data.copyWith(disableAnimations: app),
        );
        await tester.pumpWidget(page(false));
        await tester.pumpWidget(page(true));
        expect(tester.getRect(_loading), Offset.zero & _desktop);
        expect(tester.getRect(_wash.first), Offset.zero & _desktop);
        final label = tester.getRect(find.text('Loading'));
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.getRect(_loading), Offset.zero & _desktop);
        expect(tester.getRect(_wash.first), Offset.zero & _desktop);
        expect(tester.getRect(find.text('Loading')), label);
        expect(_opacity(tester), inExclusiveRange(0, 1));
        await tester.pump(const Duration(milliseconds: 50));
        expect(_opacity(tester), 1);
      });
    }

    testWidgets('text scale: at twice the text size the hug slots grow with no '
        'overflow', (tester) async {
      _view(tester, size: _phone);
      Widget page(double scale) => _host(
        const PageLayout(
          header: Text('A header title'),
          mainTop: Text('A main top title'),
          footer: Text('A footer line'),
          body: Text('b'),
        ),
        media: (data) => data.copyWith(textScaler: TextScaler.linear(scale)),
      );
      await tester.pumpWidget(page(1));
      final header = tester.getSize(_fill('A header title')).height;
      final mainTop = tester.getSize(_fill('A main top title')).height;
      await tester.pumpWidget(page(2));
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_fill('A header title')).height,
        greaterThan(header),
      );
      expect(
        tester.getSize(_fill('A main top title')).height,
        greaterThan(mainTop),
      );
    });

    testWidgets('text scale: at twice the text size mainTop grows beside the '
        'inline panes and right follows its foot', (tester) async {
      _view(tester, size: _tablet);
      Widget page(double scale) => _host(
        PageLayout(
          controller: _widths(left: 200, right: 300),
          left: const Text('left'),
          mainTop: const Text('A main top title'),
          right: const Text('right'),
          body: const Text('b'),
        ),
        media: (data) => data.copyWith(textScaler: TextScaler.linear(scale)),
      );
      await tester.pumpWidget(page(1));
      final mainTop = tester.getSize(_fill('A main top title')).height;
      await tester.pumpWidget(page(2));
      expect(tester.takeException(), isNull);
      final grown = tester.getRect(_fill('A main top title'));
      expect(grown.height, greaterThan(mainTop));
      expect(_rect(tester, 'right').top, grown.bottom);
    });

    testWidgets('screen reader: slots keep their child nodes unchanged', (
      tester,
    ) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: TextButton(onPressed: () {}, child: const Text('Head')),
            mainTop: TextButton(onPressed: () {}, child: const Text('Top')),
            body: TextButton(onPressed: () {}, child: const Text('Act')),
          ),
        ),
      );
      for (final label in ['Head', 'Top', 'Act']) {
        expect(
          tester.getSemantics(find.text(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasTapAction: true,
            hasFocusAction: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: the loading layer reads as a live '
        'region labeled Loading', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          PageLayout(
            loading: true,
            loadingBuilder: (_) => const SizedBox(),
            body: const Text('b'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester.getSemantics(_loading),
        matchesSemantics(label: 'Loading', isLiveRegion: true),
      );
      expect(_wash, findsOneWidget);
      expect(tester.getSemantics(_loading).childrenCount, 0);
      handle.dispose();
    });

    testWidgets('screen reader: the loading layer announces loadingLabel in '
        'place of Loading, with and without a loadingBuilder', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      for (final (builder, drawn) in <(WidgetBuilder?, bool)>[
        (null, true),
        ((_) => const SizedBox(), false),
      ]) {
        await tester.pumpWidget(
          _host(
            PageLayout(
              loading: true,
              loadingLabel: _loadingLabel,
              loadingBuilder: builder,
              body: const Text('b'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text(_loadingLabel), drawn ? findsOneWidget : findsNothing);
        expect(
          tester.getSemantics(find.bySemanticsLabel(_loadingLabel)),
          matchesSemantics(label: _loadingLabel, isLiveRegion: true),
        );
        expect(_loading, findsNothing);
      }
      handle.dispose();
    });

    testWidgets('text scale: at twice the text size the loading label wraps '
        'with no overflow', (tester) async {
      _view(tester, size: _phone);
      const long =
          'Saving your changes and syncing them to every device you own';
      Widget page(double scale) => _host(
        const PageLayout(loading: true, loadingLabel: long, body: Text('b')),
        media: (data) => data.copyWith(textScaler: TextScaler.linear(scale)),
      );
      await tester.pumpWidget(page(1));
      await tester.pump(const Duration(milliseconds: 200));
      final height = tester.getSize(find.text(long)).height;
      await tester.pumpWidget(page(2));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      final label = find.text(long);
      expect(tester.getSize(label).height, greaterThan(height));
      final inset = StratumTheme.of(tester.element(label)).space.md;
      final rect = tester.getRect(label);
      expect(rect.left, greaterThanOrEqualTo(inset));
      expect(rect.right, lessThanOrEqualTo(_phone.width - inset));
      expect(tester.widget<Text>(label).maxLines, isNull);
      expect(
        tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
        isFalse,
      );
    });

    testWidgets('contrast in every theme: the loading label passes contrast '
        'over the wash in every bundled theme, but the listed pairs that '
        'measure under 4.5', (tester) async {
      _view(tester, size: _phone);
      final themes = {
        'light': defaultThemeSet.light,
        'dark': defaultThemeSet.dark!,
        'highContrastLight': defaultThemeSet.highContrastLight!,
        'highContrastDark': defaultThemeSet.highContrastDark!,
      };
      final below = <String>{};
      final ringBelow = <String>{};
      for (final MapEntry(key: name, value: theme) in themes.entries) {
        for (final inverse in [false, true]) {
          await tester.pumpWidget(
            _host(
              PageLayout(
                loading: true,
                loadingInverse: inverse,
                loadingLabel: _loadingLabel,
                body: const SizedBox.expand(),
              ),
              theme: theme,
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));
          final text = tester.widget<Text>(find.text(_loadingLabel)).style!;
          final page = theme.color.background.defaults.normal;
          final seen = Color.alphaBlend(_washColor(tester)!, page);
          final ratio = _contrast(text.color!, seen);
          final ringColor = inverse
              ? theme.color.icon.defaults.tertiary
              : theme.color.icon.defaults.primaryInverse;
          final ring = _contrast(ringColor, seen);
          if (ratio < 4.5) below.add('$name inverse=$inverse');
          if (ring < 3) ringBelow.add('$name inverse=$inverse');
        }
      }
      expect(below, _labelBelowContrast);
      expect(ringBelow, _spinnerBelowContrast);
    });

    testWidgets(
      'contrast in every theme: slot text passes contrast in every bundled '
      'theme',
      (tester) async {
        _view(tester, size: _phone);
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await tester.pumpWidget(
            _host(
              const PageLayout(header: Text('Header'), body: _centerBody),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          await tester.pumpWidget(
            _host(
              PageLayout(
                loading: true,
                loadingBuilder: (_) => const Center(child: Text('Busy')),
                body: const Text('b'),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets('contrast and labels: loading text passes contrast over a body '
        'of the opposite polarity in the light and dark themes', (
      tester,
    ) async {
      _view(tester, size: _phone);
      final handle = tester.ensureSemantics();
      for (final (theme, body) in [
        (defaultThemeSet.light, const Color(0xFF000000)),
        (defaultThemeSet.dark!, const Color(0xFFFFFFFF)),
      ]) {
        await tester.pumpWidget(
          _host(
            PageLayout(
              loading: true,
              loadingBuilder: (_) => const Center(child: Text('Busy')),
              customStyle: PageLayoutStyle(
                body: WidgetStyle(backgroundColor: body),
              ),
              body: const SizedBox.expand(),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets(
      'color-only meaning: loading also shows a spinner shape under high '
      'contrast',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(
          _host(
            const PageLayout(loading: true, body: Text('b')),
            highContrast: true,
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );
  });
}
