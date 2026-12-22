import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_lead.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

void _press() {}

void _change(bool value) {}

void _type(String text) {}

/// A shortcut named [id] that [keys] press.
StratumKeyboardShortcut _shortcutOf(String id, List<StratumKey> keys) =>
    StratumKeyboardShortcut(id: id, keys: keys, onInvoked: _press);

void main() {
  const icon = IconData(0xe000);

  group('StratumMenuItemLead', () {
    test('an icon lead keeps its icon', () {
      const lead = StratumMenuItemLead.icon(icon);

      expect(lead, isA<StratumMenuItemLeadIcon>());
      expect((lead as StratumMenuItemLeadIcon).icon, icon);
    });

    test('an avatar lead keeps its name and image', () {
      final image = MemoryImage(Uint8List(0));
      final lead = StratumMenuItemLead.avatar(
        name: 'Jane Cooper',
        image: image,
      );

      expect(lead, isA<StratumMenuItemLeadAvatar>());
      expect((lead as StratumMenuItemLeadAvatar).name, 'Jane Cooper');
      expect(lead.image, image);
    });

    test('leads with the same fields are equal', () {
      expect(
        const StratumMenuItemLead.icon(icon),
        const StratumMenuItemLead.icon(icon),
      );
      expect(
        const StratumMenuItemLead.avatar(name: 'Jane'),
        isNot(const StratumMenuItemLead.avatar(name: 'Joe')),
      );
    });
  });

  group('StratumMenuItem', () {
    test('an action row keeps every field it is given', () {
      const submenuRow = StratumMenuItem.action(label: 'Inner');
      const lead = StratumMenuItemLead.icon(icon);
      final shortcut = _shortcutOf('find', const [
        StratumKey.command(),
        StratumKey.character('K'),
      ]);
      const right = SizedBox();
      final item = StratumMenuItem.action(
        label: 'Copy',
        description: 'Copy the selection',
        lead: lead,
        badge: const StratumMenuItemBadge.count(3),
        shortcut: shortcut,
        right: right,
        submenu: [submenuRow],
        isDestructive: true,
        disabled: true,
        loading: true,
      );

      expect(item, isA<StratumMenuItemAction>());
      final action = item as StratumMenuItemAction;
      expect(action.label, 'Copy');
      expect(action.description, 'Copy the selection');
      expect(action.lead, lead);
      expect(action.badge, const StratumMenuItemBadge.count(3));
      expect(action.shortcut, shortcut);
      expect(action.right, right);
      expect(action.submenu, const [submenuRow]);
      expect(action.isDestructive, isTrue);
      expect(action.disabled, isTrue);
      expect(action.loading, isTrue);
      expect(action.onPressed, isNull);
    });

    test('an action row defaults to a plain, enabled, loaded row', () {
      const action =
          StratumMenuItem.action(label: 'Copy') as StratumMenuItemAction;

      expect(action.isDestructive, isFalse);
      expect(action.disabled, isFalse);
      expect(action.loading, isFalse);
    });

    test('an action row with a more button keeps its popover and name', () {
      const popover = SizedBox();
      const item = StratumMenuItem.action(
        label: 'Software project',
        morePopover: popover,
        moreButtonLabel: 'More about this project',
      ) as StratumMenuItemAction;

      expect(item.morePopover, popover);
      expect(item.moreButtonLabel, 'More about this project');
    });

    test('checkbox, radio, and toggle rows keep their value and callback', () {
      final shift = _shortcutOf('shift', const [
        StratumKey.shift(),
        StratumKey.character('K'),
      ]);
      final rows = <StratumMenuItem>[
        StratumMenuItem.checkbox(
          label: 'Core',
          description: 'd',
          lead: const StratumMenuItemLead.icon(icon),
          badge: const StratumMenuItemBadge.count(2),
          shortcut: shift,
          value: true,
          disabled: true,
          loading: true,
          onChanged: _change,
        ),
        StratumMenuItem.radio(
          label: 'Core',
          description: 'd',
          lead: const StratumMenuItemLead.icon(icon),
          badge: const StratumMenuItemBadge.count(2),
          shortcut: shift,
          value: true,
          disabled: true,
          loading: true,
          onChanged: _change,
        ),
        StratumMenuItem.toggle(
          label: 'Core',
          description: 'd',
          lead: const StratumMenuItemLead.icon(icon),
          badge: const StratumMenuItemBadge.count(2),
          shortcut: shift,
          value: true,
          disabled: true,
          loading: true,
          onChanged: _change,
        ),
      ];

      expect(rows[0], isA<StratumMenuItemCheckbox>());
      expect(rows[1], isA<StratumMenuItemRadio>());
      expect(rows[2], isA<StratumMenuItemToggle>());
      final checkbox = rows[0] as StratumMenuItemCheckbox;
      expect(checkbox.label, 'Core');
      expect(checkbox.description, 'd');
      expect(checkbox.lead, const StratumMenuItemLead.icon(icon));
      expect(checkbox.badge, const StratumMenuItemBadge.count(2));
      expect(checkbox.shortcut, shift);
      expect(checkbox.value, isTrue);
      expect(checkbox.disabled, isTrue);
      expect(checkbox.loading, isTrue);
      expect(checkbox.onChanged, _change);
      final radio = rows[1] as StratumMenuItemRadio;
      expect(radio.label, 'Core');
      expect(radio.description, 'd');
      expect(radio.lead, const StratumMenuItemLead.icon(icon));
      expect(radio.badge, const StratumMenuItemBadge.count(2));
      expect(radio.shortcut, shift);
      expect(radio.value, isTrue);
      expect(radio.disabled, isTrue);
      expect(radio.loading, isTrue);
      expect(radio.onChanged, _change);
      final toggle = rows[2] as StratumMenuItemToggle;
      expect(toggle.label, 'Core');
      expect(toggle.description, 'd');
      expect(toggle.lead, const StratumMenuItemLead.icon(icon));
      expect(toggle.badge, const StratumMenuItemBadge.count(2));
      expect(toggle.shortcut, shift);
      expect(toggle.value, isTrue);
      expect(toggle.disabled, isTrue);
      expect(toggle.loading, isTrue);
      expect(toggle.onChanged, _change);
    });

    test('a text field row keeps its controller, hint, name, and callback', () {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final item = StratumMenuItem.textField(
        controller: controller,
        placeholder: 'Search',
        semanticLabel: 'Search projects',
        onChanged: _type,
      ) as StratumMenuItemTextField;

      expect(item.controller, controller);
      expect(item.placeholder, 'Search');
      expect(item.semanticLabel, 'Search projects');
      expect(item.onChanged, _type);
    });

    test('a text field row with an empty name fails to build', () {
      expect(
        () => StratumMenuItem.textField(semanticLabel: ''),
        throwsAssertionError,
      );
    });

    test('a text field row with a name builds', () {
      expect(
        const StratumMenuItem.textField(semanticLabel: 'Search'),
        isA<StratumMenuItemTextField>(),
      );
    });

    test('a group heading keeps its label and count', () {
      const item = StratumMenuItem.groupHeading(
        'Favorites',
        badge: StratumMenuItemBadge.count(4),
      ) as StratumMenuItemGroupHeading;

      expect(item.label, 'Favorites');
      expect(item.badge, const StratumMenuItemBadge.count(4));
    });

    test('a divider builds its own kind', () {
      expect(const StratumMenuItem.divider(), isA<StratumMenuItemDivider>());
    });

    test('a slot row keeps its child, name, and callback', () {
      const child = SizedBox();
      const item = StratumMenuItem.slot(
        child: child,
        semanticLabel: 'Custom row',
        disabled: true,
        onPressed: _press,
      ) as StratumMenuItemSlot;

      expect(item.child, child);
      expect(item.semanticLabel, 'Custom row');
      expect(item.disabled, isTrue);
      expect(item.onPressed, _press);
    });

    test('rows with the same fields are equal and others are not', () {
      expect(
        const StratumMenuItem.action(
          label: 'Copy',
          badge: StratumMenuItemBadge.count(1),
        ),
        const StratumMenuItem.action(
          label: 'Copy',
          badge: StratumMenuItemBadge.count(1),
        ),
      );
      expect(
        const StratumMenuItem.action(label: 'Copy'),
        isNot(const StratumMenuItem.action(label: 'Paste')),
      );
      expect(const StratumMenuItem.divider(), const StratumMenuItem.divider());
    });

    test('a slot that acts with no name fails to build', () {
      expect(
        () => StratumMenuItem.slot(child: const SizedBox(), onPressed: _press),
        throwsAssertionError,
      );
    });

    test('a slot that acts with an empty name fails to build', () {
      expect(
        () => StratumMenuItem.slot(
          child: const SizedBox(),
          semanticLabel: '',
          onPressed: _press,
        ),
        throwsAssertionError,
      );
    });

    test('a slot that does not act builds with no name', () {
      expect(
        const StratumMenuItem.slot(child: SizedBox()),
        isA<StratumMenuItemSlot>(),
      );
    });

    test('an action with a more popover and no button name fails to build', () {
      expect(
        () => StratumMenuItem.action(
          label: 'Project',
          morePopover: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });

    test('an action with a more popover and an empty button name fails', () {
      expect(
        () => StratumMenuItem.action(
          label: 'Project',
          morePopover: const SizedBox(),
          moreButtonLabel: '',
        ),
        throwsAssertionError,
      );
    });

    test('an action with a submenu and a press fails to build', () {
      expect(
        () => StratumMenuItem.action(
          label: 'Recent',
          submenu: const [StratumMenuItem.action(label: 'Inner')],
          onPressed: _press,
        ),
        throwsAssertionError,
      );
    });

    test('an action with a submenu and a more popover fails to build', () {
      expect(
        () => StratumMenuItem.action(
          label: 'Recent',
          submenu: const [StratumMenuItem.action(label: 'Inner')],
          morePopover: const SizedBox(),
          moreButtonLabel: 'More',
        ),
        throwsAssertionError,
      );
    });
  });
}
