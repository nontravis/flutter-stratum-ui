import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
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

  group('StratumMenuItem', () {
    test('an action row keeps every field it is given', () {
      const submenuRow = StratumMenuItem.action(label: 'Inner');
      const lead = StratumIconContent.icon(icon);
      final shortcut = _shortcutOf('find', const [
        StratumKey.command(),
        StratumKey.character('K'),
      ]);
      final item = StratumMenuItem.action(
        label: 'Copy',
        description: 'Copy the selection',
        lead: lead,
        leadStyle: StratumIconStyle.subtle,
        badge: const StratumMenuItemBadge.count(3),
        shortcut: shortcut,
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
      expect(action.leadStyle, StratumIconStyle.subtle);
      expect(action.badge, const StratumMenuItemBadge.count(3));
      expect(action.shortcut, shortcut);
      expect(action.submenu, const [submenuRow]);
      expect(action.isDestructive, isTrue);
      expect(action.disabled, isTrue);
      expect(action.loading, isTrue);
      expect(action.onPressed, isNull);
    });

    test('an action row defaults to a plain, enabled, loaded row', () {
      const action =
          StratumMenuItem.action(label: 'Copy') as StratumMenuItemAction;

      expect(action.leadStyle, StratumIconStyle.ghost);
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
          lead: const StratumIconContent.icon(icon),
          leadStyle: StratumIconStyle.filled,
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
          lead: const StratumIconContent.icon(icon),
          leadStyle: StratumIconStyle.filled,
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
          lead: const StratumIconContent.icon(icon),
          leadStyle: StratumIconStyle.filled,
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
      expect(checkbox.lead, const StratumIconContent.icon(icon));
      expect(checkbox.leadStyle, StratumIconStyle.filled);
      expect(checkbox.badge, const StratumMenuItemBadge.count(2));
      expect(checkbox.shortcut, shift);
      expect(checkbox.value, isTrue);
      expect(checkbox.disabled, isTrue);
      expect(checkbox.loading, isTrue);
      expect(checkbox.onChanged, _change);
      final radio = rows[1] as StratumMenuItemRadio;
      expect(radio.label, 'Core');
      expect(radio.description, 'd');
      expect(radio.lead, const StratumIconContent.icon(icon));
      expect(radio.leadStyle, StratumIconStyle.filled);
      expect(radio.badge, const StratumMenuItemBadge.count(2));
      expect(radio.shortcut, shift);
      expect(radio.value, isTrue);
      expect(radio.disabled, isTrue);
      expect(radio.loading, isTrue);
      expect(radio.onChanged, _change);
      final toggle = rows[2] as StratumMenuItemToggle;
      expect(toggle.label, 'Core');
      expect(toggle.description, 'd');
      expect(toggle.lead, const StratumIconContent.icon(icon));
      expect(toggle.leadStyle, StratumIconStyle.filled);
      expect(toggle.badge, const StratumMenuItemBadge.count(2));
      expect(toggle.shortcut, shift);
      expect(toggle.value, isTrue);
      expect(toggle.disabled, isTrue);
      expect(toggle.loading, isTrue);
      expect(toggle.onChanged, _change);
    });

    test('checkbox, radio, and toggle rows keep their content callback, and '
        'have none by default', () {
      VoidCallback? contentCallbackOf(StratumMenuItem item) => switch (item) {
        StratumMenuItemCheckbox(:final onContentPressed) ||
        StratumMenuItemRadio(:final onContentPressed) ||
        StratumMenuItemToggle(:final onContentPressed) => onContentPressed,
        _ => fail('$item takes no content callback'),
      };

      for (final create in [
        StratumMenuItem.checkbox,
        StratumMenuItem.radio,
        StratumMenuItem.toggle,
      ]) {
        final split = create(
          label: 'Core',
          value: false,
          onChanged: _change,
          onContentPressed: _press,
        );
        final whole = create(label: 'Core', value: false, onChanged: _change);

        expect(contentCallbackOf(split), _press);
        expect(contentCallbackOf(whole), isNull);
      }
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

    test('a group heading keeps every field it is given', () {
      const lead = StratumIconContent.icon(icon);
      const right = SizedBox();
      const popover = Text('Group details');
      const item = StratumMenuItem.groupHeading(
        'Favorites',
        badge: StratumMenuItemBadge.count(4),
        lead: lead,
        leadStyle: StratumIconStyle.subtle,
        right: right,
        morePopover: popover,
        moreButtonLabel: 'More about Favorites',
      ) as StratumMenuItemGroupHeading;

      expect(item.label, 'Favorites');
      expect(item.badge, const StratumMenuItemBadge.count(4));
      expect(item.lead, lead);
      expect(item.leadStyle, StratumIconStyle.subtle);
      expect(item.right, right);
      expect(item.morePopover, popover);
      expect(item.moreButtonLabel, 'More about Favorites');
    });

    test('a heading takes a submenu, alone and with a more popover', () {
      const submenu = [StratumMenuItem.action(label: 'Inner')];
      const popover = SizedBox();
      const alone = StratumMenuItem.groupHeading(
        'Favorites',
        submenu: submenu,
      ) as StratumMenuItemGroupHeading;
      const both = StratumMenuItem.groupHeading(
        'Favorites',
        submenu: submenu,
        morePopover: popover,
        moreButtonLabel: 'More about Favorites',
      ) as StratumMenuItemGroupHeading;

      expect(alone.submenu, submenu);
      expect(alone.morePopover, isNull);
      expect(both.submenu, submenu);
      expect(both.morePopover, popover);
    });

    test('a group heading defaults to a ghost lead style', () {
      const item = StratumMenuItem.groupHeading(
        'Favorites',
      ) as StratumMenuItemGroupHeading;

      expect(item.leadStyle, StratumIconStyle.ghost);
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

    test('a heading refuses a more popover with no name', () {
      for (final name in [null, '']) {
        expect(
          () => StratumMenuItem.groupHeading(
            'Favorites',
            morePopover: const SizedBox(),
            moreButtonLabel: name,
          ),
          throwsAssertionError,
          reason: 'name: $name',
        );
      }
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

    test('an action takes a submenu and a more popover together', () {
      const submenu = [StratumMenuItem.action(label: 'Inner')];
      const popover = SizedBox();
      const item = StratumMenuItem.action(
        label: 'Recent',
        submenu: submenu,
        morePopover: popover,
        moreButtonLabel: 'More about Recent',
      ) as StratumMenuItemAction;

      expect(item.submenu, submenu);
      expect(item.morePopover, popover);
      expect(item.moreButtonLabel, 'More about Recent');
    });
  });
}
