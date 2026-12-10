import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_beszel/service_beszel.dart';
import 'package:service_beszel/src/models/beszel_system.dart';

const Instance _instance = Instance(
  id: 'test-beszel',
  name: 'Test Beszel',
  kind: ServiceKind.beszel,
  localUrl: 'http://localhost:8090',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.userPass(username: 'u', password: 'p'),
);

void main() {
  testWidgets('system cards lay out side by side at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          beszelSystemsProvider(_instance).overrideWith(
            (Ref ref) async => const <BeszelSystem>[
              BeszelSystem(id: '1', name: 'Alpha Server', host: 'alpha.local', status: 'up'),
              BeszelSystem(id: '2', name: 'Beta Server', host: 'beta.local', status: 'up'),
            ],
          ),
          beszelSystemStatsProvider((
            instance: _instance,
            systemId: '1',
            chartTime: ChartTime.hour1,
          )).overrideWith((Ref ref) async => const <BeszelStats>[]),
          beszelSystemStatsProvider((
            instance: _instance,
            systemId: '2',
            chartTime: ChartTime.hour1,
          )).overrideWith((Ref ref) async => const <BeszelStats>[]),
        ],
        child: const MaterialApp(
          home: Scaffold(body: BeszelHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Beta Server'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('Alpha Server'));
    final Offset second = tester.getTopLeft(find.text('Beta Server'));
    expect((first.dy - second.dy).abs(), lessThan(60));
    expect(first.dx, isNot(second.dx));
  });
}
