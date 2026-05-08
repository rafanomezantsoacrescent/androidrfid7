// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:my_rfid_esp/main.dart';

void main() {
  testWidgets('RfidApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: This test may need mock providers if it depends on network
    await tester.pumpWidget(const RfidApp());

    // Basic check to see if the app builds
    expect(find.byType(RfidApp), findsOneWidget);
  });
}
