import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spiewnik_pielgrzyma/app/widgets/utils/list_action.dart';

void main() {
  testWidgets('a failure replaces the success message', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Pieśń usunięta')));
    await tester.pump();

    await runListAction(context, () async => throw Exception('offline'));
    await tester.pumpAndSettle();

    expect(find.text('Pieśń usunięta'), findsNothing);
    expect(find.textContaining('Nie udało się zapisać'), findsOneWidget);
  });
}
