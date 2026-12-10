import 'package:core_models/core_models.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tabs/unraid_array_tab.dart';
import 'tabs/unraid_docker_tab.dart';
import 'tabs/unraid_system_tab.dart';
import 'tabs/unraid_vms_tab.dart';
import 'unraid_providers.dart';

/// Unraid: the array, how hard the machine is working, its containers and its
/// virtual machines.
///
/// Four tabs rather than one long scroll, matching the other services with
/// this much to show. Containers and VMs can be started and stopped from
/// here. The array cannot: stopping it unmounts every share and takes down
/// every container at once, which is not something to put one mistaken tap
/// away on a phone.
class UnraidHome extends ConsumerWidget {
  const UnraidHome({required this.instance, this.drawer, super.key});

  final Instance instance;
  final Widget? drawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int index = ref.watch(tabIndexProvider(instance));
    final bool navVisible = ref.watch(bottomNavVisibleProvider(instance));

    final List<Widget> tabs = <Widget>[
      UnraidArrayTab(instance: instance),
      UnraidSystemTab(instance: instance),
      UnraidDockerTab(instance: instance),
      UnraidVmsTab(instance: instance),
    ];

    // At wide widths (desktop, tablet landscape) the bottom bar becomes a
    // rail beside the content, and the tab content caps at a centered
    // readable width; below the breakpoint it is unchanged.
    final bool wide = MediaQuery.sizeOf(context).width >= 1100;

    void selectTab(int next) =>
        ref.read(tabIndexProvider(instance).notifier).state = next;

    const List<(IconData, IconData, String)> destinations =
        <(IconData, IconData, String)>[
      (Icons.dns_outlined, Icons.dns, 'Array'),
      (Icons.speed_outlined, Icons.speed, 'System'),
      (Icons.inventory_2_outlined, Icons.inventory_2, 'Docker'),
      (Icons.desktop_windows_outlined, Icons.desktop_windows, 'VMs'),
    ];

    final Widget stack = IndexedStack(index: index, children: tabs);

    return PopScope(
      // Back returns to the first tab before it leaves the screen, so a stray
      // press does not throw away where you were.
      canPop: index == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        ref.read(tabIndexProvider(instance).notifier).state = 0;
      },
      child: Scaffold(
        drawerEdgeDragWidth:
            drawer != null ? MediaQuery.sizeOf(context).width * 0.15 : null,
        drawer: drawer,
        appBar: AppBar(
          leading: drawer == null
              ? null
              : Builder(
                  builder: (BuildContext context) => IconButton(
                    icon: const Icon(Icons.menu),
                    tooltip: 'Open menu',
                    onPressed: Scaffold.of(context).openDrawer,
                  ),
                ),
          title: Text(instance.name),
        ),
        body: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification notification) {
            _onScroll(ref, notification);
            return false;
          },
          child: wide
              ? Row(
                  children: <Widget>[
                    NavigationRail(
                      selectedIndex: index,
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
        ),
        bottomNavigationBar: wide
            ? null
            : AtriumBottomNav(
                visible: navVisible,
                selectedIndex: index,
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
      ),
    );
  }

  /// Hides the bar while scrolling down and brings it back on the way up, so a
  /// long disk list is not read through it.
  void _onScroll(WidgetRef ref, ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return;
    if (notification is! ScrollUpdateNotification) return;
    final double delta = notification.scrollDelta ?? 0;
    if (delta == 0) return;

    final double pixels = notification.metrics.pixels;
    final bool visible = ref.read(bottomNavVisibleProvider(instance));
    // Near the top the bar always belongs on screen; a short list would
    // otherwise be able to hide it with nowhere to scroll back to.
    if (pixels <= 0) {
      if (!visible) {
        ref.read(bottomNavVisibleProvider(instance).notifier).state = true;
      }
      return;
    }
    if (pixels <= 10) return;

    final bool atBottom = pixels >= notification.metrics.maxScrollExtent - 10.0;
    if (delta > 0 && visible) {
      ref.read(bottomNavVisibleProvider(instance).notifier).state = false;
    } else if (delta < 0 && !visible && !atBottom) {
      ref.read(bottomNavVisibleProvider(instance).notifier).state = true;
    }
  }
}
