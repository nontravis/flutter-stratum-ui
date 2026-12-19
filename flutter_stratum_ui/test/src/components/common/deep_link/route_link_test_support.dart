import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Pushes [location] the way the platform does, over `flutter/navigation`,
/// and returns the handled flag the binding replies with; [state] rides
/// along as the platform's route state.
Future<bool> pushLink(
  WidgetTester tester,
  String location, {
  Object? state,
}) async {
  const codec = JSONMethodCodec();
  bool? handled;
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    codec.encodeMethodCall(
      MethodCall('pushRouteInformation', {
        'location': location,
        'state': state,
      }),
    ),
    (reply) => handled = codec.decodeEnvelope(reply!) as bool,
  );
  return handled!;
}

/// A router of `/` and `/item/:id`, which draws "home" and "item `id`";
/// [onItem] gets the id each time the item route builds.
GoRouter linkRouter({void Function(String id)? onItem}) => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) =>
          const Text('home', textDirection: TextDirection.ltr),
    ),
    GoRoute(
      path: '/item/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        onItem?.call(id);
        return Text('item $id', textDirection: TextDirection.ltr);
      },
    ),
  ],
);

/// Lets a replayed link travel to the router and draws its response.
Future<void> settleHandover(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}
