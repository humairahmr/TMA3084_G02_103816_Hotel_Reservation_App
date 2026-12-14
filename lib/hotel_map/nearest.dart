import 'dart:math' as math;

import 'package:free_map/free_map.dart';

import 'package:hotel_reservation_app/hotel_map/hotel.dart';

/// Straight-line distance in metres between two points (haversine formula).
/// Pure Dart, so it can be unit tested without a device.
double distanceInMetres(LatLng a, LatLng b) {
  const earthRadius = 6371000.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLng = rad(b.longitude - a.longitude);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) *
          math.cos(rad(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadius * math.asin(math.sqrt(h));
}

/// The hotel closest to [me], or null when there are no hotels.
Hotel? findNearest(LatLng me, List<Hotel> hotels) {
  Hotel? best;
  var bestDistance = double.infinity;
  for (final hotel in hotels) {
    final d = distanceInMetres(me, hotel.position);
    if (d < bestDistance) {
      bestDistance = d;
      best = hotel;
    }
  }
  return best;
}

/// "850 m" under one kilometre, otherwise "3.6 km".
String formatDistance(double metres) {
  if (metres < 1000) return '${metres.round()} m';
  return '${(metres / 1000).toStringAsFixed(1)} km';
}

/// The text shown after the user taps Locate me (Part B, item 3).
String nearestHotelMessage(LatLng me, List<Hotel> hotels) {
  final nearest = findNearest(me, hotels);
  if (nearest == null) return 'No hotels found yet.';
  final d = distanceInMetres(me, nearest.position);
  return 'Nearest hotel: ${nearest.name} (${formatDistance(d)} away)';
}
