import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_dashdot/service_dashdot.dart';

const Instance _instance = Instance(
  id: 'test-dashdot',
  name: 'Test Dashdot',
  kind: ServiceKind.dashdot,
  localUrl: 'http://localhost:8080',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.userPass(username: '', password: ''),
);

const DashdotInfo _info = DashdotInfo(
  os: DashdotOsInfo(distro: 'TestOS', release: '1', arch: 'x86_64', uptime: 3661),
  cpu: DashdotCpuInfo(cpuBrand: 'Test CPU', cores: 4, threads: 8, freq: 3.4),
);

void main() {
  Future<void> openWide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          dashdotInfoProvider(_instance)
              .overrideWith((Ref ref) async => _info),
        ],
        child: const MaterialApp(home: DashdotHome(instance: _instance)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets('live metrics column caps centered at wide width',
      (WidgetTester tester) async {
    await openWide(tester);

    // Tab label plus the ring card's title.
    expect(find.text('Live Metrics'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    final Rect title = tester.getRect(find.text('Live Metrics').last);
    // (1700 - 1100) / 2 = 300 of inset on each side.
    expect(title.left, greaterThan(200));
  });

  testWidgets('tab bar hugs the left edge at wide width',
      (WidgetTester tester) async {
    await openWide(tester);

    final TabBar tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.isScrollable, isTrue);
    expect(tabBar.tabAlignment, TabAlignment.start);
  });
}
