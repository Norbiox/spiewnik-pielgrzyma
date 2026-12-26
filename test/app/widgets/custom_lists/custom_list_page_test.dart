import 'dart:async';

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

class _SlowGateway extends _OfflineGateway {
  final created = Completer<CustomList>();

  @override
  Future<CustomList> create(CustomList list) => created.future;
}

void main() {
  tearDown(GetIt.I.reset);

  group('sharing a private list', () {
    late _SlowGateway gateway;
    late List<MethodCall> shareSheets;

    Future<void> confirmSharing(WidgetTester tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          (call) async => ['wifi']);
      messenger.setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, __) {}));
      shareSheets = [];
      messenger.setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/share'), (call) async {
        shareSheets.add(call);
        return 'shared';
      });

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      gateway = _SlowGateway();
      final provider = CustomListProvider(prefs, gateway: gateway);
      GetIt.I
        ..registerSingleton<SharedListGateway>(gateway)
        ..registerSingleton(provider)
        ..registerSingleton(HymnsListProvider(prefs, []));
      provider.save(CustomList('list-1', 'Pielgrzymka'));

      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => CustomListPage(listId: 'list-1'))),
            child: const Text('Otwórz'),
          ),
        ),
      ));
      await tester.tap(find.text('Otwórz'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Udostępnij listę'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tak'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    CustomList sharedList() => CustomList('list-1', 'Pielgrzymka',
        shareToken: 'token-1', isOwner: true, version: 1);

    testWidgets('shows progress until the share sheet opens', (tester) async {
      await confirmSharing(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byTooltip('Udostępnij listę'), findsNothing);

      gateway.created.complete(sharedList());
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byTooltip('Udostępnij listę'), findsOneWidget);
      expect(shareSheets, hasLength(1));
    });

    testWidgets('does not open the share sheet over another screen',
        (tester) async {
      await confirmSharing(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      gateway.created.complete(sharedList());
      await tester.pumpAndSettle();

      expect(shareSheets, isEmpty);
    });
  });

  testWidgets('a shared list opened offline can be duplicated but not edited',
      (tester) async {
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

    // A copy is private and local, so making one needs no connection.
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplikuj'));
    await tester.pumpAndSettle();

    expect(find.text('Utworzono listę „Pielgrzymka (kopia)”'), findsOneWidget);
    expect(provider.getLists().where((l) => !l.isShared), hasLength(1));
  });
}
