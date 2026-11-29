import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:solacliq/tasks/data/task_models.dart';
import 'package:solacliq/tasks/stamp/photo_stamper.dart';
import 'package:solacliq/tasks/stamp/site_place.dart';
import 'package:solacliq/tasks/stamp/stamp_text.dart';

void main() {
  final fix = CaptureFix(
    lat: 28.54159,
    lng: 77.182223,
    accuracyM: 6.4,
    takenAt: DateTime.utc(2024, 9, 18, 7, 35, 12),
  );

  // A plain grey camera photo, 320 x 240.
  final photo = img.encodeJpg(
    img.Image(width: 320, height: 240)..clear(img.ColorRgb8(128, 128, 128)),
  );

  double seconds(img.IfdValue? value) {
    final r = (value! as img.IfdValueRational).value;
    return r[0].toDouble() + r[1].toDouble() / 60 + r[2].toDouble() / 3600;
  }

  testWidgets('draws the box on the photo and keeps its size', (tester) async {
    final drawn = (await tester.runAsync(
      () => drawStamp(
        photo: photo,
        text: StampText.of(
          fix,
          const SitePlace(area: 'New Delhi, Delhi, India'),
        ),
        company: 'Sun Solar',
      ),
    ))!;
    expect((drawn.width, drawn.height), (320, 240));
    final out = img.Image.fromBytes(
      width: drawn.width,
      height: drawn.height,
      bytes: drawn.rgba.buffer,
      numChannels: 4,
    );
    // The top is untouched; the bottom is darkened by the box.
    expect(out.getPixel(160, 10).r, closeTo(128, 4));
    expect(out.getPixel(1, 239).r, closeTo(128, 4));
    expect(out.getPixel(160, 230).r, lessThan(100));
  });

  test('the JPEG carries GPS, its accuracy and the capture time', () {
    final jpeg = encodeStamped((
      drawn: (
        width: 4,
        height: 2,
        rgba: Uint8List.fromList(List.filled(4 * 2 * 4, 200)),
      ),
      fix: fix,
    ));
    final exif = img.decodeJpgExif(jpeg)!;
    final gps = exif.gpsIfd;
    expect(gps[0x0001].toString(), 'N');
    expect(seconds(gps[0x0002]), closeTo(28.54159, 1e-6));
    expect(gps[0x0003].toString(), 'E');
    expect(seconds(gps[0x0004]), closeTo(77.182223, 1e-6));
    expect(gps[0x001D].toString(), '2024:09:18');
    expect((gps[0x001F]! as img.IfdValueRational).value.first.toDouble(), 6.4);
    final local = fix.takenAt.toLocal();
    expect(
      exif.exifIfd['DateTimeOriginal'].toString(),
      startsWith('${local.year}:'),
    );
  });

  test('south and west are kept as refs, not signs', () {
    final exif = stampExif(
      CaptureFix(
        lat: -33.5,
        lng: -70.25,
        accuracyM: 3,
        takenAt: DateTime.utc(2026),
      ),
    );
    expect(exif.gpsIfd[0x0001].toString(), 'S');
    expect(exif.gpsIfd[0x0003].toString(), 'W');
    expect(seconds(exif.gpsIfd[0x0002]), closeTo(33.5, 1e-6));
  });
}
