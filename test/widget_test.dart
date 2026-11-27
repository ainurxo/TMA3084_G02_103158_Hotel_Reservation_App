import 'package:flutter_test/flutter_test.dart';
import 'package:tma3084_g02_103158_hotel_reservation_app/main.dart';

void main() {
  testWidgets('BookingFormPage renders key elements',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Your stay starts here'), findsOneWidget);
    expect(find.text('Reserve'), findsOneWidget);
  });
}