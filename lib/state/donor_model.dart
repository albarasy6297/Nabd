import 'package:flutter/foundation.dart';

import '../data/donor_service.dart';
import '../data/models.dart';
import '../navigation.dart';

enum RequestFilter { all, urgent, nearby }

class DonorModel extends ChangeNotifier {
  DonorModel(this.service, this.navigation);
  final DonorService service;
  final DonorNavigation navigation;
  Dashboard? dashboard;
  bool signedIn = false, starting = true, busy = false;
  bool _refreshing = false;
  int _revision = 0;
  String? error;
  void Function(BloodRequest)? onNewMatch;
  RequestFilter filter = RequestFilter.all;

  /// Requests on the home feed after the selected filter chip is applied.
  List<BloodRequest> get visibleRequests {
    final all = dashboard?.requests ?? const <BloodRequest>[];
    return switch (filter) {
      RequestFilter.all => all,
      RequestFilter.urgent => all.where((r) => r.urgency == 'Urgent').toList(),
      RequestFilter.nearby => all.where((r) => r.km <= 5).toList(),
    };
  }

  /// Requests the donor accepted that staff have not completed yet.
  List<BloodRequest> get pledges => [
    for (final r in dashboard?.requests ?? const <BloodRequest>[])
      if (r.status == 'accepted') r,
  ];

  void setFilter(RequestFilter value) {
    filter = value;
    notifyListeners();
  }

  Future<void> restore() async {
    try {
      signedIn = await service.hasSession();
      if (signedIn) await refresh();
    } finally {
      starting = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (!signedIn || busy || _refreshing) return;
    final revision = _revision;
    _refreshing = true;
    try {
      final next = await service.load();
      if (revision != _revision) return;
      final previous = dashboard?.requests.map((r) => r.id).toSet();
      dashboard = next;
      error = null;
      if (previous != null) {
        final added = next.requests.where(
          (r) => !previous.contains(r.id) && r.status == 'new',
        );
        if (added.isNotEmpty) onNewMatch?.call(added.first);
      }
    } on ApiError catch (e) {
      if (revision == _revision) await _handle(e);
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  Future<void> _handle(ApiError e) async {
    if (e.status == 401 && signedIn) {
      await _forgetSession();
      navigation.home();
    }
    error = e.status == 401
        ? 'Your session expired. Sign in again.'
        : e.message;
  }

  Future<bool> _change(Future<void> Function() action) async {
    if (busy) return false;
    _revision++;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      if (signedIn) dashboard = await service.load();
      return true;
    } on ApiError catch (e) {
      await _handle(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> authenticate(Json fields, {bool register = false}) =>
      _change(() async {
        await service.authenticate(fields, register: register);
        signedIn = true;
      });

  Future<bool> register(Json fields) async {
    final ok = await authenticate(fields, register: true);
    if (ok) navigation.home();
    return ok;
  }

  void openRequest(int id) => navigation.openRequest(id);
  void openRegister() {
    error = null;
    navigation.openRegister();
  }

  Future<bool> accept(int id) async {
    final ok = await respond(id, 'accepted');
    if (ok) navigation.openConfirmation(id);
    return ok;
  }

  Future<bool> respond(int id, String decision) =>
      _change(() => service.respond(id, decision));
  Future<bool> saveProfile(Json fields) =>
      _change(() => service.saveProfile(fields));

  static String? radiusError(String value) {
    final radius = int.tryParse(value);
    return radius == null || radius < 1 || radius > 100
        ? 'Use a distance from 1 to 100 km.'
        : null;
  }

  Future<void> _forgetSession() async {
    try {
      await service.signOut();
    } on ApiError {
      // The local token is removed even if the network is unavailable.
    }
    signedIn = false;
    dashboard = null;
  }

  Future<void> signOut() async {
    await _change(_forgetSession);
    navigation.home();
  }
}
