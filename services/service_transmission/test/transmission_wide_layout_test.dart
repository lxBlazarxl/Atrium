import 'package:core_networking/core_networking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_transmission/service_transmission.dart';

import 'support/fake_transmission.dart';
import 'support/pump.dart';
import 'support/transmission_fixtures.dart';
import 'support/transmission_test_instance.dart';

void main() {
  Future<void> openWide(WidgetTester tester, FakeTransmission fake) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          instanceDioProvider(transmissionTestInstance)
              .overrideWith((Ref ref) async => fakeTransmissionDio(fake)),
        ],
        child: const MaterialApp(
          home: TransmissionHome(instance: transmissionTestInstance),
        ),
      ),
    );
    await settle(tester);
  }

  FakeTransmission twoTorrents() => FakeTransmission()
    ..on('session-get', sessionJson())
    ..on('session-stats', statsJson())
    ..on('torrent-get', <String, Object?>{
      'torrents': <Map<String, dynamic>>[
        torrentJson(hash: 'a', name: 'Alpha'),
        torrentJson(hash: 'b', name: 'Beta', status: 6, percentDone: 1),
      ],
    });

  testWidgets('torrents lay out in two columns at wide width',
      (WidgetTester tester) async {
    await openWide(tester, twoTorrents());

    expect(find.text('Beta'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('Alpha'));
    final Offset second = tester.getTopLeft(find.text('Beta'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('wide TransmissionHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    await openWide(tester, twoTorrents());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
