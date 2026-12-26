import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spiewnik_pielgrzyma/router.dart';

void main() {
  testWidgets('a shared invite link opens the join route with its token',
      (tester) async {
    await tester.pumpWidget(const SizedBox());

    final matches = await router.routeInformationParser
        .parseRouteInformationWithDependencies(
      RouteInformation(
          uri: Uri.parse(
              'https://spiewnikpielgrzyma.norbertchmiel.pl/dolacz.html?t=abc')),
      tester.element(find.byType(SizedBox)),
    );

    expect(matches.isError, isFalse);
    expect(matches.uri.path, '/dolacz');
    expect(matches.uri.queryParameters['t'], 'abc');
  });
}
