// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_gate.stories.dart';

const _$usage = <CatalogUsage>[
  SetupUsage(
    code: 'MaterialApp(\n  builder: (context, child) => StratumUpdateGate(\n    checker: MyUpdateChecker(),\n    builder: (context, gate) => switch (gate) {\n      UpdateGateRequired() => MyForceUpdateScreen(),\n      UpdateGateMaintenance(:final retry) => MyMaintenanceScreen(\n        onRetry: retry,\n      ),\n      UpdateGateAvailable(:final dismiss) => MyUpdateDialog(onLater: dismiss),\n    },\n    child: child!,\n  ),\n  home: MyHomePage(),\n)',
    caption: null,
    source: _example,
  ),
];
