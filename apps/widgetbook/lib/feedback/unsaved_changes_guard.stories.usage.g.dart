// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unsaved_changes_guard.stories.dart';

const _$usage = <CatalogUsage>[
  SetupUsage(
    code: '// Keep these in your page\'s State, and dispose of the controller there.\nfinal changes = UnsavedChangesController();\nvar savedName = \'\';\nvar name = savedName;\nreturn UnsavedChangesGuard(\n  controller: changes,\n  child: ColumnLayout(\n    children: [\n      StratumTextInput(\n        label: \'Name\',\n        onChanged: (text) {\n          name = text;\n          changes.hasUnsavedChanges = name != savedName;\n        },\n      ),\n      StratumButton(\n        label: \'Save\',\n        onPressed: () {\n          savedName = name;\n          changes.hasUnsavedChanges = false;\n        },\n      ),\n    ],\n  ),\n);',
    caption: null,
    source: _example,
  ),
];
