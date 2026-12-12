import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tma3084_g02_103158_hotel_reservation_app/booking_form_page.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Booking form renders and accepts guest input on emulator',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: BookingFormPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Your stay starts here'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Ainur');
    await tester.pumpAndSettle();

    expect(find.text('Ainur'), findsOneWidget);
  });
}