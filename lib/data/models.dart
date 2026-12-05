const bloodTypes = ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'];
const areas = ['Campus', 'City centre', 'Harbour', 'Outskirts'];

typedef Json = Map<String, dynamic>;

class Donor {
  Donor.fromJson(Json json)
    : id = json['id'] as int,
      name = json['name'] as String,
      bloodType = json['blood_type'] as String,
      area = json['area'] as String,
      radius = json['radius_km'] as int,
      waitDays = json['wait_days'] as int,
      phone = json['phone'] as String? ?? '',
      lastDonation = json['last_donated_on'] as String?;
  final int id, radius, waitDays;
  final String name, bloodType, area, phone;
  final String? lastDonation;
}

class BloodRequest {
  BloodRequest.fromJson(Json json)
    : id = json['id'] as int,
      hospital = json['hospital'] as String,
      bloodType = json['blood_type'] as String,
      urgency = json['urgency'] as String,
      units = json['units'] as int,
      free = json['free'] as int,
      km = (json['km'] as num).toDouble(),
      status = json['status'] as String,
      address = json['address'] as String?,
      phone = json['hospital_phone'] as String?,
      point = (json['point'] as List?)?.cast<num>();
  final int id, units, free;
  final double km;
  final String hospital, bloodType, urgency, status;
  final String? address, phone;
  final List<num>? point;
}

class Donation {
  Donation.fromJson(Json json)
    : hospital = json['hospital'] as String,
      date = json['date'] as String;
  final String hospital, date;
}

class Dashboard {
  Dashboard.fromJson(Json json)
    : donor = Donor.fromJson(json['profile'] as Json),
      requests = (json['requests'] as List)
          .cast<Json>()
          .map(BloodRequest.fromJson)
          .toList(),
      history = (json['history'] as List)
          .cast<Json>()
          .map(Donation.fromJson)
          .toList();
  final Donor donor;
  final List<BloodRequest> requests;
  final List<Donation> history;
}
