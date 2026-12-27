import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:mediqore/records/report_scanner.dart';
import 'package:mediqore/records/report_values.dart';

/// A small synthetic picture.
final Uint8List syntheticPicture = img.encodeJpg(img.fill(img.Image(width: 60, height: 80), color: img.ColorRgb8(250, 250, 250)));

/// The lines of a synthetic report as ML Kit gives them: one word per entry,
/// with [confidence] for all of them.
List<ReportRow> printed(List<String> lines, {double confidence = 0.95}) => rowsOf([
  for (final (y, line) in lines.indexed)
    for (final (x, word) in line.split(' ').indexed)
      (text: word, left: x * 100.0, top: y * 40.0, bottom: y * 40.0 + 30, confidence: confidence),
]);

/// Plays the gallery and the text recognition. The camera is missing, as in a
/// phone where its permission is off.
class FakeReportScanner implements ReportScanner {
  List<ReportRow> rows = const [];
  Uint8List? picture = syntheticPicture;
  bool readingFails = false;
  final List<(int, String)> shared = [];

  @override
  Future<CameraController?> openCamera() async => null;

  @override
  Future<Uint8List> takePicture(CameraController camera) => throw UnimplementedError();

  @override
  Future<Uint8List?> pickFromGallery() async => picture;

  @override
  Future<PreparedImage> prepare(Uint8List picture) async => prepareReportImage(picture);

  @override
  Future<List<ReportRow>> read(Uint8List forReading) async => readingFails ? throw Exception('No text recognition') : rows;

  @override
  Future<void> sharePdf(Uint8List pdf, String filename) async => shared.add((pdf.length, filename));
}
