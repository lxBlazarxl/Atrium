import 'package:core_models/core_models.dart';
import 'package:core_router/core_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'activity/activity_tab.dart';
import 'media/media_tab.dart';
import 'overview/overview_tab.dart';
import 'people/people_tab.dart';
import 'providers/tracearr_providers.dart';
import 'security/security_tab.dart';

/// Clean-slate 5-destination home shell for Tracearr service.
class TracearrHomeScreen extends ConsumerWidget {
  const TracearrHomeScreen({
    required this.instance,
    this.drawer,
    super.key,
  });

  final Instance instance;
  final Widget? drawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(tracearrActiveTabProvider(instance));
    final isNavbarVisible =
        ref.watch(tracearrBottomNavVisibleProvider(instance));

    final streamsAsync = ref.watch(tracearrStreamsProvider(instance));
    final violationsAsync = ref.watch(tracearrViolationsProvider(instance));

    final activeStreamsCount = streamsAsync.value?.length ?? 0;
    final unackViolationsCount =
        violationsAsync.value?.where((v) => !v.acknowledged).length ?? 0;

    // At wide widths (desktop, tablet landscape) the bottom bar becomes a
    // rail beside the content, and the tab content caps at a centered
    // readable width; below the breakpoint it is unchanged.
    final bool wide = MediaQuery.sizeOf(context).width >= 1100;

    void selectTab(int index) {
      if (index == currentIndex) {
        ref
            .read(
              tracearrHomeScrollToTopProvider((instance, index)).notifier,
            )
            .update((state) => state + 1);
      } else {
        ref.read(tracearrActiveTabProvider(instance).notifier).state = index;
      }
    }

    final List<(Widget, Widget, String)> destinationData =
        <(Widget, Widget, String)>[
      (
        const Icon(Icons.dashboard_outlined),
        const Icon(Icons.dashboard),
        'Overview',
      ),
      (
        activeStreamsCount > 0
            ? Badge.count(
                count: activeStreamsCount,
                child: const Icon(Icons.sensors_outlined),
              )
            : const Icon(Icons.sensors_outlined),
        activeStreamsCount > 0
            ? Badge.count(
                count: activeStreamsCount,
                child: const Icon(Icons.sensors),
              )
            : const Icon(Icons.sensors),
        'Activity',
      ),
      (
        const Icon(Icons.video_library_outlined),
        const Icon(Icons.video_library),
        'Media',
      ),
      (
        const Icon(Icons.people_outline),
        const Icon(Icons.people),
        'People',
      ),
      (
        unackViolationsCount > 0
            ? Badge.count(
                count: unackViolationsCount,
                child: const Icon(Icons.shield_outlined),
              )
            : const Icon(Icons.shield_outlined),
        unackViolationsCount > 0
            ? Badge.count(
                count: unackViolationsCount,
                child: const Icon(Icons.shield),
              )
            : const Icon(Icons.shield),
        'Security',
      ),
    ];

    final destinations = <Widget>[
      // Destination 0: Overview (Fleet Health, 24h Summary, Live Pulse, 7d Trends)
      OverviewTab(instance: instance),
      // Destination 1: Activity (Active Streams Triage & Continuous Watch History)
      ActivityTab(instance: instance),
      // Destination 2: Media (Recently Added Catalog & Storage Distribution)
      MediaTab(instance: instance),
      // Destination 3: People (User Directory & Cross-Server Linked Accounts)
      PeopleTab(instance: instance),
      // Destination 4: Security (Sentinel Violation Incident Ledger & Triage)
      SecurityTab(instance: instance),
    ];

    final Widget stack =
        IndexedStack(index: currentIndex, children: destinations);

    return Scaffold(
      drawerEdgeDragWidth:
          drawer != null ? MediaQuery.sizeOf(context).width * 0.15 : null,
      drawer: drawer,
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification.metrics.axis == Axis.vertical) {
            if (notification is ScrollUpdateNotification) {
              final double pixels = notification.metrics.pixels;
              if (pixels > 20.0) {
                final double maxExtent = notification.metrics.maxScrollExtent;
                final bool isAtBottom = pixels >= maxExtent - 20.0;
                final double? delta = notification.scrollDelta;
                if (delta != null && delta.abs() > 4.0) {
                  final bool isScrollingDown = delta > 0.0;
                  final bool currentVisible =
                      ref.read(tracearrBottomNavVisibleProvider(instance));
                  if (isScrollingDown && currentVisible) {
                    ref
                        .read(
                          tracearrBottomNavVisibleProvider(instance).notifier,
                        )
                        .state = false;
                  } else if (!isScrollingDown &&
                      !currentVisible &&
                      !isAtBottom) {
                    ref
                        .read(
                          tracearrBottomNavVisibleProvider(instance).notifier,
                        )
                        .state = true;
                  }
                }
              } else if (pixels <= 0.0) {
                final bool currentVisible =
                    ref.read(tracearrBottomNavVisibleProvider(instance));
                if (!currentVisible) {
                  ref
                      .read(tracearrBottomNavVisibleProvider(instance).notifier)
                      .state = true;
                }
              }
            }
          }
          return false;
        },
        child: Builder(
          builder: (BuildContext context) {
            return PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (bool didPop, Object? result) {
                if (didPop) return;

                // Close drawer if open
                final ScaffoldState scaffold = Scaffold.of(context);
                if (scaffold.isDrawerOpen) {
                  scaffold.closeDrawer();
                  return;
                }

                // Return to first destination (Overview) if on a deeper tab
                if (ref.read(tracearrActiveTabProvider(instance)) != 0) {
                  ref.read(tracearrActiveTabProvider(instance).notifier).state =
                      0;
                  return;
                }

                // Return to main dashboard
                GoRouter.of(context).go(AtriumRoutes.dashboard);
              },
              child: wide
                  ? Row(
                      children: <Widget>[
                        NavigationRail(
                          selectedIndex: currentIndex,
                          labelType: NavigationRailLabelType.all,
                          onDestinationSelected: selectTab,
                          destinations: <NavigationRailDestination>[
                            for (final (Widget icon, Widget selectedIcon, String label)
                                in destinationData)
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
                            builder: (BuildContext context,
                                BoxConstraints constraints,) {
                              final double inset =
                                  ((constraints.maxWidth - 1100) / 2)
                                      .clamp(0.0, double.infinity);
                              return Padding(
                                padding:
                                    EdgeInsets.symmetric(horizontal: inset),
                                child: stack,
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  : stack,
            );
          },
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: isNavbarVisible ? 80 : 0,
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: SizedBox(
            height: 80,
            child: NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: selectTab,
              destinations: <NavigationDestination>[
                for (final (Widget icon, Widget selectedIcon, String label)
                    in destinationData)
                  NavigationDestination(
                    icon: icon,
                    selectedIcon: selectedIcon,
                    label: label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
