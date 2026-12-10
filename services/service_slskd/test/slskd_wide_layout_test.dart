import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_slskd/service_slskd.dart';

const Instance _instance = Instance(
  id: 'slskd-1',
  name: 'Home slskd',
  kind: ServiceKind.slskd,
  localUrl: 'http://slskd.local:5030/',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuthApiKey(apiKey: 'secret-key'),
);

void main() {
  testWidgets('wide SlskdHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          slskdDownloadsProvider(_instance).overrideWith((Ref ref) => []),
          slskdUploadsProvider(_instance).overrideWith((Ref ref) => []),
          slskdApplicationStateProvider(_instance).overrideWith(
            (Ref ref) => SlskdApplicationState.fromJson({
              'server': {'isLoggedIn': true, 'state': 'Connected'},
            }),
          ),
        ],
        child: const MaterialApp(home: SlskdHome(instance: _instance)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('No transfers in queue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
