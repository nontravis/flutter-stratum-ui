import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the tiny pressable avatar reads.
const avatarFixtureName = 'Jane Cooper';

/// The name of the avatar whose picture never loads.
const avatarFixtureBrokenName = 'Wipa Rattanakorn';

/// The initials the avatar whose picture never loads shows in its place.
const avatarFixtureBrokenInitials = 'WR';

/// An address no server answers, so the picture load fails at once.
const avatarFixtureBrokenUrl = 'http://127.0.0.1:9/avatar.png';

/// Fixture for pressing an avatar and for a picture that fails.
///
/// A tiny circle avatar, button `Jane Cooper`, counts each press in the line
/// `Presses: <n>`. Below it a large circle avatar, image `Wipa Rattanakorn`,
/// asks for a network picture at [avatarFixtureBrokenUrl], which fails, so it
/// shows the initials `WR`.
class AvatarFixture extends StatefulWidget {
  const AvatarFixture({super.key});

  @override
  State<AvatarFixture> createState() => _AvatarFixtureState();
}

class _AvatarFixtureState extends State<AvatarFixture> {
  // MARK: - Properties

  int _presses = 0;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      gap: 24,
      children: [
        StratumCircleAvatar(
          name: avatarFixtureName,
          style: StratumAvatarStyle.subtle,
          size: WidgetSize.tiny,
          onPressed: () => setState(() => _presses++),
        ),
        Text('Presses: $_presses'),
        const StratumCircleAvatar(
          name: avatarFixtureBrokenName,
          image: NetworkImage(avatarFixtureBrokenUrl),
          size: WidgetSize.large,
        ),
      ],
    );
  }
}
