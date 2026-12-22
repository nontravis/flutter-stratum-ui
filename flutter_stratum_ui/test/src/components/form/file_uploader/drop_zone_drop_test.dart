import 'dart:async';

import 'package:cross_file_io/cross_file_io.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/drop_zone/stratum_drop_zone_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/form/file_uploader/drop_zone.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/file_drop/fake_file_drop_adapter.dart';

const _label = 'Drop files here';
const _dragLabel = 'Drop now';

/// [finder]'s matches that no hidden `Visibility` wraps: a zone lays out its
/// resting and its drag content in one stack and hides the other, so a plain
/// finder meets both.
Finder _shown(Finder finder) => _ShownFinder(finder);

Finder _text(String text) => _shown(find.text(text));

class _ShownFinder extends ChainedFinder {
  new(super.parent);

  @override
  String get description => 'the matches outside a hidden Visibility';

  @override
  Iterable<Element> filter(Iterable<Element> parentCandidates) =>
      parentCandidates.where(_isShown);

  static bool _isShown(Element element) {
    var isShown = true;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Visibility && !widget.visible) isShown = false;
      return isShown;
    });
    return isShown;
  }
}

void main() {
  late FakeFileDropAdapter adapter;
  late List<XFile> primaryFiles;
  late List<XFile> secondaryFiles;

  setUp(() {
    CrossFileIO.registerWith();
    adapter = FakeFileDropAdapter();
    primaryFiles = [];
    secondaryFiles = [];
  });

  Widget zone({
    bool primary = false,
    bool disabled = false,
    StratumDropZoneStyle style = StratumDropZoneStyle.outline,
    WidgetSize size = WidgetSize.large,
    String? helperText,
    FutureOr<void> Function(List<XFile>)? onFilesDropped,
  }) => StratumDropZone(
    label: _label,
    dragLabel: _dragLabel,
    helperText: helperText,
    primary: primary,
    style: style,
    size: size,
    disabled: disabled,
    onPressed: onFilesDropped == null ? null : () {},
    onFilesDropped: onFilesDropped,
  );

  Widget host(Widget child) =>
      themedHost(FileDropAdapterScope(adapter: adapter, child: child));

  // The scope's own wrapper mounts first, then the primary zone, then the
  // secondary one, so the secondary zone is the fake's target 2.
  const secondaryTarget = 2;

  Widget page() => host(
    FileDropScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 300,
            child: zone(primary: true, onFilesDropped: primaryFiles.addAll),
          ),
          SizedBox(
            width: 300,
            child: zone(onFilesDropped: secondaryFiles.addAll),
          ),
        ],
      ),
    ),
  );

  /// Records each `announce` message of the accessibility channel, with the
  /// screen reader counted as one that takes announcements.
  List<String> recordAnnouncements(WidgetTester tester) {
    final announced = <String>[];
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
        message,
      ) async {
        final map = message! as Map;
        if (map['type'] == 'announce') {
          announced.add((map['data'] as Map)['message'] as String);
        }
        return null;
      });
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<Object?>(
        SystemChannels.accessibility,
        null,
      ),
    );
    return announced;
  }

  Finder dragLabels() => _text(_dragLabel);

  List<XFile> someFiles() => [
    XFile.fileSystem(path: '/tmp/a.txt'),
    XFile.fileSystem(path: '/tmp/b.txt'),
  ];

  testWidgets('standalone: a drop over the zone calls onFilesDropped with '
      'every file and ends the dragged look', (tester) async {
    final dropped = <List<XFile>>[];
    await tester.pumpWidget(host(zone(onFilesDropped: dropped.add)));
    final files = someFiles();

    adapter.enter(0);
    await tester.pump();
    expect(dragLabels(), findsOneWidget);

    adapter.drop(0, files);
    await tester.pump();
    expect(dropped.single, orderedEquals(files));
    expect(dragLabels(), findsNothing);
    expect(_text(_label), findsOneWidget);
  });

  testWidgets('standalone: a drag over the zone shows the file icon in place '
      'of the arrow icon and a drop restores it', (tester) async {
    Finder icon(IconData data) => _shown(find.byIcon(data));
    await tester.pumpWidget(host(zone(onFilesDropped: (files) {})));
    expect(icon(PhosphorIconsRegular.arrowCircleUp), findsOneWidget);
    expect(icon(PhosphorIconsRegular.fileArrowUp), findsNothing);

    adapter.enter(0);
    await tester.pump();
    expect(icon(PhosphorIconsRegular.fileArrowUp), findsOneWidget);
    expect(icon(PhosphorIconsRegular.arrowCircleUp), findsNothing);

    adapter.drop(0, someFiles());
    await tester.pump();
    expect(icon(PhosphorIconsRegular.arrowCircleUp), findsOneWidget);
    expect(icon(PhosphorIconsRegular.fileArrowUp), findsNothing);
  });

  testWidgets('standalone: a zone given no onFilesDropped takes no drag and '
      'announces nothing for a drop', (tester) async {
    final announced = recordAnnouncements(tester);
    await tester.pumpWidget(host(zone()));

    adapter.enter(0);
    await tester.pump();
    expect(dragLabels(), findsNothing);

    await adapter.registrations.single.onDrop(someFiles());
    await tester.idle();
    expect(announced, isEmpty);
  });

  test('a release build takes a drop only on a zone with both a drop and a '
      'tap callback', () {
    expect(
      StratumDropZone.takesDrops(hasDropCallback: true, hasTapCallback: true),
      isTrue,
    );
    expect(
      StratumDropZone.takesDrops(hasDropCallback: true, hasTapCallback: false),
      isFalse,
    );
    expect(
      StratumDropZone.takesDrops(hasDropCallback: false, hasTapCallback: true),
      isFalse,
    );
  });

  testWidgets('scope primary: a drag over the scope shows the primary zone '
      'dragged and a drop gives it every file', (tester) async {
    await tester.pumpWidget(page());
    final files = someFiles();

    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    expect(dragLabels(), findsOneWidget);
    expect(
      tester.getTopLeft(dragLabels()).dy,
      lessThan(tester.getTopLeft(_text(_label)).dy),
    );

    adapter.drop(adapter.scopeTarget, files);
    await tester.pump();
    expect(primaryFiles, orderedEquals(files));
    expect(secondaryFiles, isEmpty);
  });

  testWidgets('scope secondary: a drag over the secondary zone shows only it '
      'dragged and a drop gives it every file', (tester) async {
    await tester.pumpWidget(page());
    final files = someFiles();

    adapter
      ..enter(adapter.scopeTarget)
      ..leave(adapter.scopeTarget)
      ..enter(secondaryTarget);
    await tester.pump();
    expect(dragLabels(), findsOneWidget);
    expect(
      tester.getTopLeft(dragLabels()).dy,
      greaterThan(tester.getTopLeft(_text(_label)).dy),
    );

    adapter.drop(secondaryTarget, files);
    await tester.pump();
    expect(secondaryFiles, orderedEquals(files));
    expect(primaryFiles, isEmpty);
  });

  for (final (language, count, text) in [
    ('en', 2, '2 files added'),
    ('en', 1, '1 file added'),
    ('th', 2, 'เพิ่มแล้ว 2 ไฟล์'),
  ]) {
    testWidgets('announcement: a drop of $count under $language hands the '
        'screen reader one "$text"', (tester) async {
      final announced = recordAnnouncements(tester);
      await tester.pumpWidget(
        host(
          Localizations(
            locale: Locale(language),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: zone(onFilesDropped: (files) {}),
          ),
        ),
      );

      adapter.drop(0, someFiles().take(count).toList());
      await tester.pump();
      await tester.idle();

      expect(announced, [text]);
    });
  }

  testWidgets('announcement: a drop of no file announces nothing', (
    tester,
  ) async {
    final announced = recordAnnouncements(tester);
    await tester.pumpWidget(host(zone(onFilesDropped: (files) {})));

    adapter.drop(0, <XFile>[]);
    await tester.idle();

    expect(announced, isEmpty);
  });

  testWidgets('announcement: the zone announces once the future of '
      'onFilesDropped completes, and a disabled zone announces nothing', (
    tester,
  ) async {
    final announced = recordAnnouncements(tester);
    final reading = Completer<void>();
    await tester.pumpWidget(
      host(zone(onFilesDropped: (files) => reading.future)),
    );

    adapter.drop(0, someFiles());
    await tester.idle();
    expect(announced, isEmpty);

    reading.complete();
    await tester.idle();
    expect(announced, hasLength(1));

    await tester.pumpWidget(
      host(zone(disabled: true, onFilesDropped: (files) {})),
    );
    adapter.drop(0, someFiles());
    await tester.idle();
    expect(announced, hasLength(1));
  });

  testWidgets('disabled: a disabled zone shows no dragged look and takes no '
      'drop', (tester) async {
    final dropped = <List<XFile>>[];
    await tester.pumpWidget(
      host(zone(disabled: true, onFilesDropped: dropped.add)),
    );

    adapter
      ..enter(0)
      ..drop(0, someFiles());
    await tester.pump();

    expect(dragLabels(), findsNothing);
    expect(dropped, isEmpty);
  });

  // The outline zone keeps its idle fill while dragged; its border changes.
  testWidgets('live drag motion: a drag over a shaded zone fades its fill to '
      'the dragged look over the fast duration', (tester) async {
    await tester.pumpWidget(
      host(
        zone(style: StratumDropZoneStyle.shaded, onFilesDropped: (files) {}),
      ),
    );
    Color? fill() => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(StratumDropZone),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<StyleDecoration>()
        .last
        .color;
    final idle = fill()!;
    final fast = StratumTheme.of(tester.element(find.byType(StratumDropZone)))
        .animation
        .fast
        .duration!;

    adapter.enter(0);
    await tester.pump();
    await tester.pump(fast * 0.5);
    final middle = fill()!;
    await tester.pump(fast);
    final dragged = fill()!;

    expect(dragged, isNot(isSameColorAs(idle)));
    expect(middle, isNot(isSameColorAs(idle)));
    expect(middle, isNot(isSameColorAs(dragged)));
  });

  testWidgets('live drag motion: a drag over a small outline zone fades its '
      'dashes to the dragged look over the fast duration and keeps its '
      'height', (tester) async {
    await tester.pumpWidget(
      host(zone(size: WidgetSize.small, onFilesDropped: (files) {})),
    );
    double height() => tester.getSize(find.byType(StratumDropZone)).height;
    double dashAlpha() =>
        (tester.widget<DottedBorder>(find.byType(DottedBorder)).options
                as RoundedRectDottedBorderOptions)
            .color
            .a;
    final idleHeight = height();
    final idleAlpha = dashAlpha();
    final fast = StratumTheme.of(tester.element(find.byType(StratumDropZone)))
        .animation
        .fast
        .duration!;

    adapter.enter(0);
    await tester.pump();
    await tester.pump(fast * 0.5);
    final middleHeight = height();
    final middleAlpha = dashAlpha();
    await tester.pump(fast);

    expect(middleHeight, idleHeight);
    expect(height(), idleHeight);
    expect(middleAlpha, lessThan(idleAlpha));
    expect(middleAlpha, greaterThan(dashAlpha()));
  });

  testWidgets('live drag motion: the box fades on the fast duration and the '
      'sine ease while dragged', (tester) async {
    await tester.pumpWidget(host(zone(onFilesDropped: (files) {})));

    adapter.enter(0);
    await tester.pump();

    final box = tester.widget<ContainerLayout>(
      find
          .descendant(
            of: find.byType(StratumDropZone),
            matching: find.byType(ContainerLayout),
          )
          .last,
    );
    expect(box.style!.animationStyle!.curve, Curves.easeInOutSine);
  });

  testWidgets('edge drag: a large zone holds the drag while the '
      'pointer rests near the bottom edge of its resting box', (tester) async {
    await tester.pumpWidget(
      host(zone(helperText: 'PNG, up to 5 MB', onFilesDropped: (files) {})),
    );
    final zoneFinder = find.byType(StratumDropZone);
    final resting = tester.getRect(zoneFinder);
    final point = resting.bottomCenter - const Offset(0, 3);
    final fast = StratumTheme.of(tester.element(zoneFinder))
        .animation
        .fast
        .duration!;

    // The operating system bridge reports a leave as soon as the pointer
    // is outside the zone's current box, and an enter when it is back.
    var isOver = false;
    var leaves = 0;
    for (var i = 0; i < 6; i++) {
      final isInside = tester.getRect(zoneFinder).contains(point);
      if (isInside && !isOver) {
        adapter.enter(0, position: point);
      } else if (isInside) {
        adapter.move(0, position: point);
      } else if (isOver) {
        adapter.leave(0);
        leaves++;
      }
      isOver = isInside;
      await tester.pump();
      await tester.pump(fast);
    }

    expect(leaves, 0);
    expect(tester.getRect(zoneFinder), resting);
    // A dragged outline zone draws its border solid, so its dashes are
    // see-through.
    final dashes =
        tester.widget<DottedBorder>(find.byType(DottedBorder)).options
            as RoundedRectDottedBorderOptions;
    expect(dashes.color.a, 0);
  });
}
