import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/provider.dart';
import 'package:spiewnik_pielgrzyma/models/custom_list.dart';
import 'package:go_router/go_router.dart';

import 'package:spiewnik_pielgrzyma/app/widgets/utils/dismissible.dart';

class CustomListTileWidget extends StatelessWidget {
  final CustomList list;

  const CustomListTileWidget({super.key, required this.list});

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (list) {
      CustomList(isShared: false) => (Icons.archive_outlined, 'Archiwizuj'),
      CustomList(isOwner: true) => (Icons.delete_outline, 'Usuń'),
      _ => (Icons.logout, 'Opuść'),
    };

    return Dismissible(
      background: slideRightBackground(icon, label, context),
      secondaryBackground: slideLeftBackground(icon, label, context),
      key: ValueKey(list.id),
      confirmDismiss: (direction) async {
        if (!list.isShared) return true;
        return _removeShared(context, list);
      },
      onDismissed: (direction) => _archiveList(context, list),
      child: ListTile(
        title: Text(list.name),
        subtitle: Text("pieśni: ${list.hymnsIds.length.toString()}"),
        trailing: list.isShared ? const Icon(Icons.share, size: 18) : null,
        onTap: () => context.push('/custom-lists/${list.id}'),
      ),
    );
  }

  /// Asks, then removes the list on the server. Returns whether it succeeded,
  /// so that the tile slides back when it did not.
  Future<bool> _removeShared(BuildContext context, CustomList list) async {
    final provider = GetIt.I<CustomListProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final message = list.isOwner
        ? 'Ta lista jest współdzielona, zostanie usunięta u wszystkich, '
            'którzy z niej korzystają. Kontynuować?'
        : 'Czy chcesz opuścić współdzieloną listę „${list.name}”? Zniknie tylko u Ciebie.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nie'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tak'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    try {
      if (list.isOwner) {
        await provider.deleteSharedList(list);
      } else {
        await provider.leaveSharedList(list);
      }
      return true;
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Nie udało się. Sprawdź połączenie.'),
      ));
      return false;
    }
  }

  Future<void> _archiveList(BuildContext context, CustomList list) async {
    if (list.isShared) return;
    final messenger = ScaffoldMessenger.of(context);
    final provider = GetIt.I<CustomListProvider>();

    provider.archiveList(list);

    // show snackbar with 'Undo' button
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Expanded(
            child: Text('Lista "${list.name}" została zarchiwizowana"'),
          ),
          TextButton(
            onPressed: () {
              messenger.hideCurrentSnackBar();
              provider.restoreList(list);
            },
            child: Text("Przywróć",
                style: TextStyle(
                    color: Theme.of(context).colorScheme.inversePrimary)),
          ),
        ]),
      ),
    );
    // );
  }
}
