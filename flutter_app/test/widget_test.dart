import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wellnest_health_companion/main.dart';

void main() {
  testWidgets('shows the Wellnest overview and demo notice', (tester) async {
    await tester.pumpWidget(const WellnestApp());

    expect(find.text('Good morning, Alex ✳'), findsOneWidget);
    expect(find.text('YOUR HEALTH, ALL IN ONE PLACE'), findsOneWidget);
    expect(
      find.text('Demo only · Sample health information · Not for clinical use'),
      findsOneWidget,
    );
  });

  testWidgets('opens the appointment reminder form', (tester) async {
    await tester.pumpWidget(const WellnestApp());

    await tester.tap(find.text('Appointments'));
    await tester.pumpAndSettle();
    expect(find.text('Your next steps in care'), findsOneWidget);

    await tester.tap(find.text('Add appointment'));
    await tester.pumpAndSettle();
    expect(find.text('New appointment'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
