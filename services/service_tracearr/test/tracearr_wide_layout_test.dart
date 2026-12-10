import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_tracearr/service_tracearr.dart';

const Instance _instance = Instance(
  id: 'test-tracearr',
  name: 'Test Tracearr',
  kind: ServiceKind.tracearr,
  localUrl: 'https://tr.example.com',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'dummy'),
);

void main() {
  testWidgets('wide TracearrHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        retry: (int _, Object __) => null,
        overrides: <Override>[
          tracearrStreamsProvider(_instance)
              .overrideWith((Ref ref) async => const <TracearrStream>[]),
          tracearrViolationsProvider(_instance)
              .overrideWith((Ref ref) async => const <TracearrViolationItem>[]),
        ],
        child: const MaterialApp(home: TracearrHomeScreen(instance: _instance)),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
