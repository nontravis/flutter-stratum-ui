import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

const _pusherKey = Key('pusher');
const _firstStopKey = Key('first-stop');
const _pageTopStopKey = Key('page-top-stop');
const _pageBodyStopKey = Key('page-body-stop');
const _title = 'Filters';
const _longTitle =
    'A page title long enough that it can never fit on one line at twice '
    'the text size inside a narrow modal surface';

/// One focus stop that [stopKey] names.
class _Stop extends StatelessWidget {
  const new({required this.stopKey, this.node});

  final Key stopKey;
  final FocusNode? node;

  @override
  Widget build(BuildContext context) => Focus(
    key: stopKey,
    focusNode: node,
    child: const SizedBox(width: 60, height: 20),
  );
}

/// The page every test pushes: a stop in its top slot and one in its body.
ModalPage _page({String title = _title}) => ModalPage(
  title: title,
  top: const _Stop(stopKey: _pageTopStopKey),
  body: const _Stop(stopKey: _pageBodyStopKey),
);

/// The first page's body: the pushing stop, shown while [showPusher] holds,
/// and a second stop that stays.
class _FirstBody extends StatelessWidget {
  const new({
    required this.pusher,
    required this.showPusher,
    required this.onPages,
  });

  final FocusNode pusher;
  final ValueListenable<bool> showPusher;
  final void Function(ModalPages pages) onPages;

  @override
  Widget build(BuildContext context) {
    onPages(ModalPages.of(context));
    return ValueListenableBuilder<bool>(
      valueListenable: showPusher,
      builder: (context, shown, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (shown) _Stop(stopKey: _pusherKey, node: pusher),
          const _Stop(stopKey: _firstStopKey),
        ],
      ),
    );
  }
}

/// [child] under the app's Tab key, in a focused scope, with the header
/// scope `StratumApplication` provides.
Widget _keyboardHost(Widget child, {StratumThemeData? theme}) => themedHost(
  theme: theme,
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: ModalPageHeaderScope(
          builder: buildModalPageHeader,
          child: child,
        ),
      ),
    ),
  ),
);

/// The harness a test drives: an inline layout of [type] whose first page
/// holds [_FirstBody].
class _Rig {
  new({this.type = ModalLayoutType.modal});

  final ModalLayoutType type;
  final FocusNode pusher = FocusNode(debugLabel: 'pusher');
  final ValueNotifier<bool> showPusher = ValueNotifier(true);
  late ModalPages pages;

  Widget layout() => ModalLayout(
    type: type,
    onClose: () {},
    body: _FirstBody(
      pusher: pusher,
      showPusher: showPusher,
      onPages: (p) => pages = p,
    ),
  );

  Widget host({StratumThemeData? theme}) =>
      _keyboardHost(layout(), theme: theme);

  Future<void> pump(
    WidgetTester tester, {
    StratumThemeData? theme,
    Widget Function(Widget host)? wrap,
  }) async {
    addTearDown(pusher.dispose);
    addTearDown(showPusher.dispose);
    final host = this.host(theme: theme);
    await tester.pumpWidget(wrap == null ? host : wrap(host));
    await tester.pumpAndSettle();
  }

  /// Pushes the page from the pushing stop, as an EndUser's press would.
  Future<void> push(
    WidgetTester tester, {
    ModalPage? page,
    bool fromPusher = true,
  }) async {
    if (fromPusher) pusher.requestFocus();
    await tester.pump();
    unawaited(pages.push<Object?>(page ?? _page()));
    await tester.pumpAndSettle();
  }
}

/// Whether the primary focus sits on [subject] or below it.
bool _focusIn(Finder subject) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  return find
      .descendant(
        of: subject,
        matching: find.byElementPredicate((e) => identical(e, context)),
        matchRoot: true,
      )
      .evaluate()
      .isNotEmpty;
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

/// The nodes that scope a route and name it, in the tree.
Iterable<SemanticsNode> _namedScreens(WidgetTester tester) =>
    find.semantics.byPredicate((node) {
      final flags = node.getSemanticsData().flagsCollection;
      return flags.scopesRoute && flags.namesRoute;
    }).evaluate();

Widget _app() => StratumThemeApplication(
  themes: StratumThemeSet(light: fakeStratumTheme()),
  themeMode: ThemeMode.light,
  child: ModalPageHeaderScope(
    builder: buildModalPageHeader,
    child: WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: const SizedBox.expand(),
    ),
  ),
);

void main() {
  group('modal pages accessibility gate', () {
    testWidgets('screen reader: a page past the first reads as a named screen '
        'with its title as the name', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.pump(tester);
      expect(_namedScreens(tester), isEmpty);

      await rig.push(tester);
      final screen = _namedScreens(tester).single;
      expect(screen.label, _title);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: the first page keeps the modal label and the '
        'page past it takes the title', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(1400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app());
      final opener = tester.element(find.byType(SizedBox));
      late ModalPages pages;
      unawaited(
        showModalLayout<String>(
          opener,
          type: ModalLayoutType.modal,
          builder: (_) => ModalLayout(
            body: Builder(
              builder: (context) {
                pages = ModalPages.of(context);
                return const Text('first body');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _namedScreens(tester).single.label,
        builtInLabelsOf(opener).dialogLabel,
      );

      unawaited(pages.push<Object?>(_page()));
      await tester.pumpAndSettle();
      expect(_namedScreens(tester).map((node) => node.label), contains(_title));

      pages.pop<Object?>();
      await tester.pumpAndSettle();
      expect(
        _namedScreens(tester).single.label,
        builtInLabelsOf(opener).dialogLabel,
      );
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: the Back button reads the built-in back label '
        'as a button', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.pump(tester);
      await rig.push(tester);
      final back = builtInLabelsOf(
        tester.element(find.byType(StratumBackButton)),
      ).backLabel;
      expect(
        tester.getSemantics(find.bySemanticsLabel(back)),
        isSemantics(
          label: back,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    for (final type in [ModalLayoutType.modal, ModalLayoutType.bottomSheet]) {
      testWidgets('keyboard and focus: a pushed page in a $type takes focus on '
          'its first stop after the header', (tester) async {
        final rig = _Rig(type: type);
        await rig.pump(tester);
        await rig.push(tester);
        expect(_focusIn(find.byKey(_pageTopStopKey)), isTrue);
        expect(_focusIn(find.byType(StratumBackButton)), isFalse);
      });

      testWidgets('keyboard and focus: Shift+Tab from a pushed page in a $type '
          'reaches the Back button first and the dismiss stop is last', (
        tester,
      ) async {
        final rig = _Rig(type: type);
        await rig.pump(tester);
        await rig.push(tester);

        await _shiftTab(tester);
        expect(_focusIn(find.byType(StratumBackButton)), isTrue);

        // Past the first stop the order wraps to the last: the close button
        // or the handle, outside every page.
        await _shiftTab(tester);
        expect(_focusIn(find.byType(StratumBackButton)), isFalse);
        expect(_focusIn(find.byKey(_pageTopStopKey)), isFalse);
        expect(_focusIn(find.byKey(_pageBodyStopKey)), isFalse);
        final labels = builtInLabelsOf(
          tester.element(find.byType(StratumBackButton)),
        );
        final dismissLabel = type == ModalLayoutType.modal
            ? labels.closeButtonLabel
            : labels.dismissLabel;
        expect(
          _focusIn(
            find.byWidgetPredicate(
              (w) => w is ContainerLayout && w.semantics?.label == dismissLabel,
            ),
          ),
          isTrue,
        );

        await _tab(tester);
        expect(_focusIn(find.byType(StratumBackButton)), isTrue);
        await _tab(tester);
        expect(_focusIn(find.byKey(_pageTopStopKey)), isTrue);
        await _tab(tester);
        expect(_focusIn(find.byKey(_pageBodyStopKey)), isTrue);
        await _tab(tester);
        expect(_focusIn(find.byType(StratumBackButton)), isFalse);
        expect(_focusIn(find.byKey(_pageBodyStopKey)), isFalse);
      });
    }

    testWidgets('keyboard and focus: a pushed page takes focus on the stop the '
        'Tab order reaches first, not the first in the tree', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      await rig.push(
        tester,
        page: const ModalPage(
          title: _title,
          top: _Stop(stopKey: _pageTopStopKey),
          body: FocusTraversalOrder(
            order: NumericFocusOrder(0),
            child: _Stop(stopKey: _pageBodyStopKey),
          ),
        ),
      );
      expect(_focusIn(find.byKey(_pageBodyStopKey)), isTrue);
    });

    testWidgets('keyboard and focus: a pop returns focus to the button that '
        'pushed the page', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      await rig.push(tester);
      expect(_focusIn(find.byKey(_pusherKey)), isFalse);

      await tester.tap(find.byType(StratumBackButton));
      await tester.pumpAndSettle();
      expect(_focusIn(find.byKey(_pusherKey)), isTrue);
    });

    testWidgets('keyboard and focus: a pop with the pushing button gone '
        'focuses the first stop of the page below', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      await rig.push(tester);
      rig.showPusher.value = false;
      await tester.pumpAndSettle();

      await tester.tap(find.byType(StratumBackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(_pusherKey), findsNothing);
      expect(_focusIn(find.byKey(_firstStopKey)), isTrue);
    });

    testWidgets('keyboard and focus: a page whose own body takes focus keeps '
        'it', (tester) async {
      final rig = _Rig();
      await rig.pump(tester);
      // No focused stop before the push, so the body's autofocus applies.
      await rig.push(
        tester,
        fromPusher: false,
        page: const ModalPage(
          title: _title,
          top: _Stop(stopKey: _pageTopStopKey),
          body: Focus(
            key: _pageBodyStopKey,
            autofocus: true,
            child: SizedBox(width: 60, height: 20),
          ),
        ),
      );
      expect(_focusIn(find.byKey(_pageBodyStopKey)), isTrue);
    });

    testWidgets('text scale: twice the text size keeps a long title on one '
        'line with an ellipsis, and a larger scale grows the header', (
      tester,
    ) async {
      final rig = _Rig();
      Widget scaled(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: rig.host(),
      );
      addTearDown(rig.pusher.dispose);
      addTearDown(rig.showPusher.dispose);
      await tester.pumpWidget(scaled(1));
      await rig.push(tester, page: _page(title: _longTitle));
      final header = find.byType(ModalPageHeader);
      final normal = tester.getSize(header).height;

      await tester.pumpWidget(scaled(2));
      await tester.pumpAndSettle();
      final title = tester.renderObject<RenderParagraph>(find.text(_longTitle));
      expect(title.didExceedMaxLines, isTrue);
      expect(tester.getSize(header).height, greaterThanOrEqualTo(normal));
      expect(tester.takeException(), isNull);

      // The 64 px floor still holds the one line at twice the size; a
      // larger scale pushes the line past it and the header follows.
      await tester.pumpWidget(scaled(4));
      await tester.pumpAndSettle();
      expect(tester.getSize(header).height, greaterThan(normal));
      expect(tester.takeException(), isNull);
    });

    testWidgets('target size: the Back button hit area meets the platform '
        'minimum', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.pump(tester);
      await rig.push(tester);
      final size = tester.getSize(find.byType(StratumBackButton));
      final minimum = TapTargetSize.currentMinimum;
      expect(size.width, greaterThanOrEqualTo(minimum.width));
      expect(size.height, greaterThanOrEqualTo(minimum.height));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast and labels: the header text contrast and the labeled '
        'Back button pass', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.pump(tester, theme: defaultThemeSet.light);
      await rig.push(tester);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('contrast in every theme: the header text contrast passes in '
        'the default light and dark themes', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [defaultThemeSet.light, defaultThemeSet.dark].nonNulls;
      for (final theme in themes) {
        final rig = _Rig();
        await rig.pump(
          tester,
          theme: theme,
          wrap: (host) => ColoredBox(
            color: theme.color.background.defaults.normal,
            child: host,
          ),
        );
        await rig.push(tester);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.pumpWidget(const SizedBox.shrink());
      }
      handle.dispose();
    });
  });
}
