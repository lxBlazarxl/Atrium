import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_prowlarr/service_prowlarr.dart';

import 'support/prowlarr_test_instance.dart';

void main() {
  Future<void> openWide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          prowlarrIndexersProvider(prowlarrTestInstance).overrideWith(
            (Ref ref) async => const <ProwlarrIndexer>[
              ProwlarrIndexer(
                id: 1,
                name: 'Alpha Indexer',
                enable: true,
                protocol: 'torrent',
              ),
              ProwlarrIndexer(
                id: 2,
                name: 'Beta Indexer',
                protocol: 'usenet',
              ),
            ],
          ),
          prowlarrStatsByIdProvider(prowlarrTestInstance)
              .overrideWith((Ref ref) async => const <int, ProwlarrIndexerStat>{}),
        ],
        child: const MaterialApp(
          home: ProwlarrHome(instance: prowlarrTestInstance),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('indexer cards lay out side by side at wide width',
      (WidgetTester tester) async {
    await openWide(tester);

    expect(find.text('Beta Indexer'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('Alpha Indexer'));
    final Offset second = tester.getTopLeft(find.text('Beta Indexer'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('tab bar hugs the left edge at wide width',
      (WidgetTester tester) async {
    await openWide(tester);

    final TabBar tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.isScrollable, isTrue);
    expect(tabBar.tabAlignment, TabAlignment.start);
  });
}
