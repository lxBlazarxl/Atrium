import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_deluge/service_deluge.dart';

const Instance testInstance = Instance(
  id: 'deluge-1',
  name: 'Home Deluge',
  kind: ServiceKind.deluge,
  localUrl: 'http://deluge.local:8112/',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuthUserPass(username: '', password: ''),
);

const List<DelugeTorrent> torrents = <DelugeTorrent>[
  DelugeTorrent(
    id: 'a',
    name: 'A very long torrent name that wraps over two lines in a card',
    state: 'Downloading',
    progress: 40,
    downloadRate: 2048,
    uploadRate: 512,
    totalWanted: 1000000,
  ),
  DelugeTorrent(
    id: 'b',
    name: 'Finished ISO',
    state: 'Seeding',
    progress: 100,
    uploadRate: 1024,
    totalWanted: 2000000,
  ),
  DelugeTorrent(
    id: 'c',
    name: 'Paused download',
    state: 'Paused',
    progress: 10,
    totalWanted: 3000000,
  ),
];

Widget widePage() => ProviderScope(
      overrides: [
        delugeRawTorrentsProvider(testInstance).overrideWith((ref) => torrents),
        delugeFilterTreeProvider(testInstance).overrideWith(
          (ref) => const DelugeFilterTree(
            states: <DelugeFilterBucket>[
              DelugeFilterBucket(name: 'All', count: 3),
              DelugeFilterBucket(name: 'Downloading', count: 1),
              DelugeFilterBucket(name: 'Seeding', count: 1),
            ],
          ),
        ),
        delugeSessionStatusProvider(testInstance)
            .overrideWith((ref) => const DelugeSessionStatus()),
        delugeSessionPausedProvider(testInstance).overrideWith((ref) => false),
        delugeSpeedLimitsProvider(testInstance)
            .overrideWith((ref) => const DelugeSpeedLimits()),
        delugeFreeSpaceProvider(testInstance).overrideWith((ref) => 0),
      ],
      child: MaterialApp(
        home: const Scaffold(body: DelugeHome(instance: testInstance)),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
      ),
    );

void main() {
  testWidgets('wide width lays torrents out in a grid without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(widePage());
    await tester.pumpAndSettle();

    expect(find.text('Finished ISO'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Same row score: the first two cards sit side by side in the grid
    // (their titles share a baseline band rather than stacking).
    final Offset a = tester.getTopLeft(find.text('Finished ISO'));
    final Offset b = tester.getTopLeft(find.text('Paused download'));
    expect((a.dy - b.dy).abs(), lessThan(40));
    expect(a.dx, isNot(b.dx));
  });
}
