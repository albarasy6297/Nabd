import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabd/data/donor_service.dart';
import 'package:nabd/data/models.dart';
import 'package:nabd/main.dart';
import 'package:nabd/navigation.dart';
import 'package:nabd/state/donor_model.dart';

Dashboard snapshot({String status = 'new'}) => Dashboard.fromJson({
  'profile': {
    'id': 1,
    'name': 'Sara',
    'blood_type': 'O-',
    'area': 'Campus',
    'radius_km': 10,
    'wait_days': 0,
  },
  'requests': [
    {
      'id': 7,
      'hospital': 'Central Hospital',
      'blood_type': 'O-',
      'urgency': 'Urgent',
      'units': 2,
      'free': 1,
      'km': 2.8,
      'status': status,
      'address': status == 'accepted' ? 'Training wing' : null,
      'point': status == 'accepted' ? [32.1, 20.0] : null,
    },
  ],
  'history': [],
});

class FakeHospital extends Fake implements DonorService {
  Dashboard data = snapshot();
  Completer<void>? pause;
  int calls = 0;
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<Dashboard> load() async => data;
  @override
  Future<void> respond(int id, String decision) async {
    calls++;
    if (pause != null) await pause!.future;
    data = snapshot(status: decision);
  }
}

void main() {
  test('the travel radius accepts the two boundaries', () {
    for (final invalid in ['', 'two', '0', '101']) {
      expect(DonorModel.radiusError(invalid), isNotNull);
    }
    expect(DonorModel.radiusError('1'), isNull);
    expect(DonorModel.radiusError('100'), isNull);
  });
  test('two quick taps send one response', () async {
    final service = FakeHospital()..pause = Completer<void>();
    final vm = DonorModel(service, AppNavigation());
    await vm.restore();
    final first = vm.respond(7, 'accepted');
    expect(await vm.respond(7, 'accepted'), isFalse);
    service.pause!.complete();
    expect(await first, isTrue);
    expect(service.calls, 1);
    expect(vm.dashboard!.requests.single.status, 'accepted');
  });
  testWidgets('request route restores by ID and accepts a response', (
    tester,
  ) async {
    final nav = AppNavigation();
    final vm = DonorModel(FakeHospital(), nav);
    await tester.pumpWidget(NabdApp(model: vm, navigation: nav));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Central Hospital'));
    await tester.pumpAndSettle();
    expect(find.text('Request details'), findsOneWidget);
    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.text('Request details'), findsOneWidget);
    await tester.tap(find.text('Accept request'));
    await tester.pumpAndSettle();
    expect(find.text('Thank you, your pledge is recorded!'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('You accepted this request.'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Nearby requests'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
