import 'package:material_ui/material_ui.dart' hide Badge;

/// Wraps [child] in a `MaterialApp` showing [locale].
Widget probeApp({required Widget child, Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('th')],
      home: Scaffold(body: child),
    );
