import 'package:flutter_test/flutter_test.dart';

import 'package:haupokemon_app/main.dart';

void main() {
  testWidgets('Dashboard renders key navigation cards', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Monster Control Center'), findsWidgets);
    expect(find.text('Add Monsters'), findsOneWidget);
    expect(find.text('Catch Monsters'), findsOneWidget);
  });
}
