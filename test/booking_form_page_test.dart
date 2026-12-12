import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tma3084_g02_103158_hotel_reservation_app/booking_form_page.dart';

Future<void> fillValidForm(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Guest name'),
    'Ainur',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Phone number'),
    '0132445687',
  );

  await tester.tap(find.text('Choose check-in date'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.byType(CheckboxListTile));
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();

  await tester.ensureVisible(find.text('Reserve'));
  await tester.pump();
  await tester.tap(find.text('Reserve'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('valid booking is saved and room list opens', (tester) async {
    Map<String, dynamic>? saved;

    await tester.pumpWidget(
      MaterialApp(
        home: BookingFormPage(saveReservation: (data) async => saved = data),
      ),
    );
    await fillValidForm(tester);

    expect(saved, isNotNull);
    expect(saved!['guestName'], 'Ainur');
    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('shows an error when saving fails', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BookingFormPage(
          saveReservation: (data) async => throw Exception('offline'),
        ),
      ),
    );
    await fillValidForm(tester);

    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      debugPrint('TEXT: ${t.data}');
    }

    expect(find.textContaining('Could not save booking'), findsOneWidget);
    expect(find.text('Choose Your Room'), findsNothing);
  });

  testWidgets('empty form does not save', (tester) async {
    var called = false;
    await tester.pumpWidget(
      MaterialApp(
        home: BookingFormPage(saveReservation: (data) async => called = true),
      ),
    );

    await tester.ensureVisible(find.text('Reserve'));
    await tester.pump();
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(called, isFalse);
  });
}
