import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nabd/main.dart' as app;

// Runs against the local classroom server on a real Android emulator.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign in, open history and restore an unsaved radius', (
    tester,
  ) async {
    Future<void> waitForText(String label) async {
      for (var attempt = 0; attempt < 80; attempt++) {
        await tester.pump(const Duration(milliseconds: 250));
        if (find.text(label).evaluate().isNotEmpty) return;
      }
      fail('Did not see "$label". Is the Nabd server running?');
    }

    app.main();
    await tester.pump();
    for (
      var n = 0;
      n < 80 && find.text('Nearby requests').evaluate().isEmpty;
      n++
    ) {
      await tester.pump(const Duration(milliseconds: 250));
      if (find.text('Try Sara’s demo').evaluate().isNotEmpty) {
        await tester.tap(find.text('Try Sara’s demo'));
        break;
      }
    }
    await waitForText('Nearby requests');
    await tester.tap(find.text('History').last);
    await waitForText('Donation history');
    await tester.tap(find.text('Profile').last);
    await waitForText('Donor profile');

    final radius = find.widgetWithText(TextFormField, 'Travel radius (km)');
    final initial = tester.widget<TextFormField>(radius).controller!.text;
    final trial = initial == '17' ? '18' : '17';
    await tester.enterText(radius, trial);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Requests').last);
    await waitForText('Nearby requests');
    await tester.tap(find.text('Profile').last);
    await waitForText('Donor profile');
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<TextFormField>(radius).controller!.text, trial);
    await tester.enterText(radius, initial);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Requests').last);
    await waitForText('Nearby requests');
  });
}
