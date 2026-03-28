import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/hymns/group_header.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/hymns/hymn_tile.dart';
import 'package:spiewnik_pielgrzyma/models/hymn.dart';
import 'package:spiewnik_pielgrzyma/settings/grouped_view.dart';
import 'package:watch_it/watch_it.dart';

class GroupedHymnsListWidget extends WatchingStatefulWidget {
  final List<Hymn> hymnsList;

  const GroupedHymnsListWidget({super.key, required this.hymnsList});

  @override
  State<GroupedHymnsListWidget> createState() => _GroupedHymnsListWidgetState();
}

class _GroupedHymnsListWidgetState extends State<GroupedHymnsListWidget>
    with AutomaticKeepAliveClientMixin<GroupedHymnsListWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final provider = GetIt.I<GroupedViewProvider>();
    watch(provider);

    final grouped = _groupHymns(widget.hymnsList);
    final slivers = <Widget>[];

    for (final groupEntry in grouped.entries) {
      final groupName = groupEntry.key;
      final subgroups = groupEntry.value;
      final groupKey = GroupedViewProvider.groupKey(groupName);
      final groupCollapsed = provider.isCollapsed(groupKey);
      final groupHymnCount =
          subgroups.values.fold<int>(0, (sum, list) => sum + list.length);

      final groupSlivers = <Widget>[
        SliverPersistentHeader(
          pinned: true,
          delegate: _StickyHeaderDelegate(
            height: 48.0,
            child: GroupHeaderWidget(
              title: groupName,
              hymnCount: groupHymnCount,
              isCollapsed: groupCollapsed,
              onTap: () => provider.toggleCollapsed(groupKey),
            ),
          ),
        ),
      ];

      if (!groupCollapsed) {
        for (final subgroupEntry in subgroups.entries) {
          final subgroupName = subgroupEntry.key;
          final hymns = subgroupEntry.value;
          final subgroupKey = GroupedViewProvider.subgroupKey(subgroupName);
          final subgroupCollapsed = provider.isCollapsed(subgroupKey);

          groupSlivers.add(
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyHeaderDelegate(
                height: 40.0,
                child: SubgroupHeaderWidget(
                  title: subgroupName,
                  hymnCount: hymns.length,
                  isCollapsed: subgroupCollapsed,
                  onTap: () => provider.toggleCollapsed(subgroupKey),
                ),
              ),
            ),
          );

          if (!subgroupCollapsed) {
            groupSlivers.add(
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => HymnTileWidget(hymn: hymns[index]),
                  childCount: hymns.length,
                ),
              ),
            );
          }
        }
      }

      slivers.add(SliverMainAxisGroup(slivers: groupSlivers));
    }

    return Scrollbar(
      thumbVisibility: true,
      thickness: 20.0,
      interactive: true,
      controller: _scrollController,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: slivers,
      ),
    );
  }
}

LinkedHashMap<String, LinkedHashMap<String, List<Hymn>>> _groupHymns(
    List<Hymn> hymns) {
  final grouped = LinkedHashMap<String, LinkedHashMap<String, List<Hymn>>>();
  for (final hymn in hymns) {
    grouped
        .putIfAbsent(hymn.group, () => LinkedHashMap())
        .putIfAbsent(hymn.subgroup, () => [])
        .add(hymn);
  }
  return grouped;
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyHeaderDelegate({required this.child, required this.height});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) =>
      oldDelegate.child.runtimeType != child.runtimeType ||
      oldDelegate.height != height;
}
