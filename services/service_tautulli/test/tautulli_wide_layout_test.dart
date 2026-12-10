import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_tautulli/service_tautulli.dart';

const Instance _instance = Instance(
  id: 'test-tautulli',
  name: 'Test Tautulli',
  kind: ServiceKind.tautulli,
  localUrl: 'http://localhost:8181',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

const TautulliActivity _activity = TautulliActivity(
  streamCount: 2,
  sessions: <TautulliSession>[
    TautulliSession(
      sessionKey: '1',
      friendlyName: 'alice',
      fullTitle: 'Alpha Movie',
      state: 'playing',
      progressPercent: 40,
    ),
    TautulliSession(
      sessionKey: '2',
      friendlyName: 'bob',
      fullTitle: 'Beta Movie',
      state: 'playing',
      progressPercent: 70,
    ),
  ],
);

void main() {
  testWidgets('session cards lay out side by side at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          tautulliActivityProvider(_instance)
              .overrideWith((Ref ref) async => _activity),
          tautulliApiProvider(_instance).overrideWith((Ref ref) async {
            throw Exception('offline in test');
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: TautulliHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Beta Movie'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('Alpha Movie'));
    final Offset second = tester.getTopLeft(find.text('Beta Movie'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('tab bar hugs the left edge at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          tautulliActivityProvider(_instance)
              .overrideWith((Ref ref) async => _activity),
          tautulliApiProvider(_instance).overrideWith((Ref ref) async {
            throw Exception('offline in test');
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: TautulliHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();

    final TabBar tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.isScrollable, isTrue);
    expect(tabBar.tabAlignment, TabAlignment.start);
  });
}
