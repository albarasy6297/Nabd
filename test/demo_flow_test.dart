import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabd/data/demo_service.dart';
import 'package:nabd/data/models.dart';
import 'package:nabd/main.dart';
import 'package:nabd/navigation.dart';
import 'package:nabd/state/donor_model.dart';
import 'package:nabd/ui/confirmation_page.dart';

void main() {
  test('filter chips narrow the request feed', () async {
    final vm = DonorModel(DemoHospital(delay: Duration.zero), AppNavigation());
    await vm.authenticate({'email': 'a@b.c', 'password': 'x'});
    // Sara is O-, who can give to every group.
    expect(vm.visibleRequests.map((r) => r.id), containsAll([41, 42, 43, 44]));
    vm.setFilter(RequestFilter.urgent);
    expect(vm.visibleRequests.every((r) => r.urgency == 'Urgent'), isTrue);
    vm.setFilter(RequestFilter.nearby);
    expect(vm.visibleRequests.every((r) => r.km <= 5), isTrue);
  });

  test('the feed follows the donor blood group', () async {
    final vm = DonorModel(DemoHospital(delay: Duration.zero), AppNavigation());
    await vm.authenticate({'email': 'a@b.c', 'password': 'x'});
    Future<void> changeTo(String blood) =>
        vm.saveProfile({'blood_type': blood});

    await changeTo('AB+');
    expect(vm.visibleRequests, isEmpty);

    // An accepted request stays after the group changes.
    await changeTo('O-');
    await vm.respond(41, 'accepted');
    await changeTo('AB+');
    expect(vm.visibleRequests.map((r) => r.id), [41]);
  });

  test('red-cell compatibility matches the server table', () {
    const donorsFor = {
      'O-': ['O-'],
      'O+': ['O-', 'O+'],
      'A-': ['O-', 'A-'],
      'A+': ['O-', 'O+', 'A-', 'A+'],
      'B-': ['O-', 'B-'],
      'B+': ['O-', 'O+', 'B-', 'B+'],
      'AB-': ['O-', 'A-', 'B-', 'AB-'],
      'AB+': bloodTypes,
    };
    for (final MapEntry(key: recipient, value: donors) in donorsFor.entries) {
      for (final donor in bloodTypes) {
        expect(
          canGive(donor, recipient),
          donors.contains(donor),
          reason: '$donor to $recipient',
        );
      }
    }
  });

  testWidgets('register, accept a request and see it pending in history', (
    tester,
  ) async {
    final nav = AppNavigation();
    final vm = DonorModel(DemoHospital(delay: Duration.zero), nav);
    await tester.pumpWidget(NabdApp(model: vm, navigation: nav));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('No account yet? Create one'));
    await tester.pumpAndSettle();
    expect(find.text('Join the Nabd donor network'), findsOneWidget);

    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(field('Full name'), 'Omar');
    await tester.enterText(field('Email'), 'omar@example.test');
    await tester.enterText(field('Password'), 'password1');
    await tester.enterText(field('Confirm password'), 'password1');
    await tester.tap(find.text('Blood group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('O-').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create account and start'));
    await tester.tap(find.text('Create account and start'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Omar'), findsOneWidget);

    await tester.tap(find.text('Central Hospital'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept request'));
    await tester.pumpAndSettle();
    expect(find.text('#REQ-41'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Back to home'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ConfirmationPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    expect(find.text('Pending (1)'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
