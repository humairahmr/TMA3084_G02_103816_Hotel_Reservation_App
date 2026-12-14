import 'package:hotel_reservation_app/room_type.dart';

/// One booking, saved to the Firestore `reservations` collection.
class Reservation {
  const Reservation({
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.room,
    required this.breakfast,
  });

  final String guestName;
  final String phone;
  final DateTime checkIn;
  final int guests;
  final RoomPreference room;
  final bool breakfast;

  Map<String, dynamic> toMap() => {
        'guestName': guestName,
        'phone': phone,
        'checkIn': checkIn,
        'guests': guests,
        'room': room.name,
        'breakfast': breakfast,
      };
}
