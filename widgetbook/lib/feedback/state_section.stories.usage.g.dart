// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state_section.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'StratumStateSection(\n  title: \'Your cart is empty\',\n  description: \'Add something you like and it shows up here.\',\n  center: true,\n  illustration: StratumIllustration.decorative(\n    StratumIllustrationName.listIsEmpty,\n  ),\n  actions: StratumStateActions.buttons(\n    primary: StratumFeedbackAction(label: \'Start shopping\', onPressed: () {}),\n  ),\n)',
    caption: null,
    build: _example, fill: true,
  ),
  ShowUsage(
    code: 'StratumStateSection(\n  title: \'Could not load transactions\',\n  description: \'Check your connection and try again.\',\n  type: StratumStateSectionType.icon,\n  stateKind: StratumStateKind.negative,\n  actions: StratumStateActions.buttons(\n    primary: StratumFeedbackAction(label: \'Retry\', onPressed: () {}),\n    secondary: StratumFeedbackAction(label: \'Get help\', onPressed: () {}),\n  ),\n)',
    caption: null,
    build: _failed, fill: true,
  ),
];
