import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_gluetun/service_gluetun.dart';

const Instance _instance = Instance(
  id: 'gluetun',
  name: 'Gluetun',
  kind: ServiceKind.gluetun,
  localUrl: 'http://gluetun.test',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

void main() {
  testWidgets('card column caps centered at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          gluetunVpnStatusProvider(_instance).overrideWith(
            (Ref ref) async => const GluetunVpnStatus(status: 'running'),
          ),
          gluetunPublicIpProvider(_instance)
              .overrideWith((Ref ref) async => null),
          gluetunPortForwardProvider(_instance)
              .overrideWith((Ref ref) async => null),
          gluetunDnsStatusProvider(_instance).overrideWith(
            (Ref ref) async => const GluetunDnsStatus(status: 'running'),
          ),
          gluetunUpdaterStatusProvider(_instance).overrideWith(
            (Ref ref) async => const GluetunUpdaterStatus(status: 'stopped'),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: GluetunHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('VPN Status'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Rect title = tester.getRect(find.text('VPN Status'));
    // (1700 - 1100) / 2 = 300 of inset on each side.
    expect(title.left, greaterThan(200));
  });
}
