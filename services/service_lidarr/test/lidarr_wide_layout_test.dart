import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_lidarr/service_lidarr.dart';

const Instance _instance = Instance(
  id: 'test-lidarr',
  name: 'Test Lidarr',
  kind: ServiceKind.lidarr,
  localUrl: 'http://localhost:8686',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'k'),
);

const List<ArtistResource> _artists = <ArtistResource>[
  ArtistResource(id: 1, artistName: 'First Artist'),
  ArtistResource(id: 2, artistName: 'Second Artist'),
  ArtistResource(id: 3, artistName: 'Third Artist'),
];

class _ListModeNotifier extends LidarrViewModeNotifier {
  _ListModeNotifier(super.instance);

  @override
  LidarrViewMode build() => LidarrViewMode.list;
}

ProviderScope _scope({required Widget child}) => ProviderScope(
      overrides: <Override>[
        lidarrArtistsProvider(_instance)
            .overrideWith((Ref ref) async => _artists),
        lidarrViewModeProvider(_instance)
            .overrideWith(() => _ListModeNotifier(_instance)),
      ],
      child: MaterialApp(home: child),
    );

void main() {
  testWidgets('list mode lays artist cards in two columns at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_scope(child: const ArtistsTab(instance: _instance)));
    await tester.pump();
    await tester.pump();

    expect(find.text('Second Artist'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Offset first = tester.getTopLeft(find.text('First Artist'));
    final Offset second = tester.getTopLeft(find.text('Second Artist'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('wide LidarrHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_scope(child: const LidarrHome(instance: _instance)));
    await tester.pump();
    await tester.pump();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
