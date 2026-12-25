import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/gateway.dart';
import 'package:spiewnik_pielgrzyma/app/providers/custom_lists/provider.dart';
import 'package:spiewnik_pielgrzyma/app/providers/hymns/provider.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/custom_lists/custom_list_page.dart';
import 'package:spiewnik_pielgrzyma/models/custom_list.dart';
import 'package:spiewnik_pielgrzyma/models/hymn.dart';

class _Subscription implements SharedListSubscription {
  @override
  Future<void> close() async {}
}

class _OfflineGateway extends Fake implements SharedListGateway {
  @override
  Future<List<CustomList>> fetchAll(List<String> ids) async =>
      throw Exception('offline');

  @override
  SharedListSubscription subscribe(String id,
          {required void Function(CustomList) onChange,
          required void Function() onDelete}) =>
      _Subscription();
}

void main() {
  tearDown(GetIt.I.reset);

  testWidgets('a shared list opened offline cannot be edited', (tester) async {
    // The device reports "offline" when asked, but never emits a change event.
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (call) async => ['none']);
    messenger.setMockStreamHandler(
        const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
        MockStreamHandler.inline(onListen: (_, __) {}));

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final gateway = _OfflineGateway();
    final provider = CustomListProvider(prefs, gateway: gateway);
    GetIt.I
      ..registerSingleton<SharedListGateway>(gateway)
      ..registerSingleton(provider)
      ..registerSingleton(HymnsListProvider(prefs, [
        Hymn(1, '1', 'Aktywna', 'G', 'S', const []),
        Hymn(2, '2', 'Zarchiwizowana', 'G', 'S', const []),
      ]));
    provider.save(CustomList('list-1', 'Pielgrzymka',
        hymnsIds: [1],
        archivedHymnsIds: [2],
        shareToken: 'token-1',
        version: 1));

    await tester
        .pumpWidget(MaterialApp(home: CustomListPage(listId: 'list-1')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Brak połączenia'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    final directions = tester
        .widgetList<Dismissible>(find.byType(Dismissible))
        .map((d) => d.direction);
    expect(directions, [DismissDirection.none, DismissDirection.none]);
  });
}
