import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/show_alert_modal.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../common/fakes/fake_stratum_theme.dart';

const _phone = Size(400, 844);
const _wide = Size(1000, 800);

const _title = 'Delete this file?';
const _plainText = 'Plain content';
const _loadingLabel = 'Deleting';

/// The window and screen corners that pick each look.
const _looks = <(Size, double?, ModalLayoutStyle)>[
  (_wide, null, ModalLayoutStyle.modal),
  (_phone, 40, ModalLayoutStyle.float),
  (_phone, null, ModalLayoutStyle.bottomSheet),
];

/// The shares of a duration that one frame after another is taken at.
const _steps = [0.0, 0.25, 0.5, 1.0];

Future<void> _pumpApp(
  WidgetTester tester,
  Size size, {
  double? screenRadius,
  bool disableAnimations = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) {
        var media = MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations);
        if (screenRadius != null) {
          media = media.applyDisplayCornerRadii(
            BorderRadius.circular(screenRadius),
          );
        }
        return MediaQuery(
          data: media,
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
        );
      },
      home: const SizedBox.expand(),
    ),
  );
}

BuildContext _homeContext(WidgetTester tester) =>
    tester.element(find.byType(SizedBox).first);

StratumAlertModal _alert({bool loading = false}) => StratumAlertModal(
  title: _title,
  description: 'You cannot undo this.',
  loading: loading,
  loadingLabel: _loadingLabel,
  primaryButton: StratumButton(label: 'Delete', onPressed: () {}),
  secondaryButton: StratumButton(label: 'Cancel', onPressed: () {}),
);

void _openAlert(WidgetTester tester) => unawaited(
  showAlertModal<void>(_homeContext(tester), builder: (_) => _alert()),
);

void _openPlain(WidgetTester tester) => unawaited(
  showAutoModal<void>(
    _homeContext(tester),
    builder: (_) => const ModalLayout(body: Text(_plainText)),
  ),
);

void _pop(WidgetTester tester) => Navigator.of(_homeContext(tester)).pop();

Finder get _card => find.byType(ModalLayout);

/// The product of every fade above [probe].
double _opacityOf(WidgetTester tester, Finder probe) {
  var opacity = 1.0;
  tester.element(probe).visitAncestorElements((element) {
    opacity *= switch (element.widget) {
      FadeTransition(opacity: final fade) => fade.value,
      Opacity(opacity: final value) => value,
      _ => 1,
    };
    return true;
  });
  return opacity;
}

/// Pumps the frame at each of [_steps] of [duration] after a change, and
/// reads [read] at each.
Future<List<T>> _frames<T>(
  WidgetTester tester,
  Duration duration,
  T Function() read,
) async {
  await tester.pump();
  final frames = <T>[read()];
  for (var step = 1; step < _steps.length; step++) {
    await tester.pump(duration * (_steps[step] - _steps[step - 1]));
    frames.add(read());
  }
  return frames;
}

/// Each frame of [probe] on the way in and on the way out, as its offset and
/// scale against the settled rect, then its opacity; empty once it is gone.
Future<List<List<double>>> _motion(
  WidgetTester tester,
  void Function(WidgetTester) open,
  Finder probe,
) async {
  final motion = _homeContext(tester).theme.animation.normal;
  (Rect, double)? read() => probe.evaluate().isEmpty
      ? null
      : (tester.getRect(probe), _opacityOf(tester, probe));

  open(tester);
  final opening = await _frames(tester, motion.duration!, read);
  await tester.pumpAndSettle();
  final settled = tester.getRect(probe);
  _pop(tester);
  final closing = await _frames(
    tester,
    motion.reverseDuration ?? motion.duration!,
    read,
  );
  await tester.pumpAndSettle();

  return [
    for (final frame in [...opening, ...closing])
      if (frame case (final rect, final opacity))
        [
          rect.left - settled.left,
          rect.top - settled.top,
          rect.width / settled.width,
          rect.height / settled.height,
          opacity,
        ]
      else
        [],
  ];
}

void main() {
  for (final (size, radius, look) in _looks) {
    testWidgets('opens and closes frame for frame like the plain show call: '
        '${look.name}', (tester) async {
      await _pumpApp(tester, size, screenRadius: radius);

      final plain = await _motion(
        tester,
        _openPlain,
        find.text(_plainText, skipOffstage: false),
      );
      final alert = await _motion(
        tester,
        _openAlert,
        find.text(_title, skipOffstage: false),
      );

      expect(plain.first, isNot(plain[_steps.length - 1]));
      expect(alert, [
        for (final frame in plain)
          [for (final value in frame) moreOrLessEquals(value, epsilon: 0.01)],
      ]);
    });
  }

  for (final (size, radius, look) in _looks) {
    for (final platform in [false, true]) {
      final source = platform ? 'platform' : 'app';

      testWidgets('reduced motion: with $source reduced motion the '
          '${look.name} alert only fades in and out', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await _pumpApp(
          tester,
          size,
          screenRadius: radius,
          disableAnimations: !platform,
        );
        final motion = _homeContext(tester).theme.animation.normal;
        final half = motion.duration! * 0.5;
        final reverseHalf = (motion.reverseDuration ?? motion.duration!) * 0.5;

        _openAlert(tester);
        await tester.pump();
        final first = tester.getRect(_card);
        final firstOpacity = _opacityOf(tester, _card);
        await tester.pump(half);
        final midway = tester.getRect(_card);
        final midwayOpacity = _opacityOf(tester, _card);
        await tester.pumpAndSettle();
        final settled = tester.getRect(_card);

        _pop(tester);
        await tester.pump();
        final leaving = tester.getRect(_card);
        await tester.pump(reverseHalf);
        final left = tester.getRect(_card);
        final leftOpacity = _opacityOf(tester, _card);

        expect([first, midway, leaving, left], everyElement(settled));
        expect(midwayOpacity, greaterThan(firstOpacity));
        expect(midwayOpacity, lessThan(1));
        expect(leftOpacity, greaterThan(0));
        expect(leftOpacity, lessThan(1));
      });
    }
  }

  for (final (size, radius, look) in _looks) {
    testWidgets('moves nothing when loading turns on or off: ${look.name}', (
      tester,
    ) async {
      final loading = ValueNotifier(false);
      addTearDown(loading.dispose);
      await _pumpApp(tester, size, screenRadius: radius);
      unawaited(
        showAlertModal<void>(
          _homeContext(tester),
          builder: (_) => ValueListenableBuilder(
            valueListenable: loading,
            builder: (_, value, _) => _alert(loading: value),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final settled = tester.getRect(_card);
      final fade = _homeContext(tester).theme.animation.fast;

      loading.value = true;
      final fadingIn = await _frames(
        tester,
        fade.duration!,
        () => tester.getRect(_card),
      );
      expect(find.text(_loadingLabel), findsOneWidget);
      loading.value = false;
      final fadingOut = await _frames(
        tester,
        fade.reverseDuration ?? fade.duration!,
        () => tester.getRect(_card),
      );
      await tester.pumpAndSettle();

      expect([
        ...fadingIn,
        ...fadingOut,
        tester.getRect(_card),
      ], everyElement(settled));
    });
  }
}
