import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_lead.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _glyph = StratumIconContent.icon(PhosphorIconsRegular.gear);

void main() {
  group('FieldLead', () {
    testWidgets('each field size takes its Icon step', (tester) async {
      const steps = <WidgetSize, (WidgetSize, double)>{
        WidgetSize.extraTiny: (WidgetSize.tiny, 16),
        WidgetSize.tiny: (WidgetSize.tiny, 16),
        WidgetSize.small: (WidgetSize.tiny, 16),
        WidgetSize.medium: (WidgetSize.small, 20),
        WidgetSize.large: (WidgetSize.medium, 24),
        WidgetSize.huge: (WidgetSize.medium, 24),
        WidgetSize.extraHuge: (WidgetSize.medium, 24),
      };
      for (final MapEntry(key: field, value: (step, side)) in steps.entries) {
        expect(fieldLeadStep(field), step, reason: field.name);

        await tester.pumpWidget(
          themedHost(
            FieldLead(
              content: _glyph,
              style: StratumIconStyle.ghost,
              fieldStep: field,
            ),
          ),
        );

        final icon = find.byType(StratumIcon);
        expect(tester.widget<StratumIcon>(icon).size, step, reason: field.name);
        expect(
          tester.getSize(icon).width,
          StratumIconMetrics.of(step).side,
          reason: field.name,
        );
        expect(tester.getSize(icon).width, side, reason: field.name);
      }
    });

    testWidgets('a lead below full opacity fades as one part', (tester) async {
      Finder opacities() => find.descendant(
        of: find.byType(FieldLead),
        matching: find.byType(Opacity),
      );
      Widget lead(double opacity) => themedHost(
        FieldLead(
          content: _glyph,
          style: StratumIconStyle.ghost,
          fieldStep: WidgetSize.medium,
          opacity: opacity,
        ),
      );

      await tester.pumpWidget(lead(0.5));
      expect(opacities(), findsOneWidget);
      expect(tester.widget<Opacity>(opacities()).opacity, 0.5);
      expect(
        find.descendant(of: opacities(), matching: find.byType(Icon)),
        findsOneWidget,
      );

      await tester.pumpWidget(lead(1));
      expect(opacities(), findsNothing);
    });
  });
}
