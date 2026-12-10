import 'package:core_models/core_models.dart';
import 'package:core_router/core_router.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'slskd_providers.dart';
import 'tabs/slskd_browse_tab.dart';
import 'tabs/slskd_community_tab.dart';
import 'tabs/slskd_search_tab.dart';
import 'tabs/slskd_system_tab.dart';
import 'tabs/slskd_transfers_tab.dart';

/// slskd's top-level navigation shell:
/// 1. Transfers (Downloads & Uploads queue, speeds, remote queue positions)
/// 2. Search (P2P file search, bitrate/quality filters, download batches)
/// 3. Browse (Explore peer shared libraries & user profiles)
/// 4. Community (Public chat rooms & 1-on-1 direct messages)
/// 5. System (Daemon health, local shares scanner, logs, storage)
///
/// Implements full stack unwinding on back press:
/// Drawer -> Active Search -> Tab 0 -> Dashboard.
class SlskdHome extends ConsumerWidget {
  const SlskdHome({required this.instance, this.drawer, super.key});

  final Instance instance;

  /// The app's services drawer. Shell passes it; tests can leave it out.
  final Widget? drawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int currentIndex = ref.watch(slskdActiveTabProvider(instance));
    final bool isNavbarVisible = ref.watch(
      slskdBottomNavVisibleProvider(instance),
    );

    // At wide widths (desktop, tablet landscape) the bottom bar becomes a
    // rail beside the content, and the tab content caps at a centered
    // readable width; below the breakpoint it is unchanged.
    final bool wide = MediaQuery.sizeOf(context).width >= 1100;

    void selectTab(int index) {
      if (index == currentIndex) {
        ref.read(slskdBottomNavVisibleProvider(instance).notifier).state = true;
        ref
            .read(slskdScrollToTopProvider((instance, index)).notifier)
            .update((int state) => state + 1);
      } else {
        ref.read(slskdBottomNavVisibleProvider(instance).notifier).state = true;
        ref.read(slskdActiveTabProvider(instance).notifier).state = index;
      }
    }

    const List<(IconData, IconData, String)> destinations =
        <(IconData, IconData, String)>[
      (Icons.swap_vert_rounded, Icons.swap_vert_rounded, 'Transfers'),
      (Icons.search_rounded, Icons.search_rounded, 'Search'),
      (Icons.folder_outlined, Icons.folder_rounded, 'Browse'),
      (Icons.forum_outlined, Icons.forum_rounded, 'Community'),
      (Icons.dns_outlined, Icons.dns_rounded, 'System'),
    ];

    return Scaffold(
      drawerEdgeDragWidth: drawer != null
          ? MediaQuery.sizeOf(context).width * 0.15
          : null,
      drawer: drawer,
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification.metrics.axis == Axis.vertical) {
            if (notification is ScrollUpdateNotification) {
              final double pixels = notification.metrics.pixels;
              if (pixels > 10.0) {
                final double maxExtent = notification.metrics.maxScrollExtent;
                final bool isAtBottom = pixels >= maxExtent - 10.0;
                final double? delta = notification.scrollDelta;
                if (delta != null && delta != 0.0) {
                  final bool isScrollingDown = delta > 0.0;
                  final bool currentVisible = ref.read(
                    slskdBottomNavVisibleProvider(instance),
                  );
                  if (isScrollingDown && currentVisible) {
                    ref
                        .read(slskdBottomNavVisibleProvider(instance).notifier)
                        .state = false;
                  } else if (!isScrollingDown &&
                      !currentVisible &&
                      !isAtBottom) {
                    ref
                        .read(slskdBottomNavVisibleProvider(instance).notifier)
                        .state = true;
                  }
                }
              } else if (pixels <= 0.0) {
                final bool currentVisible = ref.read(
                  slskdBottomNavVisibleProvider(instance),
                );
                if (!currentVisible) {
                  ref
                      .read(slskdBottomNavVisibleProvider(instance).notifier)
                      .state = true;
                }
              }
            }
          }
          return false;
        },
        child: Builder(
          builder: (BuildContext context) {
            void openDrawer() {
              if (Scaffold.of(context).hasDrawer) {
                Scaffold.of(context).openDrawer();
              }
            }
            final List<Widget> tabs = <Widget>[
              SlskdTransfersTab(instance: instance, onOpenDrawer: openDrawer),
              SlskdSearchTab(instance: instance, onOpenDrawer: openDrawer),
              SlskdBrowseTab(instance: instance, onOpenDrawer: openDrawer),
              SlskdCommunityTab(instance: instance, onOpenDrawer: openDrawer),
              SlskdSystemTab(instance: instance, onOpenDrawer: openDrawer),
            ];
            final Widget stack =
                IndexedStack(index: currentIndex, children: tabs);

            return PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (bool didPop, Object? result) {
                if (didPop) return;

                // 1. Close drawer if open
                if (Scaffold.of(context).isDrawerOpen) {
                  Scaffold.of(context).closeDrawer();
                  return;
                }

                // 2. Unwind tab-specific active subviews
                if (currentIndex == 1 &&
                    ref.read(slskdSelectedSearchIdProvider(instance)) != null) {
                  ref
                      .read(slskdSelectedSearchIdProvider(instance).notifier)
                      .state = null;
                  return;
                }

                if (currentIndex == 2) {
                  final segments =
                      ref.read(slskdBrowsePathSegmentsProvider(instance));
                  if (segments.isNotEmpty) {
                    ref
                        .read(
                          slskdBrowsePathSegmentsProvider(instance).notifier,
                        )
                        .state = segments.sublist(0, segments.length - 1);
                    return;
                  }
                  if (ref.read(slskdBrowseUsernameProvider(instance)) != null) {
                    ref
                        .read(slskdBrowseUsernameProvider(instance).notifier)
                        .state = null;
                    return;
                  }
                }

                if (currentIndex == 3) {
                  if (ref.read(slskdActiveRoomNameProvider(instance)) != null) {
                    ref
                        .read(slskdActiveRoomNameProvider(instance).notifier)
                        .state = null;
                    return;
                  }
                  if (ref.read(
                        slskdActiveConversationUsernameProvider(instance),
                      ) !=
                      null) {
                    ref
                        .read(
                          slskdActiveConversationUsernameProvider(
                            instance,
                          ).notifier,
                        )
                        .state = null;
                    return;
                  }
                }

                if (currentIndex == 4) {
                  if (ref.read(slskdSystemSegmentProvider(instance)) != 0) {
                    ref.read(slskdSystemSegmentProvider(instance).notifier).state =
                        0;
                    return;
                  }
                }

                // 3. Return to Tab 0 if on another tab
                if (currentIndex != 0) {
                  ref.read(slskdBottomNavVisibleProvider(instance).notifier).state = true;
                  ref.read(slskdActiveTabProvider(instance).notifier).state = 0;
                  return;
                }

                // 4. Exit to Dashboard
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
                            for (final (IconData icon, IconData selectedIcon, String label)
                                in destinations)
                              NavigationRailDestination(
                                icon: Icon(icon),
                                selectedIcon: Icon(selectedIcon),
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
                                padding: EdgeInsets.symmetric(horizontal: inset),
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
      bottomNavigationBar: wide ? null : AtriumBottomNav(
        visible: isNavbarVisible,
        selectedIndex: currentIndex,
        onDestinationSelected: selectTab,
        destinations: <NavigationDestination>[
          for (final (IconData icon, IconData selectedIcon, String label)
              in destinations)
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selectedIcon),
              label: label,
            ),
        ],
      ),
    );
  }
}
