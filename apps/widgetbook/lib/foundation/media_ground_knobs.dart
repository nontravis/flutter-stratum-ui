import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_plate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `MediaGround` constructor param, the `argsType` of the Media
/// ground page.
class MediaGroundKnobs {
  const MediaGroundKnobs({required this.media, required this.child});

  final RequiredPreset<Widget> media;
  final RequiredPreset<Widget> child;
}

/// The size of every picture, in px; `media` is what sizes a ground.
const groundWidth = 320.0;
const groundHeight = 240.0;

const _oceanPath = 'assets/sample_ocean.png';
const _sunsetPath = 'assets/sample_sunset.png';

/// Washes the ocean photo toward white, and the sunset toward black.
const _brightWash = Color(0xB3FFFFFF);
const _darkWash = Color(0x80000000);

const _checkerSide = 16.0;
const _fadePeriod = Duration(seconds: 1);

const _loadingName = 'loading';
const _failsName = 'fails';

final mediaPresets = <RequiredPreset<Widget>>[
  RequiredPreset('bright photo', (_) => const BrightPhoto()),
  RequiredPreset('dark photo', (_) => const DarkPhoto()),
  RequiredPreset('half and half', (_) => const _HalfAndHalf()),
  RequiredPreset('checkerboard', (_) => const _Checkerboard()),
  RequiredPreset(_loadingName, (_) => const _LoadingPhoto()),
  RequiredPreset(_failsName, (_) => const _FailingPhoto()),
  RequiredPreset('animated', (_) => const _AnimatedPhoto()),
];

final childPresets = <RequiredPreset<Widget>>[
  RequiredPreset('close button', (_) => const _CloseAtTopEnd()),
  RequiredPreset('button row', (_) => const _ButtonRow()),
  RequiredPreset(
    'caption plate',
    (_) => const PlateAtBottom(caption: _captionText),
  ),
  RequiredPreset('plate with button', (_) => const _PlateWithButton()),
  RequiredPreset('card with button', (_) => const _CardWithButton()),
  firstThreePreset,
];

/// The close button, the button row, and the caption plate at once.
final firstThreePreset = RequiredPreset<Widget>(
  'first three',
  (_) => const StackLayout(
    fit: StackFit.expand,
    children: [
      _CloseAtTopEnd(),
      _ButtonRow(),
      PlateAtBottom(caption: _captionText),
    ],
  ),
);

/// A gray line round [ground], its size, where [picture] shows nothing.
///
/// Behind the ground, whose picture part would else be read as this frame.
class GroundFrame extends StatelessWidget {
  const GroundFrame({super.key, required this.picture, required this.ground});

  final RequiredPreset<Widget> picture;
  final Widget ground;

  @override
  Widget build(BuildContext context) {
    final showsNothing = const {
      _loadingName,
      _failsName,
    }.contains(picture.name);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: showsNothing
            ? Border.all(color: context.theme.color.icon.defaults.secondary)
            : null,
      ),
      child: ground,
    );
  }
}

/// A photo at the ground's height.
class _Photo extends StatelessWidget {
  const _Photo(this.path, {required this.wash, required this.width});

  final String path;
  final Color wash;
  final double width;

  @override
  Widget build(BuildContext context) => Image.asset(
    path,
    width: width,
    height: groundHeight,
    fit: BoxFit.cover,
    color: wash,
    colorBlendMode: BlendMode.srcATop,
    excludeFromSemantics: true,
  );
}

/// The picture that gives the faint look.
class BrightPhoto extends StatelessWidget {
  const BrightPhoto({super.key, this.width = groundWidth});

  final double width;

  @override
  Widget build(BuildContext context) =>
      _Photo(_oceanPath, wash: _brightWash, width: width);
}

/// The picture that gives the strong look.
class DarkPhoto extends StatelessWidget {
  const DarkPhoto({super.key, this.width = groundWidth});

  final double width;

  @override
  Widget build(BuildContext context) =>
      _Photo(_sunsetPath, wash: _darkWash, width: width);
}

class _HalfAndHalf extends StatelessWidget {
  const _HalfAndHalf();

  @override
  Widget build(BuildContext context) => const RowLayout(
    mainAxisSize: MainAxisSize.min,
    textDirection: TextDirection.ltr,
    children: [
      BrightPhoto(width: groundWidth / 2),
      DarkPhoto(width: groundWidth / 2),
    ],
  );
}

class _Checkerboard extends StatelessWidget {
  const _Checkerboard();

  @override
  Widget build(BuildContext context) => const CustomPaint(
    size: Size(groundWidth, groundHeight),
    painter: _CheckerPainter(),
  );
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final black = Paint()..color = Colors.black;
    for (var row = 0; row * _checkerSide < size.height; row++) {
      for (var i = row % 2; i * _checkerSide < size.width; i += 2) {
        canvas.drawRect(
          Offset(i * _checkerSide, row * _checkerSide) &
              const Size.square(_checkerSide),
          black,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter oldDelegate) => false;
}

class _LoadingPhoto extends StatelessWidget {
  const _LoadingPhoto();

  @override
  Widget build(BuildContext context) => const Image(
    image: _NoPicture(fails: false),
    width: groundWidth,
    height: groundHeight,
    excludeFromSemantics: true,
  );
}

class _FailingPhoto extends StatelessWidget {
  const _FailingPhoto();

  @override
  Widget build(BuildContext context) => Image(
    image: const _NoPicture(fails: true),
    width: groundWidth,
    height: groundHeight,
    excludeFromSemantics: true,
    // Shows nothing: a stand-in of its own would be read as a picture.
    errorBuilder: (_, _, _) =>
        const SizedBox(width: groundWidth, height: groundHeight),
  );
}

/// A picture that never arrives, or fails at once when [fails] is set.
///
/// It never enters the image cache, which keeps a failed or unfinished load
/// pending.
class _NoPicture extends ImageProvider<_NoPicture> {
  const _NoPicture({required this.fails});

  final bool fails;

  @override
  Future<_NoPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  void resolveStreamForKey(
    ImageConfiguration configuration,
    ImageStream stream,
    _NoPicture key,
    ImageErrorListener handleError,
  ) {
    if (!fails) return;
    stream.setCompleter(
      OneFrameImageStreamCompleter(
        Future.error(StateError('The sample picture failed to load')),
      ),
    );
  }
}

/// Two photos fading into each other without end; it holds still under
/// reduced motion.
class _AnimatedPhoto extends StatefulWidget {
  const _AnimatedPhoto();

  @override
  State<_AnimatedPhoto> createState() => _AnimatedPhotoState();
}

class _AnimatedPhotoState extends State<_AnimatedPhoto>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, duration: _fadePeriod);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reducesMotion) {
      _fade.stop();
    } else if (!_fade.isAnimating) {
      _fade.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StackLayout(
    children: [
      const BrightPhoto(),
      FadeTransition(opacity: _fade, child: const DarkPhoto()),
    ],
  );
}

/// The buttons only show their look, so a press does nothing.
void _ignorePress() {}

const _closeLabel = SampleText(th: 'ปิดรูปภาพ', en: 'Close picture');
const _saveLabel = SampleText(th: 'บันทึก', en: 'Save');
const _shareLabel = SampleText(th: 'แชร์', en: 'Share');
const _editLabel = SampleText(th: 'แก้ไข', en: 'Edit');
const _captionText = SampleText(th: 'ทะเลยามเช้า', en: 'Morning sea');
const _viewLabel = SampleText(th: 'ดู', en: 'View');
const _cardTitle = SampleText(th: 'ทริปชายหาด', en: 'Beach trip');

class _CloseAtTopEnd extends StatelessWidget {
  const _CloseAtTopEnd();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topEnd,
    child: ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
      child: StratumCloseButton(
        semanticLabel: _closeLabel.of(context),
        showLeadingSpace: false,
        onPressed: _ignorePress,
      ),
    ),
  );
}

class _ButtonRow extends StatelessWidget {
  const _ButtonRow();

  @override
  Widget build(BuildContext context) => Center(
    child: WrapLayout(
      gap: context.theme.space.xs,
      runGap: context.theme.space.xs,
      children: [
        for (final (label, style) in const [
          (_saveLabel, StratumButtonStyle.ghost),
          (_shareLabel, StratumButtonStyle.shaded),
          (_editLabel, StratumButtonStyle.outline),
        ])
          StratumButton(
            label: label.of(context),
            style: style,
            onPressed: _ignorePress,
          ),
      ],
    ),
  );
}

/// A plate at the bottom start of a ground: [caption], and [action] beside it.
class PlateAtBottom extends StatelessWidget {
  const PlateAtBottom({super.key, required this.caption, this.action});

  final SampleText caption;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      caption.of(context),
      style: StratumTextStyle.body.s14.medium.build(context),
    );
    return Align(
      alignment: AlignmentDirectional.bottomStart,
      child: ContainerLayout(
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
        child: MediaPlate(
          child: switch (action) {
            null => text,
            final action => WrapLayout(
              gap: context.theme.space.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [text, action],
            ),
          },
        ),
      ),
    );
  }
}

class _PlateWithButton extends StatelessWidget {
  const _PlateWithButton();

  @override
  Widget build(BuildContext context) => PlateAtBottom(
    caption: _captionText,
    action: StratumButton(
      label: _viewLabel.of(context),
      style: StratumButtonStyle.ghost,
      onPressed: _ignorePress,
    ),
  );
}

/// An opaque card: it ends the ground, so its button keeps the theme's colors.
class _CardWithButton extends StatelessWidget {
  const _CardWithButton();

  @override
  Widget build(BuildContext context) => Center(
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.xs,
      style: WidgetStyle(
        padding: EdgeInsets.all(context.theme.space.md),
        backgroundColor: context.theme.color.background.defaults.surface,
        borderRadius: BorderRadius.circular(context.theme.radius.md),
      ),
      children: [
        Text(
          _cardTitle.of(context),
          style: StratumTextStyle.body.s14.medium.build(context),
        ),
        StratumButton(
          label: _viewLabel.of(context),
          style: StratumButtonStyle.ghost,
          onPressed: _ignorePress,
        ),
      ],
    ),
  );
}
