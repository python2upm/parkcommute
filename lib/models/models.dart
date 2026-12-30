import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _date(Object? v) => v is Timestamp ? v.toDate() : DateTime.now();

class Station {
  Station.fromDoc(DocumentSnapshot<Map<String, dynamic>> d)
      : id = d.id,
        name = d['name'],
        line = d['line'],
        lotType = d['lotType'],
        total = d['totalSlots'],
        available = d['availableSlots'];
  final String id, name, line, lotType;
  final int total, available;
  String get status => available <= 0
      ? 'Full'
      : available <= total * 0.2 ? 'Filling Fast' : 'Available';
}

class Reservation {
  Reservation.fromDoc(DocumentSnapshot<Map<String, dynamic>> d)
      : id = d.id,
        stationName = d['stationName'],
        plate = d['vehiclePlate'],
        status = d['status'],
        expiresAt = _date(d['expiresAt']);
  final String id, stationName, plate, status;
  final DateTime expiresAt;
}

class AppUser {
  AppUser.fromMap(Map<String, dynamic>? m)
      : plate = m?['vehiclePlate'] ?? '',
        activeReservationId = m?['activeReservationId'];
  final String plate;
  final String? activeReservationId;
}
