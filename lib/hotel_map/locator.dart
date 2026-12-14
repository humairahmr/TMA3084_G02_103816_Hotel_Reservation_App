import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';

enum LocateStatus { ok, serviceOff, denied, deniedForever }

/// The outcome of one Locate me tap.
class LocateResult {
  const LocateResult(this.status, [this.position]);

  final LocateStatus status;
  final LatLng? position;

  /// The message shown when we could not get a position (Part B, item 4).
  String get message => switch (status) {
        LocateStatus.ok => '',
        LocateStatus.serviceOff =>
          'Location is turned off. Turn on location in your phone settings.',
        LocateStatus.denied =>
          'Location permission denied. You can still browse the hotels on the map.',
        LocateStatus.deniedForever =>
          'Location permission is blocked. Allow it in Settings > Apps to use Locate me.',
      };
}

/// Real locator used in the app: checks the service, then the permission,
/// then reads the GPS position (same steps as Lesson 10, slide 26).
Future<LocateResult> locateUser() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    return const LocateResult(LocateStatus.serviceOff);
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied) {
    return const LocateResult(LocateStatus.denied);
  }
  if (permission == LocationPermission.deniedForever) {
    return const LocateResult(LocateStatus.deniedForever);
  }
  final p = await Geolocator.getCurrentPosition();
  return LocateResult(LocateStatus.ok, LatLng(p.latitude, p.longitude));
}
