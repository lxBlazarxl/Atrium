import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_radarr/service_radarr.dart';
import 'package:service_radarr/src/home/movies_tab.dart';

const Instance _instance = Instance(
  id: 'test-radarr',
  name: 'Test Radarr',
  kind: ServiceKind.radarr,
  localUrl: 'http://localhost:7878',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

const List<RadarrMovie> _movies = <RadarrMovie>[
  RadarrMovie(id: 1, title: 'First Movie', year: 2024),
  RadarrMovie(id: 2, title: 'Second Movie', year: 2023),
  RadarrMovie(id: 3, title: 'Third Movie', year: 2022),
];

class _ListModeNotifier extends RadarrViewModeNotifier {
  _ListModeNotifier(super.instance);

  @override
  RadarrViewMode build() => RadarrViewMode.list;
}

ProviderScope _scope({required Widget child}) => ProviderScope(
      overrides: <Override>[
        radarrFilteredMoviesProvider(_instance).overrideWith(
          (Ref ref) => const AsyncValue<List<RadarrMovie>>.data(_movies),
        ),
        radarrViewModeProvider(_instance)
            .overrideWith(() => _ListModeNotifier(_instance)),
        radarrApiProvider(_instance).overrideWith((Ref ref) async {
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

    await tester.pumpWidget(_scope(child: const MoviesTab(instance: _instance)));
    await tester.pump();
    await tester.pump();

    expect(find.text('Second Movie'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('First Movie'));
    final Offset second = tester.getTopLeft(find.text('Second Movie'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('wide RadarrHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_scope(child: const RadarrHome(instance: _instance)));
    await tester.pump();
    await tester.pump();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
