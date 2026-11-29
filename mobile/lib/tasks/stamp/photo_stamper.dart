import 'dart:math';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:sola_ui/sola_ui.dart';
import 'package:solacliq/tasks/data/task_models.dart';
import 'package:solacliq/tasks/stamp/site_place.dart';
import 'package:solacliq/tasks/stamp/stamp_text.dart';

/// Geotags a proof photo (F24): draws the owner's "GPS Map Camera" style
/// stamp (text only, no map) onto it and writes GPS and the capture time
/// into its EXIF.
///
/// Done on the phone before upload; the stamped photo is the only copy.
class PhotoStamper {
  new(this._places);

  final SiteLookup _places;

  /// Starts looking up the place early, so a photo taken there is quick.
  void prepare(double lat, double lng) => _places.find(lat, lng).ignore();

  /// [photo] (a camera JPEG) stamped with [fix], [company] and, when
  /// given, its [logo]; a JPEG.
  Future<Uint8List> stamp({
    required Uint8List photo,
    required CaptureFix fix,
    required String company,
    ui.Image? logo,
  }) async {
    final place = await _places.find(fix.lat, fix.lng);
    final drawn = await drawStamp(
      photo: photo,
      text: StampText.of(fix, place),
      company: company,
      logo: logo,
    );
    return await compute(encodeStamped, (drawn: drawn, fix: fix));
  }
}

/// A drawn photo's pixels, RGBA, row by row.
typedef StampedPixels = ({int width, int height, Uint8List rgba});

/*
  The stamp's look, from the reference rather than the app's theme: it
  is part of the photo, read on any screen or print
*/
const Color _boxColor = Color(0x99000000);
const Color _textColor = Color(0xFFFFFFFF);

/// Draws [text] in a dark rounded box along the bottom of [photo], with a
/// badge of [company] (and [logo]) above it.
Future<StampedPixels> drawStamp({
  required Uint8List photo,
  required StampText text,
  required String company,
  ui.Image? logo,
}) async {
  final shot = await _decode(photo);
  try {
    final width = shot.width.toDouble();
    final height = shot.height.toDouble();
    // Sizes follow the shorter side, so portrait and landscape match.
    final u = min(width, height) / 100;
    final margin = 1.6 * u;
    final pad = 2.2 * u;
    final boxWidth = width - 2 * margin;
    final textWidth = boxWidth - 2 * pad;

    final lines = [
      for (final (i, line) in text.lines.indexed)
        _paragraph(
          line,
          size: i == 0 && text.area != null ? 3.6 * u : 3.0 * u,
          width: textWidth,
          maxLines: line == text.address ? 2 : 1,
        ),
    ];
    final gap = 0.5 * u;
    final textHeight =
        lines.fold<double>(0, (sum, p) => sum + p.height) +
        gap * (lines.length - 1);
    final boxHeight = textHeight + 2 * pad;
    final box = Rect.fromLTWH(
      margin,
      height - margin - boxHeight,
      boxWidth,
      boxHeight,
    );

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawImage(shot, Offset.zero, Paint());
    final fill = Paint()..color = _boxColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(2 * u)),
      fill,
    );

    final x = box.left + pad;
    var y = box.top + (boxHeight - textHeight) / 2;
    for (final line in lines) {
      canvas.drawParagraph(line, Offset(x, y));
      y += line.height + gap;
    }

    _drawBadge(
      canvas,
      company: company,
      logo: logo,
      right: box.right,
      bottom: box.top - 0.8 * u,
      u: u,
      maxWidth: boxWidth * 0.7,
    );

    final picture = recorder.endRecording();
    final out = await picture.toImage(shot.width, shot.height);
    picture.dispose();
    try {
      final data = await out.toByteData();
      return (
        width: out.width,
        height: out.height,
        rgba: data!.buffer.asUint8List(),
      );
    } finally {
      out.dispose();
    }
  } finally {
    shot.dispose();
  }
}

void _drawBadge(
  Canvas canvas, {
  required String company,
  required ui.Image? logo,
  required double right,
  required double bottom,
  required double u,
  required double maxWidth,
}) {
  final pad = 1.2 * u;
  final logoHeight = 4.0 * u;
  final logoWidth = logo == null
      ? 0.0
      : min(logoHeight * logo.width / logo.height, logoHeight * 3);
  final logoGap = logo == null ? 0.0 : pad;
  final name = _paragraph(
    company,
    size: 3.2 * u,
    width: maxWidth - 2 * pad - logoWidth - logoGap,
    weight: FontWeight.w600,
  );
  final nameWidth = min(name.maxIntrinsicWidth, name.width);
  final height = max(logoHeight, name.height) + 2 * pad;
  final badge = Rect.fromLTRB(
    right - (nameWidth + logoWidth + logoGap + 2 * pad),
    bottom - height,
    right,
    bottom,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(badge, Radius.circular(1.6 * u)),
    Paint()..color = _boxColor,
  );
  var x = badge.left + pad;
  if (logo != null) {
    // On a white tile, so a dark logo shows on the dark badge.
    final tile = Rect.fromLTWH(
      x,
      badge.top + (height - logoHeight) / 2,
      logoWidth,
      logoHeight,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(tile.inflate(0.3 * u), Radius.circular(u)),
        Paint()..color = SolaColors.surface,
      )
      ..drawImageRect(
        logo,
        Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
        tile,
        Paint()..filterQuality = FilterQuality.medium,
      );
    x += logoWidth + logoGap;
  }
  canvas.drawParagraph(name, Offset(x, badge.top + (height - name.height) / 2));
}

ui.Paragraph _paragraph(
  String text, {
  required double size,
  required double width,
  int maxLines = 1,
  FontWeight weight = FontWeight.w500,
}) {
  final builder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            fontFamily: solaSansFontFamily,
            fontSize: size,
            height: 1.25,
            maxLines: maxLines,
            ellipsis: '…',
          ),
        )
        ..pushStyle(ui.TextStyle(color: _textColor, fontWeight: weight))
        ..addText(text);
  return builder.build()..layout(ui.ParagraphConstraints(width: width));
}

Future<ui.Image> _decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

/// [args]' pixels as a JPEG (quality 85) with GPS, its accuracy and the
/// capture time in the EXIF. Run off the UI thread.
Uint8List encodeStamped(({StampedPixels drawn, CaptureFix fix}) args) {
  final (:drawn, :fix) = args;
  final image = img.Image.fromBytes(
    width: drawn.width,
    height: drawn.height,
    bytes: drawn.rgba.buffer,
    bytesOffset: drawn.rgba.offsetInBytes,
    numChannels: 4,
  )..exif = stampExif(fix);
  return img.encodeJpg(image, quality: 85);
}

/// The EXIF a stamped photo carries: the same values as its stamp and
/// its record.
img.ExifData stampExif(CaptureFix fix) {
  final at = fix.takenAt.toLocal();
  final utc = fix.takenAt.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  final offset = at.timeZoneOffset;
  final minutes = offset.inMinutes.abs();
  final sign = offset.isNegative ? '-' : '+';
  final exif = img.ExifData();
  exif.imageIfd['DateTime'] = _exifTime(at);
  exif.exifIfd
    ..['DateTimeOriginal'] = _exifTime(at)
    // OffsetTimeOriginal, e.g. "+05:30".
    ..[0x9011] = img.IfdValueAscii(
      '$sign${two(minutes ~/ 60)}:${two(minutes % 60)}',
    );
  final gps = exif.gpsIfd
    ..[0x0000] = img.IfdByteValue.list(Uint8List.fromList([2, 3, 0, 0]))
    ..[0x0001] = img.IfdValueAscii(fix.lat < 0 ? 'S' : 'N')
    ..[0x0002] = img.IfdValueRational.list(_degrees(fix.lat.abs()))
    ..[0x0003] = img.IfdValueAscii(fix.lng < 0 ? 'W' : 'E')
    ..[0x0004] = img.IfdValueRational.list(_degrees(fix.lng.abs()))
    ..[0x0007] = img.IfdValueRational.list([
      img.Rational(utc.hour, 1),
      img.Rational(utc.minute, 1),
      img.Rational(utc.second, 1),
    ])
    ..[0x001D] = img.IfdValueAscii(
      '${utc.year}:${two(utc.month)}:${two(utc.day)}',
    );
  // GPSHPositioningError, in metres.
  gps[0x001F] = img.IfdValueRational((fix.accuracyM * 100).round(), 100);
  return exif;
}

String _exifTime(DateTime at) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${at.year}:${two(at.month)}:${two(at.day)} '
      '${two(at.hour)}:${two(at.minute)}:${two(at.second)}';
}

/// Degrees, minutes and seconds (to a ten-thousandth), as EXIF keeps them.
List<img.Rational> _degrees(double value) {
  final degrees = value.floor();
  final minutesFull = (value - degrees) * 60;
  final minutes = minutesFull.floor();
  final seconds = ((minutesFull - minutes) * 60 * 10000).round();
  return [
    img.Rational(degrees, 1),
    img.Rational(minutes, 1),
    img.Rational(seconds, 10000),
  ];
}
