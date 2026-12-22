// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reorder_handle.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'ReorderableListViewLayout.builder(\n  itemCount: settings.length,\n  itemBuilder: (context, index) => RowLayout(\n    key: ValueKey(settings[index].id),\n    children: [\n      const StratumReorderHandle(),\n      Flexible(child: SettingTile(setting: settings[index])),\n    ],\n  ),\n  onReorderItem: (oldIndex, newIndex) =>\n      ref.read(settingsProvider).reorder(oldIndex, newIndex),\n)',
    caption: null,
    build: _example,
    fill: true,
  ),
];
