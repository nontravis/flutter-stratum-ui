// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_item.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'final copyShortcut = StratumKeyboardShortcut(\n  id: \'copy\',\n  keys: const [StratumKey.primary(), StratumKey.character(\'C\')],\n  onInvoked: copySelection,\n);\nreturn StratumShortcutScope(\n  shortcuts: [copyShortcut],\n  child: StratumPopupMenu(\n    useRootNavigator: false,\n    triggerLabel: \'Edit\',\n    items: [\n      StratumMenuItem.action(label: \'Copy\', shortcut: copyShortcut),\n      const StratumMenuItem.divider(),\n      StratumMenuItem.action(\n        label: \'Delete\',\n        isDestructive: true,\n        onPressed: () {},\n      ),\n    ],\n    child: StratumButton(\n      label: \'Edit\',\n      style: StratumButtonStyle.outline,\n      onPressed: () {},\n    ),\n  ),\n);',
    caption: null,
    build: _example,
  ),
];
