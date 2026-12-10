import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_rtorrent/service_rtorrent.dart';

import 'support/rt_fixtures.dart';
import 'support/rt_harness.dart';

void main() {
  testWidgets('torrents lay out in two columns at wide width',
      (WidgetTester tester) async {
    await pumpRt(
      tester,
      const RtorrentHome(instance: rtInstance),
      size: const Size(1700, 1000),
      textScale: 1.3,
      overrides: rtOverrides(
        torrents: <RtorrentTorrent>[
          rtTorrent(name: 'Alpha torrent', down: 2048),
          rtSeeding(name: 'Beta torrent', up: 1024),
        ],
      ),
    );

    expect(find.text('Beta torrent'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('Alpha torrent'));
    final Offset second = tester.getTopLeft(find.text('Beta torrent'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('wide RtorrentHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    await pumpRt(
      tester,
      const RtorrentHome(instance: rtInstance),
      size: const Size(1700, 1000),
      overrides: rtOverrides(
        torrents: <RtorrentTorrent>[rtSeeding(name: 'ubuntu')],
      ),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
