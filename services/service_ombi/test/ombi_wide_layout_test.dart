import 'package:core_networking/core_networking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_ombi/service_ombi.dart';

import 'support/fake_ombi.dart';
import 'support/ombi_fixtures.dart';
import 'support/ombi_test_instance.dart';
import 'support/pump.dart';

String _movies(String filter) =>
    '/api/v2/Requests/movie/${filter}25/0/requestedDate/desc';

void main() {
  late FakeOmbi fake;

  setUp(() {
    fake = FakeOmbi()
      ..on('GET', '/api/v1/Lidarr/enabled', false)
      ..on('GET', '/api/v1/Request/count', countsJson)
      ..onCounts('movie', all: 4, pending: 2, processing: 2, available: 1)
      ..on(
        'GET',
        _movies('pending/'),
        pageJson(<Map<String, dynamic>>[
          movieRequestJson(),
          movieRequestJson(id: 12),
        ]),
      );
  });

  Future<void> openWide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        retry: (int _, Object __) => null,
        overrides: <Override>[
          instanceDioProvider(ombiTestInstance)
              .overrideWith((Ref ref) async => fakeOmbiDio(fake)),
        ],
        child: const MaterialApp(home: OmbiHome(instance: ombiTestInstance)),
      ),
    );
    await settle(tester, frames: 10);
  }

  testWidgets('request cards lay out side by side at wide width',
      (WidgetTester tester) async {
    await openWide(tester);

    expect(find.byType(OmbiRequestCard), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    final Offset first =
        tester.getCenter(find.byType(OmbiRequestCard).at(0));
    final Offset second =
        tester.getCenter(find.byType(OmbiRequestCard).at(1));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
  });

  testWidgets('wide OmbiHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    await openWide(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
