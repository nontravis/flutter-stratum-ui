import 'dart:async';

import 'package:cross_file_io/cross_file_io.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_target.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_file_drop_adapter.dart';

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

  // The scope's own wrapper mounts first, then the primary, then the
  // secondary, so the fake's targets are 0, 1 and 2.
  const primary = 1;
  const secondary = 2;

  Widget page({
    bool primaryDisabled = false,
    bool withPrimary = true,
    bool secondaryDisabled = false,
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: FileDropAdapterScope(
      adapter: adapter,
      child: FileDropScope(
        child: Column(
          children: [
            if (withPrimary)
              FileDropTarget(
                primary: true,
                disabled: primaryDisabled,
                onFilesDropped: primaryFiles.addAll,
                builder: (context, dragged) => Text('primary $dragged'),
              ),
            FileDropTarget(
              disabled: secondaryDisabled,
              onFilesDropped: secondaryFiles.addAll,
              builder: (context, dragged) => Text('secondary $dragged'),
            ),
          ],
        ),
      ),
    ),
  );

  FileDropScopeState scopeState(WidgetTester tester) =>
      tester.state<FileDropScopeState>(find.byType(FileDropScope));

  testWidgets('a drag over the scope marks only the primary dragged and a '
      'drop there gives it every file', (tester) async {
    await tester.pumpWidget(page());
    final files = [
      XFile.fileSystem(path: '/tmp/a.txt'),
      XFile.fileSystem(path: '/tmp/b.txt'),
    ];

    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    expect(find.text('primary true'), findsOneWidget);
    expect(find.text('secondary false'), findsOneWidget);

    adapter.drop(adapter.scopeTarget, files);
    await tester.pump();
    expect(primaryFiles, orderedEquals(files));
    expect(secondaryFiles, isEmpty);
  });

  testWidgets('a drag over the primary own area marks it dragged and a drop '
      'there gives it every file', (tester) async {
    await tester.pumpWidget(page());
    final files = [XFile.fileSystem(path: '/tmp/a.txt')];

    adapter.enter(primary);
    await tester.pump();
    expect(find.text('primary true'), findsOneWidget);
    expect(find.text('secondary false'), findsOneWidget);

    adapter.drop(primary, files);
    await tester.pump();
    expect(primaryFiles, orderedEquals(files));
    expect(secondaryFiles, isEmpty);
  });

  testWidgets('a drag carrying no file opens no session on the scope', (
    tester,
  ) async {
    await tester.pumpWidget(page());

    adapter.enter(adapter.scopeTarget, hasFiles: false);
    await tester.pump();

    expect(scopeState(tester).isDragging, isFalse);
    expect(find.text('primary false'), findsOneWidget);
  });

  testWidgets('a disabled target never registers with the scope', (
    tester,
  ) async {
    await tester.pumpWidget(page(primaryDisabled: true));

    expect(scopeState(tester).primaryTarget, isNull);

    await tester.pumpWidget(page());

    expect(scopeState(tester).primaryTarget, isNotNull);
  });

  testWidgets('a target reports its rect in the scope coordinates', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropScope(
            child: Padding(
              padding: const EdgeInsets.only(left: 30, top: 20),
              child: Align(
                alignment: Alignment.topLeft,
                child: FileDropTarget(
                  primary: true,
                  onFilesDropped: primaryFiles.addAll,
                  builder: (context, dragged) =>
                      const SizedBox(width: 50, height: 40),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      scopeState(tester).primaryTarget?.rect,
      const Rect.fromLTWH(30, 20, 50, 40),
    );
  });

  testWidgets('a drag over a secondary marks only that secondary dragged, '
      'keeps the session open, and a drop there gives it every file', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    final files = [XFile.fileSystem(path: '/tmp/a.txt')];

    adapter
      ..enter(adapter.scopeTarget)
      ..leave(adapter.scopeTarget)
      ..enter(secondary);
    await tester.pump();
    expect(find.text('secondary true'), findsOneWidget);
    expect(find.text('primary false'), findsOneWidget);
    expect(scopeState(tester).isDragging, isTrue);

    adapter.drop(secondary, files);
    await tester.pump();
    expect(secondaryFiles, orderedEquals(files));
    expect(primaryFiles, isEmpty);
  });

  testWidgets('a drag that leaves a secondary and moves on the scope marks '
      'the primary dragged again', (tester) async {
    await tester.pumpWidget(page());

    adapter
      ..enter(adapter.scopeTarget)
      ..leave(adapter.scopeTarget)
      ..enter(secondary);
    await tester.pump();
    adapter
      ..leave(secondary)
      ..move(adapter.scopeTarget, position: Offset.zero);
    await tester.pump();

    expect(find.text('primary true'), findsOneWidget);
    expect(find.text('secondary false'), findsOneWidget);
  });

  // The end check runs after a frame, and the dragged looks clear in the next.
  Future<void> expectSessionEnded(WidgetTester tester) async {
    await tester.pump();
    expect(scopeState(tester).isDragging, isFalse);
    expect(find.text('primary false'), findsOneWidget);
    expect(find.text('secondary false'), findsOneWidget);
  }

  testWidgets('a drop ends the session and every dragged look', (tester) async {
    await tester.pumpWidget(page());

    adapter
      ..enter(adapter.scopeTarget)
      ..drop(adapter.scopeTarget, [XFile.fileSystem(path: '/tmp/a.txt')]);
    await tester.pump();

    await expectSessionEnded(tester);

    adapter
      ..enter(secondary)
      ..drop(secondary, [XFile.fileSystem(path: '/tmp/a.txt')]);
    await tester.pump();

    await expectSessionEnded(tester);
  });

  testWidgets('a leave on the scope with no enter in its frame ends the '
      'session', (tester) async {
    await tester.pumpWidget(page());

    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    adapter.leave(adapter.scopeTarget);
    await tester.pump();

    await expectSessionEnded(tester);
  });

  testWidgets('a leave fired only by the secondary ends the session', (
    tester,
  ) async {
    await tester.pumpWidget(page());

    adapter
      ..enter(adapter.scopeTarget)
      ..leave(adapter.scopeTarget)
      ..enter(secondary);
    await tester.pump();
    expect(scopeState(tester).isDragging, isTrue);

    adapter.leave(secondary);
    await tester.pump();

    await expectSessionEnded(tester);
  });

  testWidgets('a leave from the secondary and an enter on the scope in one '
      'frame keeps the session open', (tester) async {
    await tester.pumpWidget(page());

    adapter
      ..enter(adapter.scopeTarget)
      ..leave(adapter.scopeTarget)
      ..enter(secondary);
    await tester.pump();
    adapter
      ..leave(secondary)
      ..enter(adapter.scopeTarget);
    await tester.pump();

    expect(scopeState(tester).isDragging, isTrue);
    expect(find.text('primary true'), findsOneWidget);
  });

  for (final (name, disabled) in [
    ('a scope with no primary', false),
    ('a scope whose only primary is disabled', true),
  ]) {
    testWidgets('$name opens the session on a drag but a drop over no '
        'secondary takes no file', (tester) async {
      await tester.pumpWidget(
        page(withPrimary: disabled, primaryDisabled: disabled),
      );

      adapter.enter(adapter.scopeTarget);
      await tester.pump();
      expect(scopeState(tester).isDragging, isTrue);
      expect(find.text('primary true'), findsNothing);
      expect(find.text('secondary false'), findsOneWidget);

      adapter.drop(adapter.scopeTarget, [XFile.fileSystem(path: '/tmp/a.txt')]);
      await tester.pump();

      expect(primaryFiles, isEmpty);
      expect(secondaryFiles, isEmpty);
    });
  }

  testWidgets('two primary targets fail an assertion that names the scope', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropScope(
            key: const ValueKey('page scope'),
            child: Column(
              children: [
                for (var index = 0; index < 2; index++)
                  FileDropTarget(
                    primary: true,
                    onFilesDropped: primaryFiles.addAll,
                    builder: (context, dragged) => Text('primary $index'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    final error = tester.takeException();

    expect(error, isA<AssertionError>());
    expect(error.toString(), contains('FileDropScope#'));
    expect(error.toString(), contains('page scope'));
  });

  testWidgets('a drag that enters over the primary and leaves the window '
      'ends the session', (tester) async {
    await tester.pumpWidget(page());

    adapter.enter(primary);
    await tester.pump();
    adapter.leave(primary);
    await tester.pump();
    await expectSessionEnded(tester);
  });

  testWidgets('a drag that moves from the primary onto a secondary and leaves '
      'the window ends the session', (tester) async {
    await tester.pumpWidget(page());

    adapter
      ..enter(primary)
      ..leave(primary)
      ..enter(secondary);
    await tester.pump();
    expect(find.text('secondary true'), findsOneWidget);
    adapter.leave(secondary);
    await tester.pump();
    await expectSessionEnded(tester);
  });

  Widget swapPage({required Key primaryKey}) => Directionality(
    textDirection: TextDirection.ltr,
    child: FileDropAdapterScope(
      adapter: adapter,
      child: FileDropScope(
        child: FileDropTarget(
          key: primaryKey,
          primary: true,
          onFilesDropped: primaryFiles.addAll,
          builder: (context, dragged) => const Text('swapped'),
        ),
      ),
    ),
  );

  testWidgets('a primary replaced by another in one frame raises no '
      'assertion', (tester) async {
    await tester.pumpWidget(swapPage(primaryKey: const ValueKey('a')));
    await tester.pumpWidget(swapPage(primaryKey: const ValueKey('b')));

    expect(tester.takeException(), isNull);
    expect(scopeState(tester).primaryTarget, isNotNull);
  });

  testWidgets('a primary replaced by another inside a column raises no '
      'assertion', (tester) async {
    Widget columnPage(Key primaryKey) => Directionality(
      textDirection: TextDirection.ltr,
      child: FileDropAdapterScope(
        adapter: adapter,
        child: FileDropScope(
          child: ColumnLayout(
            children: [
              FileDropTarget(
                key: primaryKey,
                primary: true,
                onFilesDropped: primaryFiles.addAll,
                builder: (context, dragged) => const Text('swapped'),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpWidget(columnPage(const ValueKey('a')));
    await tester.pumpWidget(columnPage(const ValueKey('b')));

    expect(tester.takeException(), isNull);
    expect(scopeState(tester).primaryTarget, isNotNull);
  });

  testWidgets('a target that turns primary while another is primary fails the '
      'assertion', (tester) async {
    Widget twoTargets({required bool secondIsPrimary}) => Directionality(
      textDirection: TextDirection.ltr,
      child: FileDropAdapterScope(
        adapter: adapter,
        child: FileDropScope(
          child: Column(
            children: [
              FileDropTarget(
                primary: true,
                onFilesDropped: primaryFiles.addAll,
                builder: (context, dragged) => const Text('first'),
              ),
              FileDropTarget(
                primary: secondIsPrimary,
                onFilesDropped: secondaryFiles.addAll,
                builder: (context, dragged) => const Text('second'),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpWidget(twoTargets(secondIsPrimary: false));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(twoTargets(secondIsPrimary: true));

    expect(tester.takeException(), isA<AssertionError>());
  });

  testWidgets('a page drop hands the bridge the primary future and ends the '
      'session before it completes', (tester) async {
    final reading = Completer<void>();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropScope(
            child: FileDropTarget(
              builder: (context, dragged) => Text('primary $dragged'),
              primary: true,
              onFilesDropped: (files) => reading.future,
            ),
          ),
        ),
      ),
    );
    adapter.enter(adapter.scopeTarget);
    await tester.pump();

    final handedBack = adapter.drop(adapter.scopeTarget, [
      XFile.fileSystem(path: '/tmp/a.txt'),
    ]);
    var isReleased = false;
    unawaited(Future.value(handedBack).then((_) => isReleased = true));
    await tester.pump();
    expect(scopeState(tester).isDragging, isFalse);
    expect(find.text('primary false'), findsOneWidget);
    expect(isReleased, isFalse);

    reading.complete();
    await tester.idle();
    expect(isReleased, isTrue);
  });

  testWidgets('a target with no onFilesDropped never registers with the '
      'scope', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropScope(
            child: FileDropTarget(
              builder: (context, dragged) => Text('primary $dragged'),
              primary: true,
            ),
          ),
        ),
      ),
    );

    expect(scopeState(tester).primaryTarget, isNull);
    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    expect(find.text('primary false'), findsOneWidget);
  });

  testWidgets('a primary on a hidden tab cuts no hole in the dim and takes no '
      'drop, and the shown tab primary takes it', (tester) async {
    final hiddenFiles = <XFile>[];
    Widget tabs(int index) => Directionality(
      textDirection: TextDirection.ltr,
      child: FileDropAdapterScope(
        adapter: adapter,
        child: FileDropScope(
          child: IndexedStack(
            index: index,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: FileDropTarget(
                  builder: (context, dragged) =>
                      const SizedBox(width: 100, height: 50),
                  primary: true,
                  onFilesDropped: primaryFiles.addAll,
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: FileDropTarget(
                  builder: (context, dragged) =>
                      const SizedBox(width: 100, height: 50),
                  primary: true,
                  onFilesDropped: hiddenFiles.addAll,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(tabs(0));
    await tester.pump();
    expect(tester.takeException(), isNull);

    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    expect(scopeState(tester).targetShapes.map((shape) => shape.outerRect), [
      const Rect.fromLTWH(0, 0, 100, 50),
    ]);
    adapter.drop(adapter.scopeTarget, [XFile.fileSystem(path: '/tmp/a.txt')]);
    await tester.pump();
    expect(primaryFiles, hasLength(1));
    expect(hiddenFiles, isEmpty);

    await tester.pumpWidget(tabs(1));
    await tester.pump();
    adapter.drop(adapter.scopeTarget, [XFile.fileSystem(path: '/tmp/b.txt')]);
    expect(primaryFiles, hasLength(1));
    expect(hiddenFiles, hasLength(1));
  });

  testWidgets('a primary on a route under another route leaves the scope', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropScope(
            child: Navigator(
              key: navigator,
              onGenerateRoute: (settings) => PageRouteBuilder<void>(
                pageBuilder: (context, _, _) => FileDropTarget(
                  builder: (context, dragged) => Text('primary $dragged'),
                  primary: true,
                  onFilesDropped: primaryFiles.addAll,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(scopeState(tester).primaryTarget, isNotNull);

    navigator.currentState!.push(
      PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => const Text('next page'),
      ),
    );
    await tester.pumpAndSettle();

    expect(scopeState(tester).primaryTarget, isNull);
    expect(scopeState(tester).targetShapes, isEmpty);
  });

  testWidgets('a hovered secondary disabled mid-drag hands the drag to the '
      'page, so the session stays and the primary shows dragged', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    adapter
      ..enter(adapter.scopeTarget)
      ..leave(adapter.scopeTarget)
      ..enter(secondary);
    await tester.pump();
    expect(find.text('secondary true'), findsOneWidget);

    await tester.pumpWidget(page(secondaryDisabled: true));
    await tester.pump();
    await tester.pump();

    expect(scopeState(tester).isDragging, isTrue);
    expect(find.text('primary true'), findsOneWidget);
    expect(find.text('secondary false'), findsOneWidget);
  });

  testWidgets('primary moved to another target mid-drag moves the dragged '
      'look with it', (tester) async {
    Widget twoTargets({required bool firstIsPrimary}) => Directionality(
      textDirection: TextDirection.ltr,
      child: FileDropAdapterScope(
        adapter: adapter,
        child: FileDropScope(
          child: Column(
            children: [
              FileDropTarget(
                builder: (context, dragged) => Text('first $dragged'),
                primary: firstIsPrimary,
                onFilesDropped: primaryFiles.addAll,
              ),
              FileDropTarget(
                builder: (context, dragged) => Text('second $dragged'),
                primary: !firstIsPrimary,
                onFilesDropped: secondaryFiles.addAll,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(twoTargets(firstIsPrimary: true));
    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    expect(find.text('first true'), findsOneWidget);

    await tester.pumpWidget(twoTargets(firstIsPrimary: false));
    await tester.pump();

    expect(find.text('first false'), findsOneWidget);
    expect(find.text('second true'), findsOneWidget);
  });

  test('the resolver picks the last registered primary, as a release build '
      'does', () {
    const first = _FakeHandle(name: 'first', primary: true);
    const second = _FakeHandle(name: 'second', primary: true);
    const notPrimary = _FakeHandle(name: 'other', primary: false);

    expect(
      FileDropScopeState.resolvePrimary([first, second, notPrimary]),
      same(second),
    );
    expect(FileDropScopeState.resolvePrimary([notPrimary]), isNull);
  });
}

class _FakeHandle implements FileDropTargetHandle {
  const new({required this.name, required this.primary});

  final String name;

  @override
  final bool primary;

  @override
  BorderRadius get borderRadius => BorderRadius.zero;

  @override
  Rect? get rect => null;

  @override
  void setDragged(bool dragged) {}

  @override
  FutureOr<void> deliver(List<XFile> files) {}
}
