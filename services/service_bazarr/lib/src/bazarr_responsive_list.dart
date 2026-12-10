import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';

/// The list every Bazarr tab renders its rows in.
///
/// Below 1080dp it is the plain separated list the tabs have always used.
/// At wide widths the same items lay out in a two-column grid instead of
/// stretching edge to edge in one column ([extent] is the row height,
/// which every Bazarr tile shares).
class BazarrResponsiveList extends StatelessWidget {
  const BazarrResponsiveList({
    required this.padding,
    required this.itemCount,
    required this.itemBuilder,
    this.extent = 88,
    super.key,
  });

  final EdgeInsetsGeometry padding;
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double extent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 1080) {
          return GridView.builder(
            padding: padding,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 620,
              crossAxisSpacing: Insets.sm,
              mainAxisSpacing: Insets.sm,
              mainAxisExtent: extent,
            ),
            itemCount: itemCount,
            itemBuilder: itemBuilder,
          );
        }
        return ListView.separated(
          padding: padding,
          itemCount: itemCount,
          separatorBuilder: (_, __) => const SizedBox(height: Insets.sm),
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}
