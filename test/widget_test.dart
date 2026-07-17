import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('App launches and shows the product screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('STEM • IoT • Hacking Tools'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('STEM'), findsOneWidget);
    expect(find.text('IoT'), findsOneWidget);
    expect(find.text('Hacking Tools'), findsOneWidget);
  });
}
