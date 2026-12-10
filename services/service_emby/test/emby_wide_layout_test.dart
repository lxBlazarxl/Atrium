import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_emby/service_emby.dart';

const Instance _instance = Instance(
  id: 'test-emby',
  name: 'Test Emby',
  kind: ServiceKind.emby,
  localUrl: 'http://localhost:8096',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.userPass(username: 'u', password: 'p'),
);

const EmbyView _view =
    EmbyView(id: 'movies', name: 'Movies', collectionType: 'movies');

const List<EmbyItem> _items = <EmbyItem>[
  EmbyItem(id: '1', name: 'First Movie', type: 'Movie', productionYear: 2024),
  EmbyItem(id: '2', name: 'Second Movie', type: 'Movie', productionYear: 2023),
  EmbyItem(id: '3', name: 'Third Movie', type: 'Movie', productionYear: 2022),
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
          embyLibraryItemsProvider((_instance, _view))
              .overrideWith((Ref ref) async => _items),
          embyClientProvider(_instance).overrideWith((Ref ref) async {
            throw Exception('offline in test');
          }),
          embyViewModeProvider(_instance)
              .overrideWith((Ref ref) => EmbyViewMode.list),
        ],
        child: const MaterialApp(
          home: EmbyLibraryGrid(instance: _instance, view: _view),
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
