import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_myspeed/service_myspeed.dart';

class _FakeHistoryNotifier extends MySpeedHistoryNotifier {
  _FakeHistoryNotifier(super.instance, this.tests);

  final List<MySpeedTest> tests;

  @override
  Future<List<MySpeedTest>> build() async => tests;

  @override
  Future<void> fetchDiff() async {}

  @override
  Future<void> reload() async {}
}

const Instance _instance = Instance(
  id: 'test-myspeed',
  name: 'MySpeed Test',
  kind: ServiceKind.myspeed,
  localUrl: 'http://localhost:5216',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: ''),
);

void main() {
  testWidgets('wide MySpeedHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final List<MySpeedTest> sampleTests = <MySpeedTest>[
      MySpeedTest(
        id: '1',
        download: 320.5,
        upload: 45.2,
        ping: 12.0,
        createdAt: DateTime.now(),
        server: 'Local ISP',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          myspeedStatusProvider(_instance)
              .overrideWith((Ref ref) async => const MySpeedStatus(isRunning: false)),
          myspeed24HourTestsProvider(_instance)
              .overrideWith((Ref ref) async => sampleTests),
          myspeedHistoryProvider(_instance)
              .overrideWith(() => _FakeHistoryNotifier(_instance, sampleTests)),
          myspeedConfigProvider(_instance).overrideWith(
            (Ref ref) async => const MySpeedConfig(
              entries: <String, dynamic>{'cron': '0 * * * *'},
              cron: '0 * * * *',
              provider: 'ookla',
            ),
          ),
          myspeedStorageProvider(_instance).overrideWith(
            (Ref ref) async => const MySpeedStorage(size: 1048576, testCount: 42),
          ),
        ],
        child: const MaterialApp(home: MySpeedHome(instance: _instance)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Execution status'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
