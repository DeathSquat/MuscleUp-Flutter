import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_tracker/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MuscleUpApp());
    
    // Verify that the app launches
    expect(find.text('Muscle Up'), findsOneWidget);
  });
}
