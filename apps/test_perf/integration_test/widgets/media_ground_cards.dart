// ignore_for_file: implementation_imports
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/src/src.dart';

import '../perf/perf_kit.dart';

/// S14-media-ground: a list of cards, each a picture in a [MediaGround] with a
/// close button, a ghost icon button, and a caption in a [MediaPlate].
class MediaGroundCards extends StatelessWidget {
  const new({super.key, required this.kit});

  /// The layouts each card draws with.
  final PerfKit kit;

  static const _count = 200;
  static const _height = 200.0;
  static const _inset = 8.0;

  static const _card = WidgetStyle(
    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  );

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _count,
      itemBuilder: (context, index) =>
          kit.container(style: _card, child: _ground(index)),
    );
  }

  Widget _ground(int index) {
    return MediaGround(
      media: RawImage(
        image: _pictures[index % _pictures.length],
        width: double.infinity,
        height: _height,
        fit: BoxFit.cover,
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: _inset,
            start: _inset,
            child: StratumIconButton(
              icon: PhosphorIconsRegular.heart,
              semanticLabel: 'Like picture $index',
              style: StratumButtonStyle.ghost,
              onPressed: () {},
            ),
          ),
          PositionedDirectional(
            top: _inset,
            end: _inset,
            child: StratumModalCloseButton(
              semanticLabel: 'Close picture $index',
              onPressed: () {},
            ),
          ),
          Positioned(
            bottom: _inset,
            left: 0,
            right: 0,
            child: Center(child: MediaPlate(child: Text('Picture $index'))),
          ),
        ],
      ),
    );
  }
}

/// The side of each square picture, in image pixels.
const _side = 256;

/// Bright, dark, and split pictures, drawn in memory so a card shows its
/// picture from its first frame with no network, asset, or fade. The split one
/// is bright on the left and dark on the right, under a centered caption.
final _pictures = <ui.Image>[
  _draw(left: _bright, right: _bright),
  _draw(left: _dark, right: _dark),
  _draw(left: _bright, right: _dark),
];

const _bright = Color(0xFFF5F5F5);
const _dark = Color(0xFF121212);

ui.Image _draw({required Color left, required Color right}) {
  const half = _side / 2;
  final height = _side.toDouble();
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawRect(Rect.fromLTWH(0, 0, half, height), Paint()..color = left)
    ..drawRect(Rect.fromLTWH(half, 0, half, height), Paint()..color = right);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(_side, _side);
  picture.dispose();
  return image;
}
