import 'package:flutter_test/flutter_test.dart';
import 'package:solacliq/tasks/data/task_models.dart';
import 'package:solacliq/tasks/stamp/site_place.dart';
import 'package:solacliq/tasks/stamp/stamp_text.dart';

void main() {
  final fix = CaptureFix(
    lat: 28.54159,
    lng: -77.182223,
    accuracyM: 6.4,
    takenAt: DateTime.utc(2024, 9, 18, 7, 35),
  );

  test('lays out the reference: area, address, lat, long, time', () {
    final text = StampText.of(
      fix,
      const SitePlace(
        area: 'New Delhi, Delhi, India',
        address: 'B4, Block A, Qutab Institutional Area, New Delhi 110016',
      ),
    );
    expect(text.lines, [
      'New Delhi, Delhi, India',
      'B4, Block A, Qutab Institutional Area, New Delhi 110016',
      'Lat 28.541590°',
      'Long -77.182223°',
      StampText.stampTime(fix.takenAt),
    ]);
  });

  test('leaves the address lines out when none was found', () {
    expect(StampText.of(fix, SitePlace.none).lines, hasLength(3));
  });

  test('noon and midnight read 12 PM and 12 AM', () {
    final noon = DateTime(2026, 11, 29, 12, 5);
    final midnight = DateTime(2026, 11, 29, 0, 5);
    expect(StampText.stampTime(noon), startsWith('29/11/26 12:05 PM GMT '));
    expect(StampText.stampTime(midnight), startsWith('29/11/26 12:05 AM GMT '));
  });

  test("time is the phone's, with its offset from GMT", () {
    final at = DateTime.utc(2024, 9, 18, 7, 35);
    final local = at.toLocal();
    final time = StampText.stampTime(at);
    expect(time, startsWith('18/09/24 '));
    expect(
      time,
      matches(RegExp(r'^\d\d/\d\d/\d\d \d\d:\d\d [AP]M GMT [+-]\d\d:\d\d$')),
    );
    final minutes = local.timeZoneOffset.inMinutes.abs();
    final hh = (minutes ~/ 60).toString().padLeft(2, '0');
    expect(time, endsWith('$hh:${(minutes % 60).toString().padLeft(2, '0')}'));
  });
}
