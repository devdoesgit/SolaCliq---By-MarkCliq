import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart';

/// Where a photo was taken, in words: its area and address. Either can be
/// missing (offline, no Google Play services, nothing found); the stamp
/// is drawn without them.
class SitePlace extends Equatable {
  const new({this.area, this.address});

  /// City, state, country, e.g. "New Delhi, Delhi, India".
  final String? area;

  /// The full address with the PIN code.
  final String? address;

  static const none = SitePlace();

  @override
  List<Object?> get props => [area, address];
}

/// The phone's addresses for a position, nearest first.
typedef FindPlacemarks = Future<List<Placemark>> Function(double, double);

/// Looks up [SitePlace]s with the phone's own geocoder (Android's, backed
/// by Google Play services): no key, no account, no cost (F24).
///
/// One lookup per site: a place found within [reuseWithinM] of an earlier
/// one is reused, so a task's photos ask once.
class SiteLookup {
  new({
    this.enabled = true,
    FindPlacemarks? find,
    this.timeout = const Duration(seconds: 3),
    // A private field can't be a named parameter's initializing formal.
    // ignore: prefer_initializing_formals
  }) : _find = find;

  /// Off in the demo, which never goes online.
  final bool enabled;
  final Duration timeout;

  /*
    The platform geocoder is made on first use, so building a SiteLookup
    (as the app does at start, and tests do) touches no plugin
  */
  FindPlacemarks? _find;
  FindPlacemarks get _placemarks =>
      _find ??= Geocoding(locale: const Locale('en', 'IN'))
          .placemarkFromCoordinates;

  static const reuseWithinM = 100.0;

  final _found = <({double lat, double lng}), SitePlace>{};
  final _running = <({double lat, double lng}), Future<SitePlace>>{};

  /// The place at [lat], [lng], within [timeout]. Never throws.
  Future<SitePlace> find(double lat, double lng) {
    if (!enabled) return Future.value(SitePlace.none);
    for (final MapEntry(:key, :value) in _found.entries) {
      if (_distanceM(key.lat, key.lng, lat, lng) <= reuseWithinM) {
        return Future.value(value);
      }
    }
    for (final MapEntry(:key, :value) in _running.entries) {
      if (_distanceM(key.lat, key.lng, lat, lng) <= reuseWithinM) {
        return value;
      }
    }
    final at = (lat: lat, lng: lng);
    /*
      Not awaited: whenComplete waits for a Future its callback returns,
      and `remove` returns this very lookup, which would then wait for
      itself
    */
    final lookup = _lookup(lat, lng).whenComplete(() {
      unawaited(_running.remove(at));
    });
    _running[at] = lookup;
    return lookup;
  }

  Future<SitePlace> _lookup(double lat, double lng) async {
    try {
      final marks = await _placemarks(lat, lng).timeout(timeout);
      final place = marks.isEmpty ? SitePlace.none : placeOf(marks.first);
      // Nothing found is tried again on the next photo.
      if (place.address != null) _found[(lat: lat, lng: lng)] = place;
      return place;
    } on Object {
      // Offline, too slow, no geocoder on this phone: no address.
      return SitePlace.none;
    }
  }

  /// The area and address of [mark]. Android puts the whole formatted
  /// address in its first line ([Placemark.street]).
  static SitePlace placeOf(Placemark mark) {
    String? text(String? s) => (s == null || s.trim().isEmpty) ? null : s;
    final area = [
      text(mark.locality) ?? text(mark.subAdministrativeArea),
      text(mark.administrativeArea),
      text(mark.country),
    ].nonNulls.toSet().join(', ');
    return SitePlace(
      area: area.isEmpty ? null : area,
      address: text(mark.street),
    );
  }

  static double _distanceM(double lat1, double lng1, double lat2, double lng2) {
    const earthM = 6371000.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLng = rad(lng2 - lng1);
    final a =
        pow(sin(dLat / 2), 2) +
        cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLng / 2), 2);
    return 2 * earthM * asin(sqrt(a));
  }
}
