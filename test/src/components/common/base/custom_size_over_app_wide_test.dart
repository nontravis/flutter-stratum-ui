import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

const double _custom = 40;
const double _appWide = 60;
const double _appWideMax = 10;

/// The side the probe draws on an axis no custom size sets.
const double _probeSide = 20;

WidgetStyle _inEveryWindow(WidgetStyle style) => const WidgetStyle().at(
  watch: style,
  mobile: style,
  tablet: style,
  desktop: style,
  bigDesktop: style,
);

/// One app-wide size field and the extent it draws on its axis when it
/// stands.
class _Field {
  const new(this.style, this.drawn);

  final WidgetStyle style;
  final double drawn;
}

final _heightFields = <String, _Field>{
  'a base height': const _Field(WidgetStyle(height: _appWide), _appWide),
  'a window override height': _Field(
    _inEveryWindow(const WidgetStyle(height: _appWide)),
    _appWide,
  ),
  'a min height': const _Field(WidgetStyle(minHeight: _appWide), _appWide),
  'a max height': const _Field(
    WidgetStyle(maxHeight: _appWideMax),
    _appWideMax,
  ),
};

final _widthFields = <String, _Field>{
  'a base width': const _Field(WidgetStyle(width: _appWide), _appWide),
  'a window override width': _Field(
    _inEveryWindow(const WidgetStyle(width: _appWide)),
    _appWide,
  ),
  'a min width': const _Field(WidgetStyle(minWidth: _appWide), _appWide),
  'a max width': const _Field(WidgetStyle(maxWidth: _appWideMax), _appWideMax),
};

/// A component on the base whose box is its custom axes, else
/// [_probeSide], under its app-wide default.
class _AxisProbe extends StratumStatelessWidget {
  const new({super.customWidth, super.customHeight});

  @override
  Widget build(BuildContext context) {
    final fit = resolveBoxSize(
      context,
      boxOf: (_) => _probeSide,
      steps: const [WidgetSize.medium],
    );
    final box = WidgetStyle(
      width: fit.width ?? _probeSide,
      height: fit.height ?? _probeSide,
    );
    return ContainerLayout(style: resolveStyle(context, box, null));
  }
}

/// A sized component with its app-wide default registered where it reads
/// it: the styles map by type, or the parts map for a chip style.
class _Subject {
  const new(this.name, this.type, this.child, {this.chip = false});

  final String name;
  final Type type;
  final Widget child;

  /// Whether the component reads its app-wide box from a chip style.
  final bool chip;

  Map<Type, WidgetStyle> styles(WidgetStyle appWide) =>
      chip ? const {} : {type: appWide};

  Map<Type, Object> parts(WidgetStyle appWide) =>
      chip ? {type: StratumChipStyle(box: appWide)} : const {};
}

const _heightSubjects = [
  _Subject('a probe', _AxisProbe, _AxisProbe(customHeight: _custom)),
  _Subject(
    'a badge',
    StratumBadge,
    StratumBadge(label: 'Text', customHeight: _custom),
    chip: true,
  ),
];

const _squareSubjects = [
  _Subject(
    'a status dot',
    StratumStatusDot,
    StratumStatusDot.decorative(customSize: _custom),
  ),
  _Subject(
    'a circle avatar',
    StratumCircleAvatar,
    StratumCircleAvatar(name: 'Jane Cooper', customSize: _custom),
    chip: true,
  ),
];

Future<Size> _drawnSize(
  WidgetTester tester,
  _Subject subject,
  WidgetStyle appWide,
) async {
  await tester.pumpWidget(
    themedHost(
      StratumComponentDefaults(
        styles: subject.styles(appWide),
        parts: subject.parts(appWide),
        child: subject.child,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.getSize(find.byType(subject.type));
}

/// A house subclass of the group, whose default style an app registers
/// under the subclass's own type.
class _HouseShortcutGroup extends StratumShortcutGroup {
  const new({super.customHeight, super.customStyle})
    : super(keys: const [StratumKey.command(), StratumKey.character('K')]);
}

void main() {
  group('a valid customHeight drops the app-wide height fields', () {
    for (final subject in _heightSubjects) {
      for (final MapEntry(key: name, value: field) in _heightFields.entries) {
        testWidgets('${subject.name} over $name', (tester) async {
          final size = await _drawnSize(tester, subject, field.style);
          expect(size.height, _custom);
        });
      }
    }
  });

  group('a valid customHeight keeps the app-wide width fields', () {
    const subject = _Subject(
      'a probe',
      _AxisProbe,
      _AxisProbe(customHeight: _custom),
    );
    for (final MapEntry(key: name, value: field) in _widthFields.entries) {
      testWidgets('${subject.name} under $name', (tester) async {
        final size = await _drawnSize(tester, subject, field.style);
        expect(size, Size(field.drawn, _custom));
      });
    }
  });

  group('a valid customWidth drops the app-wide width fields and keeps the '
      'height fields', () {
    const subject = _Subject(
      'a probe',
      _AxisProbe,
      _AxisProbe(customWidth: _custom),
    );
    for (final MapEntry(key: name, value: field) in _widthFields.entries) {
      testWidgets('${subject.name} over $name', (tester) async {
        final size = await _drawnSize(tester, subject, field.style);
        expect(size, const Size(_custom, _probeSide));
      });
    }
    for (final MapEntry(key: name, value: field) in _heightFields.entries) {
      testWidgets('${subject.name} under $name', (tester) async {
        final size = await _drawnSize(tester, subject, field.style);
        expect(size, Size(_custom, field.drawn));
      });
    }
  });

  group("a square's customSize drops the app-wide fields of both axes", () {
    for (final subject in _squareSubjects) {
      for (final MapEntry(key: name, value: field) in {
        ..._heightFields,
        ..._widthFields,
      }.entries) {
        testWidgets('${subject.name} over $name', (tester) async {
          final size = await _drawnSize(tester, subject, field.style);
          expect(size, const Size.square(_custom));
        });
      }
    }
  });

  group('customSize beats the app-wide caret size', () {
    final styles = <String, StratumCaretStyle>{
      'a width': const StratumCaretStyle(width: _appWide),
      'a height': const StratumCaretStyle(height: _appWide),
    };
    for (final MapEntry(key: field, value: appWide) in styles.entries) {
      testWidgets('a caret over $field', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumComponentDefaults(
              styles: const {},
              parts: {StratumCaret: appWide},
              child: const StratumCaret(customSize: _custom),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(StratumCaret)),
          const Size.square(_custom),
        );
      });
    }
  });

  group('a subclass default style ranks as an app-wide default', () {
    Future<double> heightOf(WidgetTester tester, Widget group) async {
      await tester.pumpWidget(
        themedHost(
          StratumComponentDefaults(
            styles: const {
              _HouseShortcutGroup: WidgetStyle(
                height: _appWide,
                minHeight: _appWide,
              ),
            },
            parts: const {},
            child: group,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(_HouseShortcutGroup)).height;
    }

    testWidgets('customHeight on the subclass wins over its height and '
        'minHeight', (tester) async {
      expect(
        await heightOf(
          tester,
          const _HouseShortcutGroup(customHeight: _custom),
        ),
        _custom,
      );
    });

    testWidgets('an instance customStyle height on the subclass still wins', (
      tester,
    ) async {
      const instance = 70.0;
      expect(
        await heightOf(
          tester,
          const _HouseShortcutGroup(
            customHeight: _custom,
            customStyle: WidgetStyle(height: instance),
          ),
        ),
        instance,
      );
    });
  });

  testWidgets("an avatar's instance style bounds pick the step", (
    tester,
  ) async {
    TextStyle? initialsStyle() => tester.widget<Text>(find.text('JC')).style;

    await tester.pumpWidget(
      themedHost(
        const StratumCircleAvatar(
          name: 'Jane Cooper',
          style: StratumAvatarStyle.subtle,
          size: WidgetSize.small,
        ),
      ),
    );
    final small = initialsStyle();

    await tester.pumpWidget(
      themedHost(
        const StratumCircleAvatar(
          name: 'Jane Cooper',
          style: StratumAvatarStyle.subtle,
          customSize: _custom,
          customStyle: StratumChipStyle(box: WidgetStyle(maxHeight: 30)),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(StratumCircleAvatar)),
      const Size.square(30),
    );
    expect(initialsStyle(), small);
  });
}
