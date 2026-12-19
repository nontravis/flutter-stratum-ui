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

/// The four strings a code reads, in one language.
class _Entries {
  const new({
    required this.qrLabel,
    required this.barcodeLabel,
    required this.expired,
    required this.refresh,
    required this.error,
  });

  final String qrLabel;
  final String barcodeLabel;
  final String expired;
  final String refresh;
  final String error;
}

const _english = _Entries(
  qrLabel: 'QR code',
  barcodeLabel: 'Barcode',
  expired: 'Code expired',
  refresh: 'Refresh',
  error: "Can't show code",
);

const _thai = _Entries(
  qrLabel: 'คิวอาร์โค้ด',
  barcodeLabel: 'บาร์โค้ด',
  expired: 'โค้ดหมดอายุ',
  refresh: 'รีเฟรช',
  error: 'แสดงโค้ดไม่ได้',
);

Widget _host(Widget child, {Locale locale = const Locale('en')}) =>
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: MediaQuery(
        data: const MediaQueryData(),
        child: StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(textDirection: TextDirection.ltr, child: child),
        ),
      ),
    );

/// A QR code in [look] and a barcode in [look], each given the same props.
Widget _code({
  required bool qr,
  required String look,
  String? semanticLabel,
  String? expiredText,
  String? refreshLabel,
  String? errorText,
}) {
  final expired = look == 'expired';
  final data = look == 'error' ? null : (qr ? _link : _ean);
  void onRefresh() {}
  return qr
      ? StratumQrCode(
          data: data,
          expired: expired,
          semanticLabel: semanticLabel,
          expiredText: expiredText,
          refreshLabel: refreshLabel,
          errorText: errorText,
          onRefreshPressed: expired ? onRefresh : null,
        )
      : StratumBarcode(
          data: data,
          expired: expired,
          showText: false,
          semanticLabel: semanticLabel,
          expiredText: expiredText,
          refreshLabel: refreshLabel,
          errorText: errorText,
          onRefreshPressed: expired ? onRefresh : null,
        );
}

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.byType(CodeStateFrame));

void main() {
  group('built-in strings', () {
    for (final qr in [true, false]) {
      final kind = qr ? 'QR code' : 'barcode';

      testWidgets('each string reads its Thai entry under a Thai app and '
          'English otherwise: $kind', (tester) async {
        final handle = tester.ensureSemantics();

        for (final (locale, entries) in [
          (const Locale('th'), _thai),
          (const Locale('en'), _english),
          (const Locale('fr'), _english),
        ]) {
          final label = qr ? entries.qrLabel : entries.barcodeLabel;

          await tester.pumpWidget(
            _host(
              _code(qr: qr, look: 'expired'),
              locale: locale,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(entries.expired), findsOneWidget);
          expect(find.text(entries.refresh), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: '$label, ${entries.expired}',
              isImage: true,
            ),
          );
          expect(
            tester.getSemantics(find.bySemanticsLabel(entries.refresh)),
            isSemantics(label: entries.refresh, isButton: true),
          );

          await tester.pumpWidget(
            _host(
              _code(qr: qr, look: 'error'),
              locale: locale,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(entries.error), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(label: '$label, ${entries.error}', isImage: true),
          );
        }
        handle.dispose();
      });
    }

    testWidgets('the expired announcement reads its Thai entry under a Thai '
        'app', (tester) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(
        _host(_code(qr: true, look: 'code'), locale: const Locale('th')),
      );
      await tester.pumpWidget(
        _host(_code(qr: true, look: 'expired'), locale: const Locale('th')),
      );
      await tester.pumpAndSettle();

      expect(announced, [_thai.expired]);
    });
  });

  group('passed strings', () {
    for (final qr in [true, false]) {
      final kind = qr ? 'QR code' : 'barcode';

      testWidgets('each passed string replaces the entry wherever it shows or '
          'is read: $kind', (tester) async {
        final handle = tester.ensureSemantics();
        final announced = announceRecorder(tester);

        Widget code(String look) => _host(
          _code(
            qr: qr,
            look: look,
            semanticLabel: 'Pass',
            expiredText: 'Too old',
            refreshLabel: 'Renew',
            errorText: 'No code',
          ),
          locale: const Locale('th'),
        );

        await tester.pumpWidget(code('code'));
        expect(_node(tester), matchesSemantics(label: 'Pass', isImage: true));

        await tester.pumpWidget(code('expired'));
        await tester.pumpAndSettle();
        expect(find.text('Too old'), findsOneWidget);
        expect(find.text('Renew'), findsOneWidget);
        expect(
          _node(tester),
          matchesSemantics(label: 'Pass, Too old', isImage: true),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Renew')),
          isSemantics(label: 'Renew', isButton: true),
        );
        expect(announced, ['Too old']);

        await tester.pumpWidget(code('error'));
        await tester.pumpAndSettle();
        expect(find.text('No code'), findsOneWidget);
        expect(
          _node(tester),
          matchesSemantics(label: 'Pass, No code', isImage: true),
        );

        for (final builtIn in [_thai.expired, _thai.refresh, _thai.error]) {
          expect(find.text(builtIn), findsNothing);
        }
        handle.dispose();
      });

      testWidgets('a lone expired text prop keeps the other entries: $kind', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        const thai = Locale('th');
        final label = qr ? _thai.qrLabel : _thai.barcodeLabel;

        await tester.pumpWidget(
          _host(
            _code(qr: qr, look: 'code', expiredText: 'Too old'),
            locale: thai,
          ),
        );
        expect(_node(tester), matchesSemantics(label: label, isImage: true));

        await tester.pumpWidget(
          _host(
            _code(qr: qr, look: 'expired', expiredText: 'Too old'),
            locale: thai,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Too old'), findsOneWidget);
        expect(find.text(_thai.refresh), findsOneWidget);
        expect(
          _node(tester),
          matchesSemantics(label: '$label, Too old', isImage: true),
        );

        await tester.pumpWidget(
          _host(
            _code(qr: qr, look: 'error', expiredText: 'Too old'),
            locale: thai,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(_thai.error), findsOneWidget);
        expect(
          _node(tester),
          matchesSemantics(label: '$label, ${_thai.error}', isImage: true),
        );
        handle.dispose();
      });
    }
  });
}
