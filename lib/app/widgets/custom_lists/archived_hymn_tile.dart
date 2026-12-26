import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/provider.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/utils/dismissible.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/utils/list_action.dart';
import 'package:spiewnik_pielgrzyma/models/custom_list.dart';
import 'package:spiewnik_pielgrzyma/models/hymn.dart';
import 'package:watch_it/watch_it.dart';

class ArchivedHymnTileWidget extends StatelessWidget {
  final CustomList list;
  final Hymn hymn;
  final bool locked;

  const ArchivedHymnTileWidget(
      {super.key, required this.list, required this.hymn, this.locked = false});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      background: slideRightBackground(Icons.undo_outlined, "Przywróć", context,
          color: Theme.of(context).colorScheme.primary,
          secondColor: Theme.of(context).colorScheme.onPrimary),
      secondaryBackground: slideLeftBackground(
          Icons.delete_outline, "Usuń", context,
          color: Theme.of(context).colorScheme.error,
          secondColor: Theme.of(context).colorScheme.onError),
      key: ValueKey('archived-${hymn.id}'),
      direction: locked ? DismissDirection.none : DismissDirection.horizontal,
      onDismissed: (DismissDirection direction) {
        if (direction == DismissDirection.endToStart) {
          _deleteHymnFromList(context, list, hymn);
        } else {
          _unarchiveHymn(context, list, hymn);
        }
      },
      child: ListTile(
        title:
            Text(hymn.fullTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        textColor: Theme.of(context).colorScheme.secondary,
        onTap: () => context.push('/hymn/${hymn.id}'),
      ),
    );
  }

  Future<void> _unarchiveHymn(
      BuildContext context, CustomList list, Hymn hymn) async {
    final provider = GetIt.I<CustomListProvider>();

    await runListAction(context, () => provider.restoreHymn(list, hymn));
  }

  Future<void> _deleteHymnFromList(
      BuildContext context, CustomList list, Hymn hymn) async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = GetIt.I<CustomListProvider>();

    runListAction(context, () => provider.removeHymnFromArchive(list, hymn));

    // show snackbar with 'Undo' button
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Expanded(
            child: Text(
                'Pieśń "${hymn.fullTitle}" została usunięta z listy "${list.name}"'),
          ),
          TextButton(
            onPressed: () {
              messenger.hideCurrentSnackBar();
              runListAction(
                  context, () => provider.addHymnToArchive(list, hymn));
            },
            child: Text("Przywróć",
                style: TextStyle(
                    color: Theme.of(context).colorScheme.inversePrimary)),
          ),
        ]),
      ),
    );
  }
}
