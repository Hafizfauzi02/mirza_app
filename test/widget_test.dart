import 'package:flutter_test/flutter_test.dart';
import 'package:mirza_app/main.dart';

void main() {
  testWidgets('Renders Your Garden dashboard and navigates tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp(greetingOverride: 'GOOD MORNING', skipAuth: true));

    expect(find.text('GOOD MORNING'), findsOneWidget);
    expect(find.text('Your Garden'), findsOneWidget);

    // Summary stats
    expect(find.text('12'), findsOneWidget);
    expect(find.text('PLANTS'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('ALERTS'), findsOneWidget);
    expect(find.text('47'), findsOneWidget);
    expect(find.text('SCANS'), findsOneWidget);

    // CTA banner & recent scans
    expect(find.text('Scan a plant'), findsOneWidget);
    expect(find.text('Monstera deliciosa'), findsOneWidget);
    expect(find.text('Pothos aureum'), findsOneWidget);
    expect(find.text('Fiddle Leaf Fig'), findsOneWidget);

    // Open scan detail sheet
    await tester.tap(find.text('Monstera deliciosa'));
    await tester.pumpAndSettle();
    expect(find.text('CARE RECOMMENDATION'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Navigate to History via See all
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('Scan History'), findsOneWidget);

    // Navigate to Scan tab
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan a Plant'), findsOneWidget);
  });
}
