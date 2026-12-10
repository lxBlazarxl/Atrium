import 'package:core_models/core_models.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_qbittorrent/service_qbittorrent.dart';

import 'support/qbit_fixtures.dart';

const Instance _instance = Instance(
  id: 'test-qbit',
  name: 'Test qBittorrent',
  kind: ServiceKind.qbittorrent,
  localUrl: 'http://localhost',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

void main() {
  testWidgets('wide width lays torrent tiles out in a grid without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          qbitRawTorrentsProvider(_instance).overrideWith(
            (Ref ref) async => <QbitTorrent>[
              QbitTorrent.fromJson(
                torrentRowJson(
                  name: 'First torrent with a long name',
                  hash: 'aaaa',
                  state: 'downloading',
                  progress: 0.42,
                  dlspeed: 1024,
                  eta: 3600,
                ),
              ),
              QbitTorrent.fromJson(
                torrentRowJson(
                  name: 'Second torrent',
                  hash: 'bbbb',
                ),
              ),
            ],
          ),
          qbitTransferProvider(_instance)
              .overrideWith((Ref ref) async => const QbitTransferInfo()),
        ],
        child: MaterialApp(
          theme: AtriumTheme.light(null),
          home: const QbittorrentHome(instance: _instance),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Second torrent'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The second tile sits beside the first, not below it.
    final Offset first =
        tester.getTopLeft(find.text('First torrent with a long name'));
    final Offset second = tester.getTopLeft(find.text('Second torrent'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });
}
