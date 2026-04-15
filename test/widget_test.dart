import 'package:flutter_test/flutter_test.dart';
import 'package:oisha_r_a_h/main.dart';

void main() {
  testWidgets('Asosiy sahifa ochiladi', (WidgetTester tester) async {
    await tester.pumpWidget(const OishaApp());
    await tester.pumpAndSettle();

    expect(find.text('Kitoblar'), findsOneWidget);
  });
}
