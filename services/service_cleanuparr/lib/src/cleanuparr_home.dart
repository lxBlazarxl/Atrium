import 'package:core_models/core_models.dart';
import 'package:core_router/core_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'cleanuparr_providers.dart';
import 'tabs/cleanuparr_events_tab.dart';
import 'tabs/cleanuparr_overview_tab.dart';
import 'tabs/cleanuparr_strikes_tab.dart';

/// Top-level shell for Cleanuparr:
/// 1. Overview (System health, metric cards, background jobs)
/// 2. Strikes (Active strike items, ledger, reset operations)
/// 3. Events (Audit log feed, severity filters, diagnostics)
class CleanuparrHome extends ConsumerWidget {
  const CleanuparrHome({
    required this.instance,
    this.drawer,
    super.key,
  });

  final Instance instance;
  final Widget? drawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int currentTab = ref.watch(cleanuparrTabProvider(instance));
    final int activeStrikesCount =
        ref.watch(cleanuparrActiveStrikesCountProvider(instance));

    // At wide widths (desktop, tablet landscape) the bottom bar becomes a
    // rail beside the content, and the tab content caps at a centered
    // readable width; below the breakpoint it is unchanged.
    final bool wide = MediaQuery.sizeOf(context).width >= 1100;

    void selectTab(int index) {
      ref.read(cleanuparrTabProvider(instance).notifier).state = index;
    }

    final List<(Widget, Widget, String)> destinations =
        <(Widget, Widget, String)>[
      (
        const Icon(Icons.dashboard_outlined),
        const Icon(Icons.dashboard),
        'Overview',
      ),
      (
        Badge(
          isLabelVisible: activeStrikesCount > 0,
          label: Text('$activeStrikesCount'),
          child: const Icon(Icons.gavel_outlined),
        ),
        Badge(
          isLabelVisible: activeStrikesCount > 0,
          label: Text('$activeStrikesCount'),
          child: const Icon(Icons.gavel),
        ),
        'Strikes',
      ),
      (
        const Icon(Icons.receipt_long_outlined),
        const Icon(Icons.receipt_long),
        'Events',
      ),
    ];

    return Scaffold(
      drawerEdgeDragWidth: drawer != null ? 32 : null,
      drawer: drawer,
      body: Builder(
        builder: (BuildContext scaffoldCtx) {
          final List<Widget> tabs = <Widget>[
            CleanuparrOverviewTab(
              instance: instance,
              onOpenDrawer: drawer != null
                  ? () => Scaffold.of(scaffoldCtx).openDrawer()
                  : null,
            ),
            CleanuparrStrikesTab(
              instance: instance,
              onOpenDrawer: drawer != null
                  ? () => Scaffold.of(scaffoldCtx).openDrawer()
                  : null,
            ),
            CleanuparrEventsTab(
              instance: instance,
              onOpenDrawer: drawer != null
                  ? () => Scaffold.of(scaffoldCtx).openDrawer()
                  : null,
            ),
          ];

          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (bool didPop, Object? result) {
              if (didPop) return;

              // 1. Close drawer if open
              if (Scaffold.of(scaffoldCtx).isDrawerOpen) {
                Scaffold.of(scaffoldCtx).closeDrawer();
                return;
              }

              // 2. Unwind search if active
              final String strikeSearch =
                  ref.read(cleanuparrStrikesSearchProvider(instance));
              if (strikeSearch.isNotEmpty && currentTab == 1) {
                ref
                    .read(cleanuparrStrikesSearchProvider(instance).notifier)
                    .state = '';
                return;
              }

              final String eventSearch =
                  ref.read(cleanuparrEventsSearchProvider(instance));
              if (eventSearch.isNotEmpty && currentTab == 2) {
                ref
                    .read(cleanuparrEventsSearchProvider(instance).notifier)
                    .state = '';
                return;
              }

              // 3. Return to Tab 0 if on another tab
              if (currentTab != 0) {
                ref.read(cleanuparrTabProvider(instance).notifier).state = 0;
                return;
              }

              // 4. Return to Dashboard
              GoRouter.of(context).go(AtriumRoutes.dashboard);
            },
            child: wide
                ? Row(
                    children: <Widget>[
                      NavigationRail(
                        selectedIndex: currentTab,
                        labelType: NavigationRailLabelType.all,
                        onDestinationSelected: selectTab,
                        destinations: <NavigationRailDestination>[
                          for (final (Widget icon, Widget selectedIcon, String label)
                              in destinations)
                            NavigationRailDestination(
                              icon: icon,
                              selectedIcon: selectedIcon,
                              label: Text(label),
                            ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: LayoutBuilder(
                          builder:
                              (BuildContext context, BoxConstraints constraints,) {
                            final double inset =
                                ((constraints.maxWidth - 1100) / 2)
                                    .clamp(0.0, double.infinity);
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: inset),
                              child: IndexedStack(
                                index: currentTab,
                                children: tabs,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                : IndexedStack(index: currentTab, children: tabs),
          );
        },
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: selectTab,
        destinations: <NavigationDestination>[
          for (final (Widget icon, Widget selectedIcon, String label)
              in destinations)
            NavigationDestination(
              icon: icon,
              selectedIcon: selectedIcon,
              label: label,
            ),
        ],
      ),
    );
  }
}
