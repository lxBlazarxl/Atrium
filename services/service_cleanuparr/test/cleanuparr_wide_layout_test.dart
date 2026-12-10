import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_cleanuparr/service_cleanuparr.dart';

const Instance _instance = Instance(
  id: 'cleanuparr-1',
  name: 'Home Cleanuparr',
  kind: ServiceKind.cleanuparr,
  localUrl: 'http://cleanuparr.local:11011/',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuthApiKey(apiKey: 'cleanuparr-secret-key'),
);

void main() {
  testWidgets('wide CleanuparrHome uses a rail with capped content',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          cleanuparrStatusProvider(_instance).overrideWith(
            (Ref ref) => const CleanuparrStatus(
              version: '2.4.0',
              appName: 'Cleanuparr',
              memoryUsageMB: 128.0,
            ),
          ),
          cleanuparrStatsProvider(_instance)
              .overrideWith((Ref ref) => const CleanuparrStats(hours: 168)),
          cleanuparrJobsProvider(_instance)
              .overrideWith((Ref ref) => const <CleanuparrJob>[]),
          cleanuparrStrikesProvider(_instance)
              .overrideWith((Ref ref) => const <CleanuparrStrikeItem>[]),
          cleanuparrActiveStrikesCountProvider(_instance)
              .overrideWith((Ref ref) => 1),
          cleanuparrEventsProvider(_instance)
              .overrideWith((Ref ref) => const <CleanuparrEvent>[]),
        ],
        child: const MaterialApp(home: CleanuparrHome(instance: _instance)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Cleanuparr'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Rect title = tester.getRect(find.text('Cleanuparr'));
    expect(title.left, greaterThan(200));
  });
}
