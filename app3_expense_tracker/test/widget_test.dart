import 'package:flutter_test/flutter_test.dart';
import 'package:app3_expense_tracker/main.dart';

void main() {
  testWidgets('Expense tracker renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    expect(find.text('Expense & Budget Tracker'), findsOneWidget);
  });
}
