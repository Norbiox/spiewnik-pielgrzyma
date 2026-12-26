import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/gateway.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/provider.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/custom_lists/list_tile.dart';
import 'package:spiewnik_pielgrzyma/models/custom_list.dart';

class _OfflineGateway extends Fake implements SharedListGateway {
  @override
  Future<void> delete(String id) async => throw Exception('offline');
}

void main() {
  tearDown(GetIt.I.reset);

  testWidgets('a shared list stays on screen when deleting it fails',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = CustomListProvider(await SharedPreferences.getInstance(),
        gateway: _OfflineGateway());
    GetIt.I.registerSingleton(provider);
    final list = CustomList('list-1', 'Pielgrzymka',
        shareToken: 'token-1', isOwner: true, version: 1);
    provider.save(list);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ListView(children: [
      CustomListTileWidget(list: list),
    ]))));

    await tester.drag(find.text('Pielgrzymka'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tak'));
    await tester.pumpAndSettle();

    expect(find.text('Nie udało się. Sprawdź połączenie.'), findsOneWidget);
    expect(find.text('Pielgrzymka').hitTestable(), findsOneWidget);
  });

  for (final (role, list, label) in [
    ('private', CustomList('a', 'Lista'), 'Archiwizuj'),
    (
      'owned shared',
      CustomList('b', 'Lista', shareToken: 't', isOwner: true, version: 1),
      'Usuń'
    ),
    (
      'joined shared',
      CustomList('c', 'Lista', shareToken: 't', version: 1),
      'Opuść'
    ),
  ]) {
    testWidgets('swiping a list says what will happen: $role', (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: ListView(children: [
        CustomListTileWidget(list: list),
      ]))));

      final gesture =
          await tester.startGesture(tester.getCenter(find.text('Lista')));
      await gesture.moveBy(const Offset(-50, 0));
      await gesture.moveBy(const Offset(-50, 0));
      await tester.pump();

      expect(find.textContaining(label), findsOneWidget);
    });
  }
}
