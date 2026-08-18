import 'package:flutter_test/flutter_test.dart';

import 'package:legal_cases_manager/app/app.dart';

void main() {
  testWidgets('Legal Cases App starts successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LegalCasesApp());

    expect(find.text('إدارة القضايا'), findsOneWidget);
  });
}
