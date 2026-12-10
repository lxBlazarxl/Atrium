import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_unraid/service_unraid.dart';

const Instance _instance = Instance(
  id: 'test-unraid',
  name: 'Tower',
  kind: ServiceKind.unraid,
  localUrl: 'http://localhost',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

void main() {
  testWidgets('wide UnraidHome uses a rail with capped content',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          unraidSystemInfoProvider(_instance)
              .overrideWith((Ref ref) async => const UnraidSystemInfo()),
          unraidArrayProvider(_instance).overrideWith(
            (Ref ref) async => const UnraidArray(
              state: 'STARTED',
              totalKb: 12683477,
              usedKb: 4195725,
              disks: <UnraidDisk>[
                UnraidDisk(
                  name: 'disk1',
                  type: 'DATA',
                  sizeKb: 5242848,
                  status: 'DISK_OK',
                  temp: 31,
                  fsSizeKb: 5301567,
                  fsUsedKb: 3986469,
                  fsFreeKb: 1315099,
                ),
              ],
            ),
          ),
          unraidContainersProvider(_instance)
              .overrideWith((Ref ref) async => const <UnraidContainer>[]),
          unraidMetricsProvider(_instance)
              .overrideWith((Ref ref) async => const UnraidMetrics()),
          unraidVmsProvider(_instance)
              .overrideWith((Ref ref) async => const UnraidVmList(enabled: false)),
        ],
        child: const MaterialApp(home: UnraidHome(instance: _instance)),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    // Stat box + disk list both name the disk.
    expect(find.text('disk1'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);

    // Rail + divider, then the capped column inset within the pane.
    final Rect disk = tester.getRect(find.text('disk1').last);
    expect(disk.left, greaterThan(200));
  });
}
