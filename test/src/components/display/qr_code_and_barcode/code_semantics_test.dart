import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _link = 'https://example.com/tickets/9f8e7d6c5b4a?token=secret';
const _ean = '5901234123457';

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child),
  ),
);

Widget _qr({
  String? data = _link,
  String? semanticLabel,
  String? expiredText,
  String? errorText,
  bool expired = false,
  bool loading = false,
  VoidCallback? onRefreshPressed,
}) => StratumQrCode(
  data: data,
  semanticLabel: semanticLabel,
  expiredText: expiredText,
  errorText: errorText,
  expired: expired,
  loading: loading,
  onRefreshPressed: onRefreshPressed,
);

Widget _barcode({
  String? data = _ean,
  String? semanticLabel,
  bool showText = true,
  bool expired = false,
  bool loading = false,
}) => StratumBarcode(
  data: data,
  semanticLabel: semanticLabel,
  showText: showText,
  expired: expired,
  loading: loading,
);

/// The one node a code exposes as its name.
SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.byType(CodeStateFrame));

void main() {
  group('a code read by a screen reader', () {
    testWidgets('screen reader: a QR code reads as an image named by the app '
        'label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_qr(semanticLabel: 'Entry ticket')));

      expect(
        _node(tester),
        matchesSemantics(label: 'Entry ticket', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a QR code and a barcode read as images named '
        'by the built-in label', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(_host(_qr()));
      expect(_node(tester), matchesSemantics(label: 'QR code', isImage: true));

      await tester.pumpWidget(_host(_barcode(showText: false)));
      expect(_node(tester), matchesSemantics(label: 'Barcode', isImage: true));
      handle.dispose();
    });

    testWidgets('screen reader: a barcode reads as an image named by the app '
        'label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_barcode(semanticLabel: 'Coupon', showText: false)),
      );

      expect(_node(tester), matchesSemantics(label: 'Coupon', isImage: true));
      handle.dispose();
    });

    testWidgets(
      'screen reader: a barcode of blank data reads its label alone',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_barcode(data: ' ')));

        expect(
          _node(tester),
          matchesSemantics(label: 'Barcode', isImage: true),
        );
        handle.dispose();
      },
    );

    testWidgets('screen reader: a loading code reads its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_qr(loading: true)));

      expect(_node(tester), matchesSemantics(label: 'QR code', isImage: true));
      handle.dispose();
    });

    testWidgets('screen reader: an error code reads its label and the error '
        'text', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(_host(_qr(data: null)));
      expect(
        _node(tester),
        matchesSemantics(label: "QR code, Can't show code", isImage: true),
      );

      await tester.pumpWidget(_host(_qr(data: null, errorText: 'No code')));
      expect(
        _node(tester),
        matchesSemantics(label: 'QR code, No code', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('screen reader: an already-expired code reads its label then '
        'the expired text, with no announcement', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_host(_qr(expired: true)));

      expect(
        _node(tester),
        matchesSemantics(label: 'QR code, Code expired', isImage: true),
      );
      expect(find.bySemanticsLabel(RegExp('Code expired')), findsOneWidget);
      expect(announced, isEmpty);
      handle.dispose();
    });

    testWidgets('screen reader: the Refresh button stays its own node beside '
        'the image', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_qr(expired: true, onRefreshPressed: () {})),
      );

      expect(
        _node(tester),
        matchesSemantics(label: 'QR code, Code expired', isImage: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Refresh')),
        isSemantics(label: 'Refresh', isButton: true),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a code never reads its raw data', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_qr()));

      expect(_node(tester).label, 'QR code');
      expect(find.bySemanticsLabel(RegExp('example')), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: a barcode reads its label then its shown '
        'text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_barcode()));

      expect(
        _node(tester),
        matchesSemantics(label: 'Barcode, $_ean', isImage: true),
      );
      expect(find.bySemanticsLabel(RegExp(_ean)), findsOneWidget);
      handle.dispose();
    });

    testWidgets('screen reader: a hidden barcode text reads the label alone', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_barcode(showText: false)));

      expect(_node(tester), matchesSemantics(label: 'Barcode', isImage: true));
      expect(find.bySemanticsLabel(RegExp(_ean)), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: a loading barcode reads its label alone', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      for (final showText in [true, false]) {
        await tester.pumpWidget(
          _host(_barcode(loading: true, showText: showText)),
        );
        expect(
          _node(tester),
          matchesSemantics(label: 'Barcode', isImage: true),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: an error barcode reads its label and the '
        'error text', (tester) async {
      final handle = tester.ensureSemantics();

      for (final showText in [true, false]) {
        await tester.pumpWidget(
          _host(_barcode(data: null, showText: showText)),
        );
        expect(
          _node(tester),
          matchesSemantics(label: "Barcode, Can't show code", isImage: true),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: an expired barcode reads its label, its shown '
        'text, then the expired text', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(_host(_barcode(expired: true)));
      expect(
        _node(tester),
        matchesSemantics(label: 'Barcode, $_ean, Code expired', isImage: true),
      );

      await tester.pumpWidget(_host(_barcode(expired: true, showText: false)));
      expect(
        _node(tester),
        matchesSemantics(label: 'Barcode, Code expired', isImage: true),
      );
      handle.dispose();
    });
  });

  group('the expired announcement', () {
    testWidgets('setting expired announces the expired text once', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_host(_qr()));
      expect(announced, isEmpty);

      await tester.pumpWidget(_host(_qr(expired: true)));
      await tester.pumpAndSettle();
      expect(announced, ['Code expired']);

      await tester.pumpWidget(_host(_qr(expired: true, semanticLabel: 'Pass')));
      await tester.pumpAndSettle();
      expect(announced, ['Code expired']);

      await tester.pumpWidget(_host(_qr()));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_host(_qr(expired: true)));
      await tester.pumpAndSettle();
      expect(announced, ['Code expired', 'Code expired']);
    });

    testWidgets('a custom expired text is the announcement', (tester) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_host(_qr(expiredText: 'Ticket old')));

      await tester.pumpWidget(
        _host(_qr(expired: true, expiredText: 'Ticket old')),
      );
      await tester.pumpAndSettle();

      expect(announced, ['Ticket old']);
    });
  });
}
