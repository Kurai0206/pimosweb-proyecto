import 'package:flutter_test/flutter_test.dart';
import 'package:pimosweb/main.dart';

void main() {
  testWidgets("PimosApp renders HomeScreen content", (WidgetTester tester) async {
    await tester.pumpWidget(const PimosApp());
    await tester.pumpAndSettle();

    expect(find.text("PIMO'S"), findsOneWidget);
    expect(find.text('Ver menú y ordenar'), findsOneWidget);
  });
}