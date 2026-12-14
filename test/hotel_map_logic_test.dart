import 'package:flutter_test/flutter_test.dart';
import 'package:free_map/free_map.dart';
import 'package:hotel_reservation_app/hotel_map/hotel.dart';
import 'package:hotel_reservation_app/hotel_map/locator.dart';
import 'package:hotel_reservation_app/hotel_map/nearest.dart';

const fcsit = LatLng(1.46829, 110.42905);
const summerMall = LatLng(1.45502, 110.45881);

const hotels = [
  Hotel(id: 'far', name: 'Far Hotel', position: summerMall),
  Hotel(id: 'near', name: 'Near Inn', position: LatLng(1.46780, 110.43010)),
  Hotel(id: 'mid', name: 'Mid Lodge', position: LatLng(1.46520, 110.42762)),
];

void main() {
  group('distanceInMetres', () {
    test('same point is zero', () {
      expect(distanceInMetres(fcsit, fcsit), 0);
    });
    test('FCSIT to Summer Mall is about 3.6 km', () {
      expect(distanceInMetres(fcsit, summerMall), closeTo(3622, 5));
    });
    test('is symmetric', () {
      expect(distanceInMetres(fcsit, summerMall),
          closeTo(distanceInMetres(summerMall, fcsit), 0.001));
    });
  });

  group('findNearest', () {
    test('returns null for an empty list', () {
      expect(findNearest(fcsit, const []), isNull);
    });
    test('picks the closest hotel', () {
      expect(findNearest(fcsit, hotels)!.id, 'near');
    });
    test('single hotel is always the nearest', () {
      expect(findNearest(fcsit, [hotels.first])!.id, 'far');
    });
  });

  group('formatDistance', () {
    test('metres under 1 km', () => expect(formatDistance(129.4), '129 m'));
    test('kilometres with one decimal',
        () => expect(formatDistance(3622), '3.6 km'));
    test('exactly 1000 m', () => expect(formatDistance(1000), '1.0 km'));
  });

  group('nearestHotelMessage', () {
    test('names the nearest hotel and distance', () {
      expect(nearestHotelMessage(fcsit, hotels),
          'Nearest hotel: Near Inn (129 m away)');
    });
    test('handles no hotels', () {
      expect(nearestHotelMessage(fcsit, const []), 'No hotels found yet.');
    });
  });

  group('Hotel.tryParse', () {
    test('reads a valid document', () {
      final h = Hotel.tryParse('h1',
          {'name': 'Riverside', 'latitude': 1.5, 'longitude': 110.3})!;
      expect(h.name, 'Riverside');
      expect(h.position.latitude, 1.5);
    });
    test('accepts whole numbers', () {
      expect(Hotel.tryParse('h1', {'latitude': 1, 'longitude': 110}), isNotNull);
    });
    test('missing latitude returns null', () {
      expect(Hotel.tryParse('h1', {'name': 'X', 'longitude': 110.3}), isNull);
    });
    test('latitude stored as text returns null', () {
      expect(Hotel.tryParse('h1', {'latitude': '1.5', 'longitude': 110.3}),
          isNull);
    });
    test('out of range returns null', () {
      expect(Hotel.tryParse('h1', {'latitude': 95, 'longitude': 110}), isNull);
    });
    test('blank name becomes Unnamed hotel', () {
      final h =
          Hotel.tryParse('h1', {'name': ' ', 'latitude': 1, 'longitude': 110})!;
      expect(h.name, 'Unnamed hotel');
    });
  });

  group('LocateResult.message', () {
    test('each failure has a message', () {
      for (final s in LocateStatus.values.where((s) => s != LocateStatus.ok)) {
        expect(LocateResult(s).message, isNotEmpty);
      }
    });
    test('denied message mentions permission', () {
      expect(const LocateResult(LocateStatus.denied).message,
          contains('permission denied'));
    });
  });

  group('Hotel extras', () {
    test('reads the optional address', () {
      final h = Hotel.tryParse('h1', {
        'name': 'A',
        'latitude': 1.0,
        'longitude': 110.0,
        'address': 'Jalan 1',
      })!;
      expect(h.address, 'Jalan 1');
    });
    test('toMap round-trips through tryParse', () {
      for (final sample in sampleHotels) {
        final back = Hotel.tryParse(sample.id, sample.toMap())!;
        expect(back.name, sample.name);
        expect(back.position, sample.position);
        expect(back.address, sample.address);
      }
    });
    test('there are four sample hotels with unique ids', () {
      expect(sampleHotels.map((h) => h.id).toSet().length, 4);
    });
  });
}
