import 'dart:async';

import 'donor_service.dart';
import 'models.dart';

/// Red-cell compatibility: can [donor] give to [recipient]?
/// Same rule as the server's Matching::compatible.
bool canGive(String donor, String recipient) {
  final from = donor.substring(0, donor.length - 1); // 'AB+' -> 'AB'
  final to = recipient.substring(0, recipient.length - 1);
  final abo = from == 'O' || from == to || to == 'AB';
  final rh = donor.endsWith('-') || recipient.endsWith('+');
  return abo && rh;
}

/// In-memory stand-in for the hospital server, so every screen can be shown
/// without running Laravel. Data resets when the app restarts.
class DemoHospital implements DonorService {
  DemoHospital({this.delay = const Duration(milliseconds: 350)});
  final Duration delay;

  bool _session = false;
  Json _profile = {
    'id': 1,
    'name': 'Sara',
    'blood_type': 'O-',
    'area': 'Campus',
    'radius_km': 10,
    'wait_days': 0,
    'phone': '',
    'last_donated_on': '2026-10-14',
  };
  final List<Json> _requests = [
    _request(41, 'Central Hospital', 'O-', 'Urgent', 3, 1, 2.8),
    _request(42, 'University Hospital', 'O+', 'Urgent', 2, 0, 4.1),
    _request(43, 'Harbour Clinic', 'A+', 'Standard', 1, 0, 6.5),
    _request(44, 'Northside Medical Centre', 'B-', 'Standard', 2, 1, 8.9),
    _request(45, 'Test Data', 'B-', 'Standard', 4, 2, 2.4),
  ];
  final List<Json> _history = [
    {'hospital': 'Central Hospital', 'date': '2026-10-14'},
    {'hospital': 'Harbour Clinic', 'date': '2026-03-02'},
  ];

  static Json _request(
    int id,
    String hospital,
    String blood,
    String urgency,
    int units,
    int reserved,
    double km,
  ) => {
    'id': id,
    'hospital': hospital,
    'blood_type': blood,
    'urgency': urgency,
    'units': units,
    'free': units - reserved,
    'km': km,
    'status': 'new',
    'address': null,
    'point': null,
    'hospital_phone': null,
  };

  Future<void> _wait() => Future.delayed(delay);

  @override
  Future<bool> hasSession() async {
    await Future.delayed(delay * 3); // Long enough to see the splash screen.
    return _session;
  }

  @override
  Future<void> authenticate(Json fields, {required bool register}) async {
    await _wait();
    if (register) {
      _profile = {
        ..._profile,
        'name': fields['name'],
        'blood_type': fields['blood_type'],
        'area': fields['area'],
        'last_donated_on': fields['last_donated_on'],
      };
      _history.clear();
    }
    _session = true;
  }

  @override
  Future<Dashboard> load() async {
    await _wait();
    if (!_session) throw const ApiError('Sign in to continue.', 401);
    return Dashboard.fromJson({
      'profile': _profile,
      // Only requests this donor can give to. An accepted one stays visible
      // even if the blood group is changed afterwards, like on the server.
      'requests': [
        for (final r in _requests)
          if (r['status'] == 'accepted' ||
              canGive(
                _profile['blood_type'] as String,
                r['blood_type'] as String,
              ))
            Map.of(r),
      ],
      'history': [for (final h in _history) Map.of(h)],
    });
  }

  @override
  Future<void> respond(int id, String decision) async {
    await _wait();
    final r = _requests.firstWhere((item) => item.id == id);
    final wasAccepted = r['status'] == 'accepted';
    if (decision == 'accepted' && !wasAccepted) {
      if (r['free'] == 0) throw const ApiError('This request is already full.');
      r['free'] = (r['free'] as int) - 1;
    } else if (decision == 'declined' && wasAccepted) {
      r['free'] = (r['free'] as int) + 1;
    }
    final accepted = decision == 'accepted';
    r
      ..['status'] = decision
      ..['address'] = accepted
          ? '${r['hospital']}, blood bank, ground floor'
          : null
      ..['point'] = accepted ? [32.1167, 20.0667] : null
      ..['hospital_phone'] = accepted ? '0910000000' : null;
  }

  @override
  Future<void> saveProfile(Json fields) async {
    await _wait();
    _profile = {..._profile, ...fields};
  }

  @override
  Future<void> signOut() async {
    await _wait();
    _session = false;
  }
}

extension on Json {
  int get id => this['id'] as int;
}
