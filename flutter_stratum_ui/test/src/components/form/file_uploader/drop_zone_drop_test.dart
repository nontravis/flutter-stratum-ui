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
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/file_drop/fake_file_drop_adapter.dart';

const _label = 'Drop files here';
const _dragLabel = 'Drop now';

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
    FutureOr<void> Function(List<XFile>)? onFilesDropped,
  }) => StratumDropZone(
    label: _label,
    dragLabel: _dragLabel,
    primary: primary,
    style: style,
    size: size,
    disabled: disabled,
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

  Finder dragLabels() => find.text(_dragLabel);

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
    expect(find.text(_label), findsOneWidget);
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

  testWidgets('scope primary: a drag over the scope shows the primary zone '
      'dragged and a drop gives it every file', (tester) async {
    await tester.pumpWidget(page());
    final files = someFiles();

    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    expect(dragLabels(), findsOneWidget);
    expect(
      tester.getTopLeft(dragLabels()).dy,
      lessThan(tester.getTopLeft(find.text(_label)).dy),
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
      greaterThan(tester.getTopLeft(find.text(_label)).dy),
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
      'height and its dashes to the dragged look over the fast duration', (
    tester,
  ) async {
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

    expect(height(), isNot(idleHeight));
    expect(middleHeight, isNot(idleHeight));
    expect(middleHeight, isNot(height()));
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
}
