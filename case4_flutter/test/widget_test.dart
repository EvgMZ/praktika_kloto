import 'package:flutter_test/flutter_test.dart';
import 'package:noteflow/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NoteFlowApp());
    expect(find.text('NoteFlow'), findsOneWidget);
  });
}
