import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class ParkingException implements Exception {
  ParkingException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ParkingService {
  final db = FirebaseFirestore.instance;
  static const hold = Duration(minutes: 10);

  Stream<List<Station>> stations() => db
      .collection('stations')
      .snapshots()
      .map((s) => s.docs.map(Station.fromDoc).toList());
  Stream<Station> station(String id) =>
      db.doc('stations/$id').snapshots().map(Station.fromDoc);
  Stream<AppUser> user(String uid) =>
      db.doc('users/$uid').snapshots().map((d) => AppUser.fromMap(d.data()));
  Stream<Reservation> reservation(String id) => db
      .doc('reservations/$id')
      .snapshots()
      .where((d) => d.exists)
      .map(Reservation.fromDoc);

  Future<void> reserve(String uid, String stationId) {
    final userRef = db.doc('users/$uid');
    final stationRef = db.doc('stations/$stationId');
    final resRef = db.collection('reservations').doc();
    return db.runTransaction((tx) async {
      final user = AppUser.fromMap((await tx.get(userRef)).data());
      final station = Station.fromDoc(await tx.get(stationRef));
      // Transactions cannot run queries, so the user doc holds the active ID.
      if (user.activeReservationId != null) {
        throw ParkingException('You already have an active reservation.');
      }
      if (station.available <= 0) throw ParkingException('This lot is full.');
      tx.update(stationRef, {
        'availableSlots': min(station.available - 1, station.total),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(resRef, {
        'userId': uid,
        'stationId': stationId,
        'stationName': station.name,
        'vehiclePlate': user.plate,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(DateTime.now().add(hold)),
      });
      tx.set(userRef, {'activeReservationId': resRef.id}, SetOptions(merge: true));
    });
  }

  /// status: checked_in, cancelled or expired. Safe to call twice.
  Future<void> close(String uid, String resId, String status) {
    final resRef = db.doc('reservations/$resId');
    return db.runTransaction((tx) async {
      final res = await tx.get(resRef);
      if (res.data()?['status'] != 'active') return;
      final stationRef = db.doc('stations/${res['stationId']}');
      final station = Station.fromDoc(await tx.get(stationRef));
      var next = status;
      final expiry = (res['expiresAt'] as Timestamp).toDate();
      if (next == 'checked_in' && !DateTime.now().isBefore(expiry)) {
        next = 'expired';
      }
      tx.update(resRef, {'status': next});
      tx.set(db.doc('users/$uid'), {'activeReservationId': null},
          SetOptions(merge: true));
      // A checked-in car still occupies its bay.
      if (next != 'checked_in') {
        tx.update(stationRef, {
          'availableSlots': (station.available + 1).clamp(0, station.total),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }
}
