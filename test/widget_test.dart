import 'package:flutter_test/flutter_test.dart';
import 'package:bus_booking_ui/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BusBookingApp());
    expect(find.text('Book Seats'), findsAny);
  });
}
