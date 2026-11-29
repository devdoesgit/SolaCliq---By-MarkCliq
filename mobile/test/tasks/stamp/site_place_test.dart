import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:solacliq/tasks/stamp/site_place.dart';

const _address =
    'B4, Block A, Qutab Institutional Area, New Delhi, Delhi 110016, India';

const _delhi = Placemark(
  street: _address,
  locality: 'New Delhi',
  administrativeArea: 'Delhi',
  country: 'India',
  postalCode: '110016',
);

/// The phone's geocoder, counting the calls.
class _Geocoder {
  new({this.offline = false, this.marks = const [_delhi]});

  final bool offline;
  final List<Placemark> marks;
  int calls = 0;

  Future<List<Placemark>> call(double lat, double lng) async {
    calls++;
    if (offline) throw Exception('IO_ERROR');
    return marks;
  }
}

void main() {
  SiteLookup lookup(_Geocoder geocoder) => SiteLookup(find: geocoder.call);

  test('finds the area and the full address', () async {
    final place = await lookup(_Geocoder()).find(28.54159, 77.182223);
    expect(place.area, 'New Delhi, Delhi, India');
    expect(place.address, _address);
  });

  test('one lookup per site: nearby photos reuse it', () async {
    final geocoder = _Geocoder();
    final places = lookup(geocoder);
    await places.find(28.54159, 77.182223);
    // About 20 m away.
    await places.find(28.54175, 77.18230);
    expect(geocoder.calls, 1);
    // A kilometre away is another site.
    await places.find(28.55059, 77.182223);
    expect(geocoder.calls, 2);
  });

  test('lookups running at once share one request', () async {
    final geocoder = _Geocoder();
    final places = lookup(geocoder);
    await Future.wait([
      places.find(28.54159, 77.182223),
      places.find(28.54160, 77.182224),
    ]);
    expect(geocoder.calls, 1);
  });

  test('offline: no place, and the next photo tries again', () async {
    final geocoder = _Geocoder(offline: true);
    final places = lookup(geocoder);
    expect(await places.find(28.54159, 77.182223), SitePlace.none);
    await places.find(28.54159, 77.182223);
    expect(geocoder.calls, 2);
  });

  test('too slow: no place, the photo is not held back', () async {
    final places = SiteLookup(
      find: (_, _) => Completer<List<Placemark>>().future,
      timeout: const Duration(milliseconds: 10),
    );
    expect(await places.find(1, 1), SitePlace.none);
  });

  test('nothing found: no place', () async {
    expect(await lookup(_Geocoder(marks: const [])).find(1, 1), SitePlace.none);
  });

  test('turned off (the demo): never asks', () async {
    final geocoder = _Geocoder();
    final places = SiteLookup(enabled: false, find: geocoder.call);
    expect(await places.find(1, 1), SitePlace.none);
    expect(geocoder.calls, 0);
  });

  test('blank parts are left out of the area', () {
    final place = SiteLookup.placeOf(
      const Placemark(
        street: 'Village Kharar, Punjab 140301, India',
        locality: '',
        subAdministrativeArea: 'Sahibzada Ajit Singh Nagar',
        administrativeArea: 'Punjab',
        country: 'India',
      ),
    );
    expect(place.area, 'Sahibzada Ajit Singh Nagar, Punjab, India');
  });
}
