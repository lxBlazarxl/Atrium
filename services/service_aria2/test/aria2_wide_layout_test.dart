import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_aria2/service_aria2.dart';

const Instance _instance = Instance(
  id: 'aria2-1',
  name: 'Home aria2',
  kind: ServiceKind.aria2,
  localUrl: 'http://aria2.local:6800/',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuthUserPass(username: '', password: ''),
);

const Aria2Snapshot _snapshot = Aria2Snapshot(
  stat: Aria2GlobalStat(
    downloadSpeed: 2097152,
    uploadSpeed: 102400,
    numActive: 2,
    numWaiting: 0,
  ),
  version: Aria2Version(
    version: '1.37.0',
    enabledFeatures: <String>['BitTorrent'],
  ),
  active: <Aria2Download>[
    Aria2Download(
      gid: 'gid-1',
      status: 'active',
      totalLength: 104857600,
      completedLength: 52428800,
      downloadSpeed: 2097152,
      files: <Aria2File>[
        Aria2File(index: 1, path: '/downloads/debian.iso', length: 104857600),
      ],
    ),
    Aria2Download(
      gid: 'gid-2',
      status: 'active',
      totalLength: 204800000,
      completedLength: 102400000,
      downloadSpeed: 1048576,
      files: <Aria2File>[
        Aria2File(index: 1, path: '/downloads/arch.iso', length: 204800000),
      ],
    ),
  ],
  waiting: <Aria2Download>[],
  stopped: <Aria2Download>[],
);

Future<void> _openWide(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1700, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        aria2SnapshotProvider(_instance).overrideWith((Ref ref) => _snapshot),
        aria2GlobalOptionsProvider(_instance)
            .overrideWith((Ref ref) => const <String, String>{}),
      ],
      child: const MaterialApp(home: Aria2Home(instance: _instance)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('downloads lay out in two columns at wide width',
      (WidgetTester tester) async {
    await _openWide(tester);

    expect(find.text('arch.iso'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('debian.iso'));
    final Offset second = tester.getTopLeft(find.text('arch.iso'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('wide Aria2Home uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    await _openWide(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
