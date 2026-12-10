import 'package:core_networking/core_networking.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_navidrome/service_navidrome.dart';

import 'support/fake_navidrome.dart';

void main() {
  late FakeNavidrome fake;

  setUp(() => fake = FakeNavidrome());

  Future<void> openWide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    fake.on('getAlbumList2', <String, dynamic>{
      'albumList2': <String, dynamic>{
        'album': <Object>[
          (albumJson(id: '1', name: 'First Album')['album'] as Map),
          (albumJson(id: '2', name: 'Second Album')['album'] as Map),
          (albumJson(id: '3', name: 'Third Album')['album'] as Map),
        ],
      },
    });

    await tester.pumpWidget(
      ProviderScope(
        retry: (int _, Object __) => null,
        overrides: <Override>[
          instanceDioProvider(navidromeTestInstance)
              .overrideWith((Ref ref) async => fakeNavidromeDio(fake)),
        ],
        child: MaterialApp(
          theme: AtriumTheme.light(null),
          home: const NavidromeHome(instance: navidromeTestInstance),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('albums lay out in many columns at wide width',
      (WidgetTester tester) async {
    await openWide(tester);

    expect(find.text('Second Album'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // More than the phone layout's two columns: the second album sits
    // beside the first, well inside the window's width.
    final Offset first = tester.getTopLeft(find.text('First Album'));
    final Offset second = tester.getTopLeft(find.text('Second Album'));
    expect((first.dy - second.dy).abs(), lessThan(40));
    expect(first.dx, isNot(second.dx));
    expect(second.dx, lessThan(900));
  });

  testWidgets('wide NavidromeHome uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    await openWide(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
