import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_adguard_home/service_adguard_home.dart';

import 'support/adguard_home_test_instance.dart';
import 'support/pump.dart';

void main() {
  testWidgets('wide shell uses a rail instead of the bottom nav',
      (WidgetTester tester) async {
    await pumpAdguardHome(
      tester,
      const AdguardHomeShell(instance: adguardHomeTestInstance),
      size: const Size(1700, 1000),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow shell keeps the bottom nav', (WidgetTester tester) async {
    await pumpAdguardHome(
      tester,
      const AdguardHomeShell(instance: adguardHomeTestInstance),
      size: const Size(411, 900),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });
}
