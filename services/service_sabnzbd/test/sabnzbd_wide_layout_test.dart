import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_sabnzbd/service_sabnzbd.dart';
import 'package:service_sabnzbd/src/models/sab_history.dart';

const Instance _instance = Instance(
  id: 'test-sab',
  name: 'Test SABnzbd',
  kind: ServiceKind.sabnzbd,
  localUrl: 'http://localhost:8080',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

const SabQueue _queue = SabQueue(
  status: 'Downloading',
  speed: '1.2 M',
  slots: <SabSlot>[
    SabSlot(
      nzoId: 'nzo1',
      filename: 'Alpha download with a fairly long filename',
      percentage: '42',
      mb: '100.0',
      timeleft: '0:05:00',
      status: 'Downloading',
    ),
    SabSlot(
      nzoId: 'nzo2',
      filename: 'Beta download',
      percentage: '10',
      mb: '50.0',
      timeleft: '0:20:00',
      status: 'Downloading',
    ),
  ],
);

const SabHistory _history = SabHistory(
  slots: <SabHistorySlot>[
    SabHistorySlot(
      nzoId: 'h1',
      name: 'Done One',
      status: 'Completed',
      size: '1.2 GB',
      category: 'movies',
    ),
  ],
);

Future<void> _openWide(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1700, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        sabQueueProvider(_instance).overrideWith((Ref ref) async => _queue),
        sabHistoryProvider(_instance).overrideWith((Ref ref) async => _history),
        sabnzbdApiProvider(_instance).overrideWith((Ref ref) async {
          throw Exception('offline in test');
        }),
      ],
      child: const MaterialApp(home: SabnzbdHome(instance: _instance)),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('queue slots lay out in two columns at wide width',
      (WidgetTester tester) async {
    await _openWide(tester);

    expect(find.text('Beta download'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first =
        tester.getTopLeft(find.text('Alpha download with a fairly long filename'));
    final Offset second = tester.getTopLeft(find.text('Beta download'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('tab bar hugs the left edge at wide width',
      (WidgetTester tester) async {
    await _openWide(tester);

    final TabBar tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.isScrollable, isTrue);
    expect(tabBar.tabAlignment, TabAlignment.start);
  });

  testWidgets('history cards stay within the centered readable width',
      (WidgetTester tester) async {
    await _openWide(tester);
    await tester.tap(find.text('History'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('Done One'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Centered cap: the card does not reach either window edge.
    final Rect card = tester.getRect(find.text('Done One'));
    expect(card.left, greaterThan(200));
  });
}
