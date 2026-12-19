import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// Fixture for the tab bar: three tabs, `Inbox` with a counter that reads
/// `3 unread`, `Sent`, and a closable `Drafts`, with `Inbox` selected.
///
/// A tab reads `<label>, tab <n> of <count>` and then its badge, with its
/// selected flag. Selecting a tab, by a tap or the arrow keys, shows the line
/// `Selected tab: <label>`; closing `Drafts`, by its close button or the
/// Delete key, shows `Closed tabs: <n>`. Each line is its own semantics node.
class TabsFixture extends StatefulWidget {
  const TabsFixture({super.key});

  @override
  State<TabsFixture> createState() => _TabsFixtureState();
}

class _TabsFixtureState extends State<TabsFixture> {
  List<String> _labels = const ['Inbox', 'Sent', 'Drafts'];
  int _selected = 0;
  int _closed = 0;

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      gap: 8,
      children: [
        StratumTabs(
          items: [
            for (final label in _labels)
              StratumTabItem(
                label: label,
                closable: label == 'Drafts',
                badge: label == 'Inbox'
                    ? const StratumCounter(count: 3, semanticsLabel: '3 unread')
                    : null,
              ),
          ],
          selectedIndex: _selected,
          onSelected: (index) => setState(() => _selected = index),
          onClose: (index) => setState(() {
            _labels = [..._labels]..removeAt(index);
            _closed++;
          }),
        ),
        _line(
          'navigation.tabs.selected',
          'Selected tab: ${_labels[_selected.clamp(0, _labels.length - 1)]}',
        ),
        _line('navigation.tabs.closed', 'Closed tabs: $_closed'),
      ],
    );
  }

  static Widget _line(String identifier, String text) =>
      Semantics(container: true, identifier: identifier, child: Text(text));
}
