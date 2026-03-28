import 'package:flutter/material.dart';
import 'package:spiewnik_pielgrzyma/app/providers/hymns/provider.dart';
import 'package:spiewnik_pielgrzyma/app/providers/hymns/search_engine.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/hymns/grouped_hymns_list.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/hymns/hymns_list.dart';
import 'package:spiewnik_pielgrzyma/models/hymn.dart';
import 'package:spiewnik_pielgrzyma/settings/grouped_view.dart';
import 'package:watch_it/watch_it.dart';

class HymnsListPage extends WatchingWidget {
  final String searchQuery;

  const HymnsListPage({super.key, this.searchQuery = ''});

  @override
  Widget build(BuildContext context) {
    final HymnsListProvider provider = GetIt.I<HymnsListProvider>();
    watch(provider);

    List<Hymn> hymns = provider.getAll();
    if (searchQuery.isNotEmpty) {
      hymns = HymnsSearchEngine().search(hymns, searchQuery);
    }

    final isGrouped = GetIt.I<GroupedViewProvider>().isGrouped(0);
    if (isGrouped) {
      return GroupedHymnsListWidget(hymnsList: hymns);
    }

    return Column(children: [
      Expanded(child: HymnsListWidget(hymnsList: hymns)),
    ]);
  }
}
