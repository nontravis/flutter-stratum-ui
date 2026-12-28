// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unsaved_changes_guard.stories.dart';

const _$usage = <CatalogUsage>[
  SetupUsage(
    code: '// Keep the controller in your page\'s State and dispose of it there.\nfinal changes = UnsavedChangesController();\nreturn UnsavedChangesGuard(\n  controller: changes,\n  child: StratumTextInput(\n    label: \'Name\',\n    onChanged: (_) => changes.hasUnsavedChanges = true,\n  ),\n);',
    caption: null,
    source: _example,
  ),
];
