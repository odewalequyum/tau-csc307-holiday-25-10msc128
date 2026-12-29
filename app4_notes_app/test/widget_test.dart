import 'package:flutter_test/flutter_test.dart';
import 'package:app4_notes_app/main.dart';

void main() {
  testWidgets('Notes app renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesManagerApp());
    expect(find.text('Offline Notes & Tasks'), findsOneWidget);
  });
}
