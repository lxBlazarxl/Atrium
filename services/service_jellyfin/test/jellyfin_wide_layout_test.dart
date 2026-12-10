import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_jellyfin/service_jellyfin.dart';

const Instance _instance = Instance(
  id: 'test-jellyfin',
  name: 'Test Jellyfin',
  kind: ServiceKind.jellyfin,
  localUrl: 'http://localhost:8096',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.userPass(username: 'u', password: 'p'),
);

const JellyfinView _view =
    JellyfinView(id: 'movies', name: 'Movies', collectionType: 'movies');

const List<JellyfinItem> _items = <JellyfinItem>[
  JellyfinItem(id: '1', name: 'First Movie', type: 'Movie', productionYear: 2024),
  JellyfinItem(id: '2', name: 'Second Movie', type: 'Movie', productionYear: 2023),
  JellyfinItem(id: '3', name: 'Third Movie', type: 'Movie', productionYear: 2022),
];

void main() {
  testWidgets('list mode lays banner cards in two columns at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          jellyfinLibraryItemsProvider((_instance, _view))
              .overrideWith((Ref ref) async => _items),
          jellyfinClientProvider(_instance).overrideWith((Ref ref) async {
            throw Exception('offline in test');
          }),
          jellyfinViewModeProvider(_instance)
              .overrideWith((Ref ref) => JellyfinViewMode.list),
        ],
        child: const MaterialApp(
          home: JellyfinLibraryGrid(instance: _instance, view: _view),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Second Movie'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('First Movie'));
    final Offset second = tester.getTopLeft(find.text('Second Movie'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });
}
