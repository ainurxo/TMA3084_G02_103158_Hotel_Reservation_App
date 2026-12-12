import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tma3084_g02_103158_hotel_reservation_app/signup_screen.dart';

void main() {
  testWidgets('Sign up screem shows its fields and button', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));

    expect(find.text('Email'), findsOneWidget);
    expect(find.textContaining('Password'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Sign up'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Sign up fields accept typing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));

    await tester.enterText(find.byType(TextField).at(0), 'ainur@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.pump();

    expect(find.text('ainur@example.com'), findsOneWidget);
  });
}