import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_glances/service_glances.dart';

const Instance _instance = Instance(
  id: 'test-glances',
  name: 'Test Glances',
  kind: ServiceKind.glances,
  localUrl: 'http://localhost:61209',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.userPass(username: '', password: ''),
);

const GlancesStats _stats = GlancesStats(
  cpu: GlancesCpu(
    physicalCores: 4,
    logicalCores: 8,
    totalUsage: 25,
    packageTemp: 55,
    cores: <GlancesCpuCore>[GlancesCpuCore(id: 0, usage: 20, temp: 50)],
  ),
  memory: GlancesMemory(percentage: 40, used: 4 * 1024 * 1024 * 1024, total: 16 * 1024 * 1024 * 1024),
  swap: GlancesSwap(percentage: 0, used: 0, total: 1024 * 1024 * 1024),
  network: <GlancesNetwork>[
    GlancesNetwork(interface: 'eth0', rxSpeed: 1024 * 1024, txSpeed: 512 * 1024),
  ],
  disks: <GlancesDisk>[
    GlancesDisk(path: '/', percentage: 55, used: 100, total: 200),
  ],
  uptime: GlancesUptime(days: 1, hours: 2, minutes: 3, seconds: 4, totalSeconds: 90000),
);

void main() {
  testWidgets('dashboard column caps centered at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          glancesStatsProvider(_instance)
              .overrideWith((Ref ref) async => _stats),
        ],
        child: const MaterialApp(home: GlancesHome(instance: _instance)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('System Uptime'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Rect uptime = tester.getRect(find.text('System Uptime'));
    // (1700 - 1100) / 2 = 300 of inset on each side.
    expect(uptime.left, greaterThan(200));
  });
}
