import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_speedtest_tracker/service_speedtest_tracker.dart';

const Instance _instance = Instance(
  id: 'test-speedtest',
  name: 'Test Speedtest Tracker',
  kind: ServiceKind.speedtestTracker,
  localUrl: 'http://localhost:8080',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

final SpeedtestResult _result = SpeedtestResult(
  id: 1,
  status: SpeedtestResultStatus.completed,
  downloadBitsPerSecond: 900000000,
  uploadBitsPerSecond: 100000000,
  measuredAt: DateTime.utc(2026, 7, 21),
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
          speedtestOverviewProvider(_instance).overrideWith(
            (Ref ref) async => SpeedtestOverview(
              latestAny: _result,
              completedResults: <SpeedtestResult>[_result],
            ),
          ),
          speedtestHistoryProvider((
            instance: _instance,
            page: 1,
            pageSize: 25,
          ),).overrideWith(
            (Ref ref) async => SpeedtestResultsPage(
              results: <SpeedtestResult>[_result],
              page: 1,
              hasMore: false,
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SpeedtestTrackerHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Latest result'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Rect title = tester.getRect(find.text('Latest result'));
    // (1700 - 1100) / 2 = 300 of inset on each side.
    expect(title.left, greaterThan(200));
  });
}
