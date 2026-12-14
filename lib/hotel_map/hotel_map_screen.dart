import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:free_map/free_map.dart';

import 'package:hotel_reservation_app/hotel_map/hotel.dart';
import 'package:hotel_reservation_app/hotel_map/locator.dart';
import 'package:hotel_reservation_app/hotel_map/nearest.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

/// FCSIT, UNIMAS (Lesson 10, slide 21).
const fcsit = LatLng(1.46829, 110.42905);

/// Marker tooltip: name, distance from FCSIT, then the address (issue #2).
String hotelTooltip(Hotel h) {
  final distance = formatDistance(distanceInMetres(fcsit, h.position));
  final title = '${h.name} · $distance from FCSIT';
  return h.address.isEmpty ? title : '$title\n${h.address}';
}

String _mapTilerKey() =>
    dotenv.isInitialized ? (dotenv.env['MAPTILER_KEY'] ?? '') : '';

class HotelMapScreen extends StatefulWidget {
  const HotelMapScreen({
    super.key,
    this.hotels,
    this.addSampleHotels,
    this.locate = locateUser,
    this.showTiles = true,
  });

  /// Leave null in the app (reads Firestore). Tests pass a fake list.
  final Stream<List<Hotel>>? hotels;

  /// Writes the sample hotels. Leave null in the app (uses Firestore).
  final Future<void> Function()? addSampleHotels;

  /// Leave as default in the app. Tests pass a fake that returns
  /// "denied" or a fixed position.
  final Future<LocateResult> Function() locate;

  /// Widget tests set this to false so no network tiles are loaded.
  final bool showTiles;

  @override
  State<HotelMapScreen> createState() => _HotelMapScreenState();
}

class _HotelMapScreenState extends State<HotelMapScreen> {
  final _map = MapController();
  late final Stream<List<Hotel>> _hotels =
      widget.hotels ?? FirestoreService().hotels();

  List<Hotel> _latest = const [];
  LatLng? _me;
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _locateMe() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final result = await widget.locate();
    if (!mounted) return;
    setState(() {
      _busy = false;
      final position = result.position;
      if (result.status != LocateStatus.ok || position == null) {
        _message = result.message;
        return;
      }
      _me = position;
      _message = nearestHotelMessage(position, _latest);
    });
    if (_me != null && result.status == LocateStatus.ok) {
      _map.move(_me!, 16);
    }
  }

  Future<void> _seed() async {
    setState(() => _busy = true);
    try {
      await (widget.addSampleHotels ?? FirestoreService().addSampleHotels)();
      _message = 'Sample hotels added.';
    } catch (_) {
      _message = 'Could not add hotels. Check the Firestore rules.';
    }
    if (mounted) setState(() => _busy = false);
  }

  void _zoomBy(double delta) =>
      _map.move(_map.camera.center, _map.camera.zoom + delta);

  Widget _button({
    required String tooltip,
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    Key? key,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tooltip(
        message: tooltip,
        child: ElevatedButton.icon(
          key: key,
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotels near FCSIT')),
      body: StreamBuilder<List<Hotel>>(
        stream: _hotels,
        builder: (context, snapshot) {
          _latest = snapshot.data ?? _latest;
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: fcsit,
                  initialZoom: 15,
                  minZoom: 5,
                  maxZoom: 19,
                ),
                children: [
                  if (widget.showTiles)
                    TileLayer(
                      urlTemplate:
                          'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                          '?key=${_mapTilerKey()}',
                      userAgentPackageName: 'com.dnhumaira.hotel_reservation_app',
                    ),
                  MarkerLayer(
                    rotate: true,
                    markers: [
                      for (final h in _latest)
                        Marker(
                          point: h.position,
                          width: 40,
                          height: 40,
                          child: Tooltip(
                            message: hotelTooltip(h),
                            child: const Icon(Icons.hotel,
                                color: Colors.red, size: 32),
                          ),
                        ),
                      if (_me != null)
                        Marker(
                          point: _me!,
                          width: 40,
                          height: 40,
                          child: const Tooltip(
                            message: 'You are here',
                            child: Icon(Icons.person_pin_circle,
                                color: Colors.blue, size: 36),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _button(
                      key: const ValueKey('locate-me'),
                      tooltip: 'Find your location and the nearest hotel',
                      icon: Icons.my_location,
                      label: _busy ? 'Locating...' : 'Locate me',
                      onPressed: _busy ? null : _locateMe,
                    ),
                    _button(
                      tooltip: 'Centre the map on FCSIT, UNIMAS',
                      icon: Icons.school,
                      label: 'FCSIT',
                      onPressed: () => _map.move(fcsit, 15),
                    ),
                    _button(
                      tooltip: 'Zoom in',
                      icon: Icons.zoom_in,
                      label: 'Zoom in',
                      onPressed: () => _zoomBy(1),
                    ),
                    _button(
                      tooltip: 'Zoom out',
                      icon: Icons.zoom_out,
                      label: 'Zoom out',
                      onPressed: () => _zoomBy(-1),
                    ),
                    if (snapshot.hasData && _latest.isEmpty)
                      _button(
                        tooltip: 'Write four sample hotels to Firestore',
                        icon: Icons.add_business,
                        label: 'Add sample hotels',
                        onPressed: _busy ? null : _seed,
                      ),
                  ],
                ),
              ),
              if (snapshot.hasError)
                const _MessageCard(text: 'Could not load hotels.'),
              if (_message != null) _MessageCard(text: _message!),
            ],
          );
        },
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 12,
      right: 12,
      bottom: 16,
      child: Card(
        key: const ValueKey('map-message'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
    );
  }
}
