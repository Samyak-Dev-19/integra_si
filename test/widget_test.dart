import 'package:flutter_test/flutter_test.dart';
import 'package:integra_ai/main.dart';

void main() {
  testWidgets('IntegraAI App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const IntegraAIApp());
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('IntegraAI'), findsWidgets);
  });
}
