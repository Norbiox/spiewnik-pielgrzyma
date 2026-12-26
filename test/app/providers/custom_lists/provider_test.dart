import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/provider.dart';
import 'package:spiewnik_pielgrzyma/models/custom_list.dart';

void main() {
  late SharedPreferences prefs;
  late CustomListProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    provider = CustomListProvider(prefs);
  });

  test('archiveList moves list to archived and notifies', () {
    provider.createNewList('Test List');
    final list = provider.getLists().first;

    var notified = false;
    provider.addListener(() => notified = true);

    provider.archiveList(list);

    expect(provider.getLists(), isEmpty);
    expect(provider.getArchivedLists().length, 1);
    expect(provider.getArchivedLists().first.name, 'Test List');
    expect(notified, isTrue);
  });

  test('restoreList moves list back to active at front and notifies', () {
    provider.createNewList('First');
    provider.createNewList('Second');
    final second = provider.getLists().first; // 'Second' is at front

    provider.archiveList(second);

    var notified = false;
    provider.addListener(() => notified = true);

    final archived = provider.getArchivedLists().first;
    provider.restoreList(archived);

    final lists = provider.getLists();
    expect(lists.length, 2);
    expect(lists[0].name, 'Second');
    expect(lists[1].name, 'First');
    expect(provider.getArchivedLists(), isEmpty);
    expect(notified, isTrue);
  });

  test('getArchivedLists returns empty when none archived', () {
    expect(provider.getArchivedLists(), isEmpty);
  });

  test('duplicating a shared list creates an independent private list', () {
    final original = CustomList('list-1', 'Pielgrzymka',
        hymnsIds: [2, 1],
        archivedHymnsIds: [3],
        shareToken: 'token-1',
        isOwner: true,
        version: 4);
    provider.save(original);

    provider.duplicateList(original);

    final copy = provider.getLists().firstWhere((l) => l.id != 'list-1');
    expect(copy.name, 'Pielgrzymka (kopia)');
    expect(copy.hymnsIds, [2, 1]);
    expect(copy.archivedHymnsIds, [3]);
    expect(copy.isShared, isFalse);
    expect(copy.isOwner, isFalse);
    expect(copy.version, 0);

    provider.deleteList(original);
    expect(provider.getLists().single.hymnsIds, [2, 1]);
  });

  test('duplicating a list again gives every copy its own name', () {
    final original = CustomList('list-1', 'Pielgrzymka');
    provider.save(original);

    provider.duplicateList(original);
    provider.duplicateList(original);
    provider.duplicateList(original);

    expect(
        provider.getLists().map((l) => l.name),
        unorderedEquals([
          'Pielgrzymka',
          'Pielgrzymka (kopia)',
          'Pielgrzymka (kopia 2)',
          'Pielgrzymka (kopia 3)',
        ]));
  });
}
