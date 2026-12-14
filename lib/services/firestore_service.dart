import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hotel_reservation_app/hotel_map/hotel.dart';
import 'package:hotel_reservation_app/reservation.dart';

/// All Firestore reads and writes live here, so screens and tests do not
/// talk to Firebase directly.
class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<void> saveReservation(Reservation r) {
    final user = FirebaseAuth.instance.currentUser;
    return _db.collection('reservations').add({
      ...r.toMap(),
      'userId': user?.uid,
      'userEmail': user?.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Hotel>> hotels() {
    return _db.collection('hotels').snapshots().map((snap) => [
          for (final doc in snap.docs)
            if (Hotel.tryParse(doc.id, doc.data()) case final hotel?) hotel,
        ]);
  }

  /// Adds the sample hotels once, when the collection is empty.
  Future<void> addSampleHotels() async {
    final batch = _db.batch();
    for (final h in sampleHotels) {
      batch.set(_db.collection('hotels').doc(h.id), h.toMap());
    }
    await batch.commit();
  }
}
