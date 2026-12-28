import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
// The read counter and the picture part are not in the package barrel.
// ignore: implementation_imports
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/pump_until.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// Longer than the wait before a read and the read itself.
const _watch = Duration(seconds: 1);

/// Holds the look of its spot, the way an app's own widget reads it.
class _Probe extends StatelessWidget {
  const _Probe({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 40,
    child: ColoredBox(color: MediaGround.maybeOf(context)!.content),
  );
}

const _top = ValueKey('top');
const _bottom = ValueKey('bottom');

Future<void> _pump(WidgetTester tester, Widget media) async {
  final controller = await StratumThemeController.preload();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => StratumThemeApplication.controlled(
        controller: controller,
        themeMode: ThemeMode.light,
        child: app!,
      ),
      home: Material(
        child: Center(
          child: SizedBox.square(
            dimension: 256,
            child: MediaGround(
              media: media,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Probe(key: _top),
                  _Probe(key: _bottom),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The color a glyph takes at [key]: black in the faint look, white in the
/// strong one, see-through before either.
Color _contentAt(WidgetTester tester, Key key) => tester
    .widget<ColoredBox>(
      find.descendant(of: find.byKey(key), matching: find.byType(ColoredBox)),
    )
    .color;

/// A PNG, white over black.
Future<Uint8List> _halves() async {
  const side = 256.0;
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, side, side / 2),
      Paint()..color = _white,
    )
    ..drawRect(
      const Rect.fromLTWH(0, side / 2, side, side / 2),
      Paint()..color = _black,
    );
  final picture = recorder.endRecording();
  final image = await picture.toImage(side.toInt(), side.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a still picture is read on this engine', (tester) async {
    final bytes = await _halves();
    await _pump(tester, Image.memory(bytes, fit: BoxFit.fill));
    expect(_contentAt(tester, _top).a, 0);

    final isRead = await pumpUntil(
      tester,
      () => _contentAt(tester, _top) == _black,
    );

    expect(isRead, isTrue);
    expect(_contentAt(tester, _bottom), _white);
  });

  testWidgets('a web view is never read', (tester) async {
    await _pump(
      tester,
      const StratumWebView(
        source: StratumWebViewSource.html('<body>still</body>'),
      ),
    );
    final ground = find.byType(MediaGroundPicture);
    // What the page shows before the view comes up can be read.
    final isUp = await pumpUntil(
      tester,
      () =>
          tester
              .renderObject<RenderMediaGroundPicture>(ground)
              .paintSignature() ==
          null,
    );
    expect(isUp, isTrue);
    final link = tester.widget<MediaGroundPicture>(ground).link;
    final readsBefore = link.readCount;

    final clock = Stopwatch()..start();
    await pumpUntil(tester, () => clock.elapsed > _watch);

    expect(link.readCount, readsBefore);
    expect(_contentAt(tester, _top), _white);
    expect(_contentAt(tester, _bottom), _white);
  });
}
