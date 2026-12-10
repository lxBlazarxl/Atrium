import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_seerr/service_seerr.dart';

const Instance _instance = Instance(
  id: 'test-seerr',
  name: 'Test Seerr',
  kind: ServiceKind.seerr,
  localUrl: 'http://localhost:5055',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

void main() {
  testWidgets('requests lay out side by side at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          seerrRequestsProvider(_instance).overrideWith(
            (Ref ref) async => const <SeerrRequest>[
              SeerrRequest(id: 1, status: 2),
              SeerrRequest(id: 2, status: 2),
              SeerrRequest(id: 3, status: 2),
            ],
          ),
          seerrMeProvider(_instance)
              .overrideWith((Ref ref) async => const SeerrUser()),
          seerrRequestCountsProvider(_instance)
              .overrideWith((Ref ref) async => const SeerrCounts(total: 3)),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SeerrHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Unknown Request #2'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('Unknown Request #1'));
    final Offset second = tester.getTopLeft(find.text('Unknown Request #2'));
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
          seerrRequestsProvider(_instance)
              .overrideWith((Ref ref) async => const <SeerrRequest>[]),
          seerrMeProvider(_instance)
              .overrideWith((Ref ref) async => const SeerrUser()),
          seerrRequestCountsProvider(_instance)
              .overrideWith((Ref ref) async => const SeerrCounts()),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SeerrHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();

    final TabBar tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.isScrollable, isTrue);
    expect(tabBar.tabAlignment, TabAlignment.start);
  });
}
