import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_technitium/service_technitium.dart';

import 'support/technitium_test_instance.dart';

class _NoopActions extends TechnitiumActions {
  _NoopActions(super.ref, super.instance);

  @override
  Future<void> addBlockedZone(String domain) async {}
}

void main() {
  testWidgets('wide shell uses a rail with centered capped content',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final TechnitiumStatus status = TechnitiumStatus(
      version: '13.0.0',
      isBlockingEnabled: true,
      readAt: DateTime.now(),
    );
    const TechnitiumStats stats = TechnitiumStats(
      totalQueries: 1250,
      blockedQueries: 250,
      cachedQueries: 400,
      clientsCount: 3,
      topClients: <TechnitiumTopItem>[
        TechnitiumTopItem(name: '192.168.1.100', hits: 500),
      ],
      topDomains: <TechnitiumTopItem>[
        TechnitiumTopItem(name: 'google.com', hits: 300),
      ],
      topBlockedDomains: <TechnitiumTopItem>[
        TechnitiumTopItem(name: 'ads.example.com', hits: 150),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          technitiumStatusProvider(technitiumTestInstance)
              .overrideWith((_) async => status),
          technitiumStatsProvider(technitiumTestInstance)
              .overrideWith((_) async => stats),
          technitiumSettingsProvider(technitiumTestInstance)
              .overrideWith((_) async => const TechnitiumSettings()),
          technitiumActionsProvider(technitiumTestInstance).overrideWith(
            (Ref ref) => _NoopActions(ref, technitiumTestInstance),
          ),
        ],
        child: const MaterialApp(
          home: TechnitiumShell(instance: technitiumTestInstance),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Total Queries'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Rail (80) + divider, then the capped column inset within the pane.
    final Rect title = tester.getRect(find.text('Total Queries'));
    expect(title.left, greaterThan(200));
  });
}
