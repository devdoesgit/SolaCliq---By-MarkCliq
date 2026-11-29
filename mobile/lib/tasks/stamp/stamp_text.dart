import 'package:equatable/equatable.dart';
import 'package:solacliq/tasks/data/task_models.dart';
import 'package:solacliq/tasks/stamp/site_place.dart';

/// The words on a proof photo's stamp (F24), laid out as the owner's
/// "GPS Map Camera" reference: area, address, latitude, longitude, time.
class StampText extends Equatable {
  const new({
    required this.lat,
    required this.lng,
    required this.time,
    this.area,
    this.address,
  });

  /// Lines left out when the address wasn't found.
  factory of(CaptureFix fix, SitePlace place) => StampText(
    area: place.area,
    address: place.address,
    lat: 'Lat ${fix.lat.toStringAsFixed(6)}°',
    lng: 'Long ${fix.lng.toStringAsFixed(6)}°',
    time: stampTime(fix.takenAt),
  );

  final String? area;
  final String? address;
  final String lat;
  final String lng;
  final String time;

  /// Top to bottom, the first one larger.
  List<String> get lines => [?area, ?address, lat, lng, time];

  /// The phone's time at capture with its offset: `29/11/26 11:42 AM GMT +05:30`.
  static String stampTime(DateTime at) {
    final local = at.toLocal();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final minutes = offset.inMinutes.abs();
    String two(int n) => n.toString().padLeft(2, '0');
    final zone = 'GMT $sign${two(minutes ~/ 60)}:${two(minutes % 60)}';
    /*
      Written out rather than with intl's DateFormat, which needs locale
      data loaded first: the stamp must never fail for that
    */
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final half = local.hour < 12 ? 'AM' : 'PM';
    final date =
        '${two(local.day)}/${two(local.month)}/'
        '${two(local.year % 100)}';
    return '$date ${two(hour)}:${two(local.minute)} $half $zone';
  }

  @override
  List<Object?> get props => [area, address, lat, lng, time];
}
