import 'package:free_map/free_map.dart';

/// One hotel document from the Firestore `hotels` collection.
///   name:      string
///   latitude:  number
///   longitude: number
///   address:   string (optional)
class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.position,
    this.address = '',
  });

  final String id;
  final String name;
  final LatLng position;
  final String address;

  /// Returns null when latitude or longitude is missing or out of range,
  /// so one bad document cannot crash the map.
  static Hotel? tryParse(String id, Map<String, dynamic> data) {
    final lat = data['latitude'];
    final lng = data['longitude'];
    if (lat is! num || lng is! num) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    final name = data['name'];
    final address = data['address'];
    return Hotel(
      id: id,
      name: (name is String && name.trim().isNotEmpty) ? name : 'Unnamed hotel',
      position: LatLng(lat.toDouble(), lng.toDouble()),
      address: address is String ? address : '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'address': address,
      };
}

/// Sample hotels around FCSIT, UNIMAS, written to Firestore by the
/// "Add sample hotels" button. Rename or move them in the console.
const sampleHotels = [
  Hotel(
    id: 'campus-view',
    name: 'Campus View Hotel',
    position: LatLng(1.46520, 110.42762),
    address: 'Near UNIMAS east campus, Kota Samarahan',
  ),
  Hotel(
    id: 'riverside-inn',
    name: 'Riverside Inn',
    position: LatLng(1.47200, 110.43350),
    address: 'Jalan Datuk Mohammad Musa, Kota Samarahan',
  ),
  Hotel(
    id: 'summer-suites',
    name: 'Summer Mall Suites',
    position: LatLng(1.45502, 110.45881),
    address: 'Beside Summer Mall, Kota Samarahan',
  ),
  Hotel(
    id: 'gateway-hotel',
    name: 'Kuching Gateway Hotel',
    position: LatLng(1.49000, 110.38000),
    address: 'Kuching to Samarahan Expressway',
  ),
];
