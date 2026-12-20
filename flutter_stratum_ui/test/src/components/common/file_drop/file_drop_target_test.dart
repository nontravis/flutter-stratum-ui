import 'dart:async';

import 'package:cross_file_io/cross_file_io.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_dim.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_target.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_file_drop_adapter.dart';

void main() {
  late FakeFileDropAdapter adapter;
  late List<List<List<XFile>>> dropped;

  setUp(() {
    CrossFileIO.registerWith();
    adapter = FakeFileDropAdapter();
    dropped = [[], []];
  });

  Widget twoTargets() => Directionality(
    textDirection: TextDirection.ltr,
    child: FileDropAdapterScope(
      adapter: adapter,
      child: Column(
        children: [
          for (var index = 0; index < 2; index++)
            FileDropTarget(
              onFilesDropped: dropped[index].add,
              builder: (context, dragged) => Text('target $index $dragged'),
            ),
        ],
      ),
    ),
  );

  testWidgets('with no scope a drag over one target marks only that target '
      'dragged until it leaves', (tester) async {
    await tester.pumpWidget(twoTargets());
    expect(find.text('target 0 false'), findsOneWidget);
    expect(find.text('target 1 false'), findsOneWidget);

    adapter.enter(0);
    await tester.pump();
    expect(find.text('target 0 true'), findsOneWidget);
    expect(find.text('target 1 false'), findsOneWidget);

    adapter.leave(0);
    await tester.pump();
    expect(find.text('target 0 false'), findsOneWidget);
    expect(find.text('target 1 false'), findsOneWidget);
  });

  testWidgets('with no scope a drop on one target reaches only its callback '
      'and ends the dragged look', (tester) async {
    await tester.pumpWidget(twoTargets());
    final files = <XFile>[];

    adapter
      ..enter(0)
      ..drop(0, files);
    await tester.pump();

    expect(dropped[0], hasLength(1));
    expect(dropped[0].single, files);
    expect(dropped[1], isEmpty);
    expect(find.text('target 0 false'), findsOneWidget);
  });

  testWidgets('a drag carrying no file leaves the target not dragged', (
    tester,
  ) async {
    await tester.pumpWidget(twoTargets());

    adapter.enter(0, hasFiles: false);
    await tester.pump();

    expect(find.text('target 0 false'), findsOneWidget);
  });

  test('filesOf keeps only the files of a mixed drop', () {
    final file = XFile.fileSystem(path: '/tmp/a.txt');
    final items = <DropItem>[
      const DropStringItem(mimeType: 'text/plain', value: 'text'),
      DropDirectoryItem(
        directory: XDirectory.fileSystem(path: '/tmp'),
        name: 'tmp',
      ),
      DropFileItem(file: file, name: 'a.txt'),
    ];

    expect(filesOf(items), [same(file)]);
  });

  testWidgets('a disabled target is wrapped disabled and ignores an enter and '
      'a drop the bridge still delivers', (tester) async {
    final files = <XFile>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropTarget(
            disabled: true,
            onFilesDropped: files.addAll,
            builder: (context, dragged) => Text('disabled $dragged'),
          ),
        ),
      ),
    );
    final registration = adapter.registrations.single;

    registration.onEnter(
      const FileDragInfo(hasFiles: true, globalPosition: Offset.zero),
    );
    await tester.pump();
    await registration.onDrop([XFile.fileSystem(path: '/tmp/a.txt')]);
    await tester.pump();

    expect(registration.enabled, isFalse);
    expect(find.text('disabled false'), findsOneWidget);
    expect(files, isEmpty);
  });

  testWidgets('a drop hands every file in drop order as an unmodifiable list, '
      'before the drop callback returns', (tester) async {
    await tester.pumpWidget(twoTargets());
    final files = [
      XFile.fileSystem(path: '/tmp/report.pdf'),
      XFile.fileSystem(path: '/tmp/no-extension'),
      XFile.fileSystem(path: '/tmp/archive.tar.gz'),
    ];

    adapter
      ..enter(0)
      ..drop(0, files);

    expect(dropped[0], hasLength(1));
    final handed = dropped[0].single;
    expect(handed, orderedEquals(files));
    expect(() => handed.add(files.first), throwsUnsupportedError);
  });

  testWidgets('a drop hands the bridge the future of onFilesDropped, so the '
      'files stay readable until it completes, and ends the dragged look at '
      'once', (tester) async {
    final reading = Completer<void>();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropTarget(
            builder: (context, dragged) => Text('target $dragged'),
            onFilesDropped: (files) => reading.future,
          ),
        ),
      ),
    );
    adapter.enter(0);
    await tester.pump();

    final handedBack = adapter.drop(0, [XFile.fileSystem(path: '/tmp/a.txt')]);
    var isReleased = false;
    unawaited(Future.value(handedBack).then((_) => isReleased = true));
    await tester.pump();
    expect(find.text('target false'), findsOneWidget);
    expect(isReleased, isFalse);

    reading.complete();
    await tester.idle();
    expect(isReleased, isTrue);
  });

  testWidgets('a target with no onFilesDropped is wrapped disabled and never '
      'shows the dragged look', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropTarget(
            builder: (context, dragged) => Text('target $dragged'),
          ),
        ),
      ),
    );
    final registration = adapter.registrations.single;

    registration.onEnter(
      const FileDragInfo(hasFiles: true, globalPosition: Offset.zero),
    );
    await tester.pump();

    expect(registration.enabled, isFalse);
    expect(find.text('target false'), findsOneWidget);
  });

  testWidgets('a target disabled mid-drag shows no dragged look when enabled '
      'again without a new enter', (tester) async {
    Widget target({required bool disabled}) => Directionality(
      textDirection: TextDirection.ltr,
      child: FileDropAdapterScope(
        adapter: adapter,
        child: FileDropTarget(
          disabled: disabled,
          onFilesDropped: (_) {},
          builder: (context, dragged) => Text('target $dragged'),
        ),
      ),
    );
    await tester.pumpWidget(target(disabled: false));
    adapter.enter(0);
    await tester.pump();
    expect(find.text('target true'), findsOneWidget);

    await tester.pumpWidget(target(disabled: true));
    await tester.pumpWidget(target(disabled: false));

    expect(find.text('target false'), findsOneWidget);
  });

  testWidgets('with no scope a drag over a target dims nothing', (
    tester,
  ) async {
    await tester.pumpWidget(twoTargets());

    adapter.enter(0);
    await tester.pump();

    expect(find.byType(FileDropDim), findsNothing);
  });
}
