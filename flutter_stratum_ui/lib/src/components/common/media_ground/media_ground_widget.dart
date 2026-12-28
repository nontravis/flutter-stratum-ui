import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lays [child] over [media] and gives each component in it a readable look.
///
/// The look follows the part of the picture under the component's own box. A
/// component that appears stays unseen until [media] is read, 250 ms at most,
/// then fades in. The look is the strong one where [media] was not read by
/// then, moves, or cannot be read.
class MediaGround extends StatefulWidget {
  const new({super.key, required this.media, required this.child});

  /// The picture the looks are read from; it sizes the ground.
  final Widget media;

  /// What lies on the picture, filling it.
  final Widget child;

  /// Returns the look for the spot under [context]'s own box, or the plate's
  /// inside a `MediaPlate`.
  ///
  /// Null outside a [MediaGround]. Every color is see-through until the look is
  /// known. [context] rebuilds when its look changes.
  static MediaGroundLook? maybeOf(BuildContext context) {
    final plateLook = mediaPlateLookOf(context);
    if (plateLook != null) return plateLook;
    final tone = mediaToneOf(context);
    if (tone == null) return null;
    return mediaLookOf(
      tone,
      plateOpacity: StratumThemeApplication.of(context).opacity.mediaPlate,
    );
  }

  @override
  State<MediaGround> createState() => _MediaGroundState();
}

class _MediaGroundState extends State<MediaGround> {
  final _picture = MediaGroundPictureLink();

  @override
  Widget build(BuildContext context) => StackLayout(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      MediaGroundPicture(link: _picture, child: widget.media),
      Positioned.fill(
        child: MediaGroundScope(picture: _picture, child: widget.child),
      ),
    ],
  );
}
