import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/main.dart';

void main() {
  testWidgets('HappyBeeApp se construye sin errores', (WidgetTester tester) async {
    await tester.pumpWidget(const HappyBeeApp());
    expect(find.byType(HappyBeeApp), findsOneWidget);
  });
}