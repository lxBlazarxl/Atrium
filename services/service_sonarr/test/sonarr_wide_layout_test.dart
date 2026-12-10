import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_sonarr/service_sonarr.dart';
import 'package:service_sonarr/src/home/series_tab.dart';

const Instance _instance = Instance(
  id: 'test-sonarr',
  name: 'Test Sonarr',
  kind: ServiceKind.sonarr,
  localUrl: 'http://localhost:8989',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

const List<SonarrSeries> _series = <SonarrSeries>[
  SonarrSeries(id: 1, title: 'First Series', tvdbId: 1, year: 2024),
  SonarrSeries(id: 2, title: 'Second Series', tvdbId: 2, year: 2023),
  SonarrSeries(id: 3, title: 'Third Series', tvdbId: 3, year: 2022),
];

class _ListModeNotifier extends SonarrViewModeNotifier {
  _ListModeNotifier(super.instance);

  @override
  SonarrViewMode build() => SonarrViewMode.list;
}

ProviderScope _scope({required Widget child}) => ProviderScope(
      overrides: <Override>[
        sonarrFilteredSeriesProvider(_instance).overrideWith(
          (Ref ref) => const AsyncValue<List<SonarrSeries>>.data(_series),
        ),
        sonarrViewModeProvider(_instance)
            .overrideWith(() => _ListModeNotifier(_instance)),
        sonarrApiProvider(_instance).overrideWith((Ref ref) async {
          throw Exception('offline in test');
        }),
      ],
      child: MaterialApp(home: child),
    );

void main() {
  testWidgets('list mode lays banner cards in two columns at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_scope(child: const SeriesTab(instance: _instance)));
    await tester.pump();
    await tester.pump();

    expect(find.text('Second Series'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('First Series'));
    final Offset second = tester.getTopLeft(find.text('Second Series'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('wide SonarrHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_scope(child: const SonarrHome(instance: _instance)));
    await tester.pump();
    await tester.pump();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
