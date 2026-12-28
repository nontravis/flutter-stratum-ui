import 'dart:typed_data';
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const _triggerKey = Key('trigger');
const _afterKey = Key('after');
const _name = 'Share';
const _title = 'Share a view';
const _description = 'Send a read-only link.';
const _pictureName = 'Sunset';
const _fileName = 'notes.mp3';
const _away = Offset(700, 500);
const _viewerCenter = Offset(400, 300);
const _longWait = Duration(seconds: 5);

Finder get _trigger => find.byKey(_triggerKey);

Finder get _preview => find.byType(StratumMediaPreview);

Finder get _viewer => find.byType(MediaViewer);

PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
    PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    );

StratumMediaPreview _picturePreview(
  ImageProvider picture, {
  bool opensViewer = true,
  bool loading = false,
  VoidCallback? onPressed,
}) => StratumMediaPreview(
  item: MediaViewerItem.image(picture, tag: _pictureName),
  semanticLabel: _pictureName,
  opensViewer: opensViewer,
  loading: loading,
  onPressed: onPressed,
);

StratumMediaPreview _filePreview({
  String name = _fileName,
  String? fileName,
  VoidCallback? onRemove,
}) => StratumMediaPreview(
  item: MediaViewerItem.file(MediaViewerFile.bytes(Uint8List(1), name: name)),
  fileName: fileName,
  onRemove: onRemove,
);

Widget _themed(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  child: child,
);

/// A bubble on its own in a light app.
Future<void> _pumpBubble(WidgetTester tester, StratumMediaPreview preview) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: _themed(Center(child: StratumRichTooltip(image: preview))),
      ),
    );

/// The container above one more Tab stop, in an 800 x 600 app; [nested] puts
/// it inside a second navigator.
Future<void> _pumpHost(
  WidgetTester tester, {
  required StratumOverlayController controller,
  StratumMediaPreview? preview,
  String? primaryActionLabel,
  bool nested = false,
}) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final page = Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StratumRichTooltipContainer(
          triggerLabel: _name,
          controller: controller,
          side: .bottom,
          tooltip: StratumRichTooltip(
            title: _title,
            description: _description,
            image: preview,
            primaryActionLabel: primaryActionLabel,
            onPrimaryPressed: () {},
          ),
          child: StratumInkWell(
            key: _triggerKey,
            onTap: () {},
            child: const SizedBox.square(dimension: 48),
          ),
        ),
        StratumInkWell(
          key: _afterKey,
          onTap: () {},
          child: const SizedBox.square(dimension: 48),
        ),
      ],
    ),
  );
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => _route<T>(settings, builder),
      home: _themed(
        nested
            ? Navigator(
                onGenerateRoute: (settings) =>
                    _route<void>(settings, (_) => page),
              )
            : page,
      ),
    ),
  );
  await tester.pump();
}

/// Runs the open and close motions; `pumpAndSettle` never ends over the
/// loading look.
Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 6; frame++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await _settle(tester);
}

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await _settle(tester);
}

Future<void> _touchOpen(WidgetTester tester) async {
  await tester.longPress(_trigger);
  await _settle(tester);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Rests a mouse on the trigger until the bubble opens, then clicks the
/// preview.
Future<void> _mousePressPreview(WidgetTester tester) async {
  final mouse = await _mouse(tester);
  await mouse.moveTo(tester.getCenter(_trigger));
  await tester.pump(tooltipHoverDelay);
  await _settle(tester);
  final preview = tester.getCenter(_preview);
  await mouse.moveTo(preview);
  await mouse.down(preview);
  await mouse.up();
  await _settle(tester);
}

bool _hasFocusIn(Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final element = target.evaluate().single;
  var found = identical(focused, element);
  focused.visitAncestorElements((ancestor) {
    found = found || identical(ancestor, element);
    return !found;
  });
  return found;
}

SemanticsData _data(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

Future<ImageProvider> _ready(WidgetTester tester) async =>
    ReadyPicture(await pictureOf(tester));

void main() {
  late StratumOverlayController controller;

  setUp(() {
    controller = StratumOverlayController();
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      controller.dispose();
    });
  });

  final states = <String, Future<StratumMediaPreview> Function(WidgetTester)>{
    'ready': (tester) async => _picturePreview(await _ready(tester)),
    'loading': (tester) async =>
        _picturePreview(await _ready(tester), loading: true),
    'failed': (_) async => _picturePreview(const BrokenPicture()),
  };
  for (final MapEntry(key: state, value: build) in states.entries) {
    testWidgets('keyboard and focus: Tab moves into a $state preview, and '
        'Escape returns to the trigger', (tester) async {
      await _pumpHost(
        tester,
        controller: controller,
        preview: await build(tester),
      );

      await _tab(tester);
      expect(controller.isOpen, isTrue);
      await _tab(tester);
      expect(_hasFocusIn(_preview), isTrue);
      expect(controller.isOpen, isTrue);

      await _escape(tester);
      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });
  }

  testWidgets('a touch opens a tooltip with a preview and no timeout closes '
      'it', (tester) async {
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester)),
    );

    await _touchOpen(tester);
    await tester.pump(_longWait);
    await _settle(tester);

    expect(controller.isOpen, isTrue);
  });

  testWidgets('screen reader: the bubble reads as a region that holds the '
      'button', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester)),
    );

    controller.open();
    await _settle(tester);

    final region = tester.getSemantics(find.bySemanticsLabel(_title));
    expect(region.getSemanticsData().role, SemanticsRole.region);
    final button = tester.getSemantics(
      find.bySemanticsLabel('Open picture, $_pictureName'),
    );
    expect(button.getSemanticsData().flagsCollection.isButton, isTrue);
    var parent = button.parent;
    while (parent != null && parent != region) {
      parent = parent.parent;
    }
    expect(parent, region);
    expect(_data(tester, _trigger).flagsCollection.isExpanded, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('a preview that does not open leaves the tooltip a plain '
      'hint', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester), opensViewer: false),
    );
    expect(_data(tester, _trigger).flagsCollection.isExpanded, Tristate.none);
    expect(_data(tester, _trigger).tooltip, '$_title\n$_description');

    await _tab(tester);
    await _tab(tester);
    expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    expect(controller.isOpen, isFalse);

    await _touchOpen(tester);
    expect(controller.isOpen, isTrue);
    await tester.pump(tooltipTouchHold);
    await _settle(tester);
    expect(controller.isOpen, isFalse);
    semantics.dispose();
  });

  for (final hasOnPressed in [false, true]) {
    testWidgets('a press on the preview leaves the tooltip open'
        '${hasOnPressed ? ', with onPressed too' : ''}', (tester) async {
      var presses = 0;
      await _pumpHost(
        tester,
        controller: controller,
        preview: _picturePreview(
          await _ready(tester),
          onPressed: hasOnPressed ? () => presses++ : null,
        ),
      );
      await _touchOpen(tester);

      await tester.tap(_preview);
      await _settle(tester);

      expect(controller.isOpen, isTrue);
      expect(presses, hasOnPressed ? 1 : 0);
      expect(_viewer, hasOnPressed ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('a mouse press opens the viewer over the tooltip, and its close '
      'returns to it', (tester) async {
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester)),
    );

    await _mousePressPreview(tester);
    expect(_viewer, findsOneWidget);
    expect(controller.isOpen, isTrue);

    await _escape(tester);
    expect(_viewer, findsNothing);
    expect(controller.isOpen, isTrue);
    expect(_preview, findsOneWidget);
  });

  testWidgets('Escape closes the viewer, then the tooltip', (tester) async {
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester)),
    );
    await _tab(tester);
    await _tab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _settle(tester);
    expect(_viewer, findsOneWidget);

    await _escape(tester);
    expect(_viewer, findsNothing);
    expect(controller.isOpen, isTrue);

    await _escape(tester);
    expect(controller.isOpen, isFalse);
  });

  testWidgets('the tooltip of a nested navigator survives a press in the '
      'viewer', (tester) async {
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester)),
      nested: true,
    );
    await _touchOpen(tester);
    await tester.tap(_preview);
    await _settle(tester);

    await tester.tapAt(_viewerCenter);
    await _settle(tester);
    expect(controller.isOpen, isTrue);

    await _escape(tester);
    expect(_viewer, findsNothing);
    expect(controller.isOpen, isTrue);
  });

  testWidgets('the preview flies from the bubble and back into it', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester)),
    );
    await _touchOpen(tester);

    await tester.tap(_preview);
    await tester.pump();
    await tester.pump();
    expect(find.byType(SharedElementFlightView), findsOneWidget);
    await _settle(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump();
    expect(find.byType(SharedElementFlightView), findsOneWidget);
    await _settle(tester);
    expect(find.byType(SharedElementFlightView), findsNothing);
    expect(_preview, findsOneWidget);
  });

  testWidgets('a rich tooltip with an action and no preview closes when a '
      'route covers it', (tester) async {
    await _pumpHost(
      tester,
      controller: controller,
      primaryActionLabel: 'Copy link',
    );
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(_trigger));
    await tester.pump(tooltipHoverDelay);
    await _settle(tester);
    expect(controller.isOpen, isTrue);

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          _route<void>(
            const RouteSettings(),
            (_) => const ColoredBox(color: Color(0xFF808080)),
          ),
        );
    await _settle(tester);

    expect(controller.isOpen, isFalse);
  });

  final extras = <String, StratumMediaPreview>{
    'a file name': _filePreview(fileName: _fileName),
    'a remove button': _filePreview(onRemove: () {}),
  };
  for (final MapEntry(key: part, value: preview) in extras.entries) {
    testWidgets('a preview with $part asserts in a tooltip', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: _themed(Center(child: StratumRichTooltip(image: preview))),
        ),
      );

      expect(tester.takeException(), isAssertionError);
    });
  }

  testWidgets('the bubble puts its preview under the parts scope', (
    tester,
  ) async {
    await _pumpBubble(tester, _filePreview());

    expect(
      find.ancestor(
        of: _preview,
        matching: find.byType(MediaPreviewPartsScope),
      ),
      findsOneWidget,
    );
  });

  testWidgets('in a light app an audio preview takes the dark fill of the '
      'bubble', (tester) async {
    await _pumpBubble(tester, _filePreview());

    final outside = tester.element(find.byType(StratumRichTooltip));
    Color fill(ThemeMode mode) => StratumTheme.of(
      outside,
      themeMode: mode,
    ).color.background.defaults.surfaceLight;
    final drawn = tester.widget<StackLayout>(
      find
          .descendant(
            of: find.byType(MediaPreviewSurface),
            matching: find.byType(StackLayout),
          )
          .first,
    );
    expect(fill(ThemeMode.dark), isNot(fill(ThemeMode.light)));
    expect(drawn.style?.backgroundColor, fill(ThemeMode.dark));
  });

  testWidgets('in a light app the tile of a file mark stays white', (
    tester,
  ) async {
    await _pumpBubble(tester, _filePreview(name: 'report.pdf'));

    final mark = find.byType(FileMark);
    final tile = find.descendant(
      of: mark,
      matching: find.byType(ContainerLayout),
    );
    expect(
      tester.widget<ContainerLayout>(tile.first).style?.backgroundColor,
      StratumTheme.of(tester.element(mark)).transparent.white.p100,
    );
  });

  testWidgets('the viewer opened from the bubble keeps the theme of the app', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      controller: controller,
      preview: _picturePreview(await _ready(tester)),
    );
    await _touchOpen(tester);
    final appBrightness = Theme.of(tester.element(_trigger)).brightness;

    await tester.tap(_preview);
    await _settle(tester);

    final viewer = tester.element(_viewer);
    expect(Theme.of(viewer).brightness, appBrightness);
  });

  testWidgets('below the parts scope a preview draws neither', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: _themed(
          Center(
            child: SizedBox(
              width: 160,
              child: MediaPreviewPartsScope(
                themeMode: ThemeMode.dark,
                child: _filePreview(fileName: _fileName, onRemove: () {}),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text(_fileName), findsNothing);
    expect(find.byType(MediaCloseButton), findsNothing);
  });

  for (final (state, isFailed) in [('ready', false), ('failed', true)]) {
    testWidgets('text scale: twice the text size shows no overflow around a '
        '$state preview', (tester) async {
      final picture = isFailed
          ? const BrokenPicture() as ImageProvider
          : ReadyPicture(await pictureOf(tester));
      Future<Size> bubbleAt(double scale) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: _themed(
                Center(
                  child: StratumRichTooltip(
                    title: _title,
                    description: _description,
                    image: _picturePreview(picture),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        return tester.getSize(find.byType(StratumRichTooltip));
      }

      final normal = await bubbleAt(1);
      final large = await bubbleAt(2);

      expect(tester.takeException(), isNull);
      expect(large.height, greaterThan(normal.height));
      expect(large.width, normal.width);
      final bubble = tester.getRect(find.byType(StratumRichTooltip));
      final preview = tester.getRect(_preview);
      expect(bubble.expandToInclude(preview), bubble);
    });
  }
}
