import 'package:agenthub_flutter/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App loads auth screen', (tester) async {
    await tester.pumpWidget(const AgentHubApp());
    await tester.pumpAndSettle();
    expect(find.text('AgentHub'), findsWidgets);
  });
}
