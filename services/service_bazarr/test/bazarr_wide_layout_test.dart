import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_bazarr/service_bazarr.dart';
import 'package:service_bazarr/src/bazarr_movies_tab.dart';

const Instance _instance = Instance(
  id: 'test-bazarr',
  name: 'Test Bazarr',
  kind: ServiceKind.bazarr,
  localUrl: 'http://localhost:6767',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

void main() {
  testWidgets('movie cards lay out side by side at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          bazarrMoviesProvider(_instance).overrideWith(
            (Ref ref) async => const <BazarrMovie>[
              BazarrMovie(radarrId: 1, title: 'Alpha Movie', year: 2024),
              BazarrMovie(radarrId: 2, title: 'Beta Movie', year: 2023),
            ],
          ),
        ],
        child: const MaterialApp(home: BazarrMoviesTab(instance: _instance)),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Beta Movie (2023)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('Alpha Movie (2024)'));
    final Offset second = tester.getTopLeft(find.text('Beta Movie (2023)'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('narrow width keeps the single-column list',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(411, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          bazarrMoviesProvider(_instance).overrideWith(
            (Ref ref) async => const <BazarrMovie>[
              BazarrMovie(radarrId: 1, title: 'Alpha Movie', year: 2024),
              BazarrMovie(radarrId: 2, title: 'Beta Movie', year: 2023),
            ],
          ),
        ],
        child: const MaterialApp(home: BazarrMoviesTab(instance: _instance)),
      ),
    );
    await tester.pump();
    await tester.pump();

    final Offset first = tester.getTopLeft(find.text('Alpha Movie (2024)'));
    final Offset second = tester.getTopLeft(find.text('Beta Movie (2023)'));
    expect(second.dy, greaterThan(first.dy + 40));
  });
}
