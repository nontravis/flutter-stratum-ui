import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_checker.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

// Public stand-ins for the names a usage example takes from the Developer's
// app. They are public so the shown code reads as the Developer writes it
// (`MyHomePage()`, not `_MyHomePage()`).

/// A person of the app.
class SampleUser {
  const SampleUser();
}

/// A team of the app, with an unread count.
class SampleTeam {
  const SampleTeam();

  final int unread = 3;
}

/// One entry of a sample list; it draws a slot named for its [id].
class SampleItem extends StatelessWidget {
  const SampleItem(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context) => StratumSlot(name: 'Item $id');
}

/// A setting of the app, keyed by its [id].
class SampleSetting {
  const SampleSetting(this.id);

  final int id;
}

/// What the app's state holds.
const user = SampleUser();
const team = SampleTeam();
const jane = 'Jane Cooper';
const profile = 'Jane Cooper';
const items = [SampleItem(1), SampleItem(2), SampleItem(3)];
const photos = [SampleItem(1), SampleItem(2), SampleItem(3)];
const posts = [SampleItem(1), SampleItem(2), SampleItem(3)];
const steps = [SampleItem(1), SampleItem(2), SampleItem(3)];
const settings = [SampleSetting(1), SampleSetting(2), SampleSetting(3)];
const tags = ['Design', 'Flutter', 'Review'];

/// Whether the app is loading, fetching, or showing the open state.
bool get isLoading => true;
bool get isFetching => true;
bool get isOpen => true;

/// Callbacks of the app; each does nothing.
void deleteComment() {}
void undoSave() {}
void openProfile(SampleUser user) {}
void openTeam(SampleTeam team) {}
void updateDots(int index) {}
void removePerson(String person) {}

/// The app's state holder; it hands out a store that reorders nothing.
const ref = SampleRef();
const settingsProvider = Object();

class SampleRef {
  const SampleRef();

  SettingsStore read(Object provider) => const SettingsStore();
}

class SettingsStore {
  const SettingsStore();

  void reorder(int oldIndex, int newIndex) {}
}

/// An app widget; it draws a slot named for it.
class _AppSlot extends StatelessWidget {
  const _AppSlot(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => StratumSlot(name: name);
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('MyHomePage');
}

class MyForceUpdateScreen extends StatelessWidget {
  const MyForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('MyForceUpdateScreen');
}

class MyMaintenanceScreen extends StatelessWidget {
  const MyMaintenanceScreen({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => const _AppSlot('MyMaintenanceScreen');
}

class MyUpdateDialog extends StatelessWidget {
  const MyUpdateDialog({required this.onLater, super.key});

  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) => const _AppSlot('MyUpdateDialog');
}

/// An update check that always finds the app up to date.
class MyUpdateChecker implements UpdateChecker {
  const MyUpdateChecker();

  @override
  Future<UpdateStatus> check() async => UpdateStatus.upToDate;
}

class ProfileCard extends StatelessWidget {
  const ProfileCard({required this.profile, super.key});

  final String profile;

  @override
  Widget build(BuildContext context) => const _AppSlot('ProfileCard');
}

class ItemTile extends StatelessWidget {
  const ItemTile(this.item, {super.key});

  final SampleItem item;

  @override
  Widget build(BuildContext context) => const _AppSlot('ItemTile');
}

class PhotoTile extends StatelessWidget {
  const PhotoTile(this.photo, {super.key});

  final SampleItem photo;

  @override
  Widget build(BuildContext context) => const _AppSlot('PhotoTile');
}

class PostTile extends StatelessWidget {
  const PostTile(this.post, {super.key});

  final SampleItem post;

  @override
  Widget build(BuildContext context) => const _AppSlot('PostTile');
}

class StepPage extends StatelessWidget {
  const StepPage(this.step, {super.key});

  final SampleItem step;

  @override
  Widget build(BuildContext context) => const _AppSlot('StepPage');
}

class SettingTile extends StatelessWidget {
  const SettingTile({required this.setting, super.key});

  final SampleSetting setting;

  @override
  Widget build(BuildContext context) => const _AppSlot('SettingTile');
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('HomeView');
}

class SearchView extends StatelessWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('SearchView');
}

class ListPane extends StatelessWidget {
  const ListPane({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('ListPane');
}

class DetailPane extends StatelessWidget {
  const DetailPane({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('DetailPane');
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('AppHeader');
}

class Navigation extends StatelessWidget {
  const Navigation({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('Navigation');
}

class Content extends StatelessWidget {
  const Content({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('Content');
}

class ActionBar extends StatelessWidget {
  const ActionBar({super.key});

  @override
  Widget build(BuildContext context) => const _AppSlot('ActionBar');
}

/// A pinned header that draws a slot.
class HeaderDelegate extends SliverPersistentHeaderDelegate {
  const HeaderDelegate();

  static const _extent = 48.0;

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => const _AppSlot('HeaderDelegate');

  @override
  bool shouldRebuild(HeaderDelegate oldDelegate) => false;
}
