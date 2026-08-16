import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('shows the FlexTaste home page', (tester) async {
    await tester.pumpWidget(const FlexTasteApp());

    expect(find.text('FlexTaste'), findsOneWidget);
    expect(find.text('Real food.\nMade nearby.'), findsOneWidget);
    expect(find.text('Popular near you'), findsOneWidget);
  });
}
