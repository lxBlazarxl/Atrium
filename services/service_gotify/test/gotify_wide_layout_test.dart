import 'package:core_models/core_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:service_gotify/service_gotify.dart';

const Instance _instance = Instance(
  id: 'gotify-1',
  name: 'Home Gotify',
  kind: ServiceKind.gotify,
  localUrl: 'http://gotify.local',
  externalUrl: '',
  urlMode: UrlMode.auto,
  auth: InstanceAuth.apiKey(apiKey: 'client-token'),
);

/// Serves a fixed feed instead of polling a server.
class _FixedFeed extends GotifyMessagesNotifier {
  _FixedFeed(super.key, this.feed);

  final GotifyMessageFeed feed;

  @override
  Future<GotifyMessageFeed> build() async => feed;
}

void main() {
  testWidgets('message feed caps centered at wide width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const GotifyFeedKey key = (instance: _instance, appId: null);
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          gotifyApplicationsProvider(_instance)
              .overrideWith((Ref ref) async => const <GotifyApplication>[]),
          gotifyMessagesProvider(key).overrideWith(
            () => _FixedFeed(
              key,
              const GotifyMessageFeed(
                messages: <GotifyMessage>[
                  GotifyMessage(
                    id: 3,
                    appId: 2,
                    title: 'Updated nginx',
                    message: 'nginx:1.27 is running',
                  ),
                ],
                nextSince: 3,
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: GotifyHome(instance: _instance)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Updated nginx'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final Rect card = tester.getRect(find.text('Updated nginx'));
    // (1700 - 900) / 2 = 400 of inset on each side.
    expect(card.left, greaterThan(300));
  });
}
