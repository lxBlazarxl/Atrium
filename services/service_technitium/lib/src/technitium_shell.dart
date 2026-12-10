import 'package:core_models/core_models.dart';
import 'package:core_router/core_router.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import 'tabs/technitium_filtering_tab.dart';
import 'tabs/technitium_overview_tab.dart';
import 'tabs/technitium_query_log_tab.dart';
import 'tabs/technitium_settings_tab.dart';
import 'tabs/technitium_zones_tab.dart';

/// Currently active tab for a Technitium shell session.
final technitiumTabProvider =
    StateProvider.family<int, Instance>((Ref ref, Instance _) => 0);

/// Main shell scaffold for Technitium DNS Server.
class TechnitiumShell extends ConsumerStatefulWidget {
  const TechnitiumShell({
    required this.instance,
    this.drawer,
    this.now = DateTime.now,
    super.key,
  });

  final Instance instance;
  final Widget? drawer;
  final DateTime Function() now;

  @override
  ConsumerState<TechnitiumShell> createState() => _TechnitiumShellState();
}

class _TechnitiumShellState extends ConsumerState<TechnitiumShell> {
  static const int _overview = 0;
  static const int _queryLog = 1;
  static const int _filtering = 2;
  static const int _zones = 3;
  static const int _settings = 4;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final Set<int> _shown = <int>{0};

  Instance get _instance => widget.instance;

  void _show(int tab) =>
      ref.read(technitiumTabProvider(_instance).notifier).state = tab;

  /// A tab that only exists once it has been visited, and that stops ticking
  /// while another tab is in front. [IndexedStack] lays hidden children out
  /// anyway, so a tab whose list reads a page whenever its end comes into view
  /// would keep reading pages after the user moved away.
  Widget _tab(int index, int current, Widget child) {
    if (!_shown.contains(index)) return const SizedBox.shrink();
    return TickerMode(enabled: index == current, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final int tab = ref.watch(technitiumTabProvider(_instance));
    _shown.add(tab);

    // At wide widths (desktop, tablet landscape) the bottom bar becomes a
    // rail beside the content, and the tab content caps at a centered
    // readable width; below the breakpoint it is unchanged.
    final bool wide = MediaQuery.sizeOf(context).width >= 1100;

    const List<(IconData, IconData, String)> destinations =
        <(IconData, IconData, String)>[
      (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Overview'),
      (Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Query log'),
      (Icons.shield_outlined, Icons.shield_rounded, 'Filtering'),
      (Icons.dns_outlined, Icons.dns_rounded, 'Zones'),
      (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
    ];

    final Widget stack = IndexedStack(
      index: tab,
      children: <Widget>[
        TechnitiumOverviewTab(instance: _instance, now: widget.now),
        _tab(_queryLog, tab, TechnitiumQueryLogTab(instance: _instance)),
        _tab(_filtering, tab, TechnitiumFilteringTab(instance: _instance)),
        _tab(_zones, tab, TechnitiumZonesTab(instance: _instance)),
        _tab(_settings, tab, TechnitiumSettingsTab(instance: _instance)),
      ],
    );

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        final ScaffoldState? scaffold = _scaffoldKey.currentState;
        if (scaffold?.isDrawerOpen ?? false) {
          scaffold!.closeDrawer();
          return;
        }
        if (ref.read(technitiumTabProvider(_instance)) != _overview) {
          _show(_overview);
          return;
        }
        GoRouter.of(context).go(AtriumRoutes.dashboard);
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawerEdgeDragWidth: widget.drawer != null ? 32 : null,
        drawer: widget.drawer,
        appBar: AppBar(
          leading: widget.drawer == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.menu),
                  tooltip: 'Services',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
          title: Row(
            children: <Widget>[
              Flexible(
                child: Text(
                  _instance.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_instance.kind.isBeta) ...<Widget>[
                const SizedBox(width: Insets.sm),
                const BetaBadge(),
              ],
            ],
          ),
        ),
        body: wide
            ? Row(
                children: <Widget>[
                  NavigationRail(
                    selectedIndex: tab,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: _show,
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
        bottomNavigationBar: wide
            ? null
            : AtriumBottomNav(
          visible: true,
          selectedIndex: tab,
          onDestinationSelected: _show,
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
}
