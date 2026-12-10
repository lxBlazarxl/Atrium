import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_nzbget/service_nzbget.dart';

Instance _instance() => const Instance(
      id: 'n1',
      name: 'NZBGet',
      kind: ServiceKind.nzbget,
      localUrl: 'http://localhost:6789',
      externalUrl: '',
      urlMode: UrlMode.auto,
      auth: InstanceAuth.userPass(username: 'nzbget', password: 'pass'),
    );

void main() {
  Future<void> openWide(WidgetTester tester, Instance instance) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          nzbgetQueueProvider(instance).overrideWith(
            (Ref ref) => Future<List<NzbgetGroup>>.value(<NzbgetGroup>[
              const NzbgetGroup(
                nzbId: 1,
                name: 'Linux.ISO',
                status: 'DOWNLOADING',
                fileSizeMb: 1000,
                remainingSizeMb: 400,
                downloadedSizeMb: 600,
              ),
            ]),
          ),
          nzbgetStatusProvider(instance).overrideWith(
            (Ref ref) => Future<NzbgetStatus>.value(
              const NzbgetStatus(downloadRate: 2 * 1024 * 1024),
            ),
          ),
          nzbgetHistoryProvider(instance).overrideWith(
            (Ref ref) =>
                Future<List<NzbgetHistoryEntry>>.value(<NzbgetHistoryEntry>[
              const NzbgetHistoryEntry(
                nzbId: 2,
                name: 'Done.Download',
                status: 'SUCCESS/PAR',
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(body: NzbgetHome(instance: instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('queue caps at a centered readable width at wide widths',
      (WidgetTester tester) async {
    final Instance instance = _instance();
    await openWide(tester, instance);

    expect(find.text('Linux.ISO'), findsOneWidget);
    // Drag handles stay: the queue is still the reorderable list, just not
    // stretched edge to edge.
    expect(find.byIcon(Icons.drag_handle), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Rect card = tester.getRect(find.text('Linux.ISO'));
    expect(card.left, greaterThan(200));
  });

  testWidgets('tab bar hugs the left edge at wide width',
      (WidgetTester tester) async {
    final Instance instance = _instance();
    await openWide(tester, instance);

    final TabBar tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.isScrollable, isTrue);
    expect(tabBar.tabAlignment, TabAlignment.start);
  });

  testWidgets('history entries also cap at the centered width',
      (WidgetTester tester) async {
    final Instance instance = _instance();
    await openWide(tester, instance);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Done.Download'), findsOneWidget);
    final Rect entry = tester.getRect(find.text('Done.Download'));
    expect(entry.left, greaterThan(200));
  });
}
