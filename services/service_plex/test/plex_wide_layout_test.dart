import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_plex/service_plex.dart';

const Instance _instance = Instance(
  id: 'test-plex',
  name: 'Test Plex',
  kind: ServiceKind.plex,
  localUrl: 'http://localhost:32400',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.plexToken(token: 'k'),
);

const PlexLibrary _library = PlexLibrary(key: '1', title: 'Movies', type: 'movie');

const PlexMetadata _heroItem = PlexMetadata(
  ratingKey: '42',
  title: 'Hero Movie',
  type: 'movie',
  year: 2024,
);

void main() {
  testWidgets('featured hero grows toward the width cap at wide widths',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          plexLibrariesProvider(_instance)
              .overrideWith((Ref ref) async => const <PlexLibrary>[_library]),
          plexOnDeckProvider(_instance)
              .overrideWith((Ref ref) async => const <PlexMetadata>[_heroItem]),
          plexRecentlyAddedProvider(_instance)
              .overrideWith((Ref ref) async => const <PlexMetadata>[]),
          plexSessionsProvider(_instance)
              .overrideWith((Ref ref) async => const <PlexSession>[]),
          plexItemsProvider((_instance, _library.key))
              .overrideWith((Ref ref) async => const <PlexMetadata>[]),
          plexApiProvider(_instance).overrideWith((Ref ref) async {
            throw Exception('offline in test');
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PlexHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // The hero title plus the same item in the Continue Watching row below.
    expect(find.text('Hero Movie'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);

    final Size heroSize = tester.getSize(
      find.ancestor(
        of: find.text('Hero Movie').first,
        matching: find.byType(ClipRRect),
      ).first,
    );
    // 1700 wide -> banner height is width-scaled and capped at 420,
    // well above the 230 phone height.
    expect(heroSize.height, 420.0);
  });
}
