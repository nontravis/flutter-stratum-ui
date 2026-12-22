// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reorderable_list_view_layout.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'ReorderableListViewLayout.builder(\n  itemCount: settings.length,\n  itemBuilder: (context, index) =>\n      SettingTile(key: ValueKey(settings[index].id), setting: settings[index]),\n  onReorderItem: (oldIndex, newIndex) =>\n      ref.read(settingsProvider).reorder(oldIndex, newIndex),\n)',
    caption: null,
    build: _example,
    fill: true,
  ),
];
