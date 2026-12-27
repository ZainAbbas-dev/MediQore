// M6 FE-2, LI-9: the phone's part of a report scan: the in-app camera, the
// gallery, the picture's clean-up and ML Kit's text recognition, all offline.
// The camera and ML Kit work with files, so a picture is a temporary file in the
// app's private folder for a moment; it is deleted as soon as it has been read,
// and never enters the gallery. What is kept is in the encrypted database.
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'report_values.dart';

/// A cleaned-up picture: [jpeg] is kept, [forReading] goes to the text recognition.
typedef PreparedImage = ({Uint8List jpeg, Uint8List forReading});

abstract interface class ReportScanner {
  /// The camera for the capture screen; null when there is none or the
  /// permission is off.
  Future<CameraController?> openCamera();

  /// Takes the picture and removes the camera's own file.
  Future<Uint8List> takePicture(CameraController camera);

  /// A picture from the gallery; null when nothing was chosen.
  Future<Uint8List?> pickFromGallery();

  /// Turns the picture upright, shrinks it and compresses it, with a grey,
  /// high-contrast copy for reading. Throws a [FormatException] for a file that
  /// is not a picture.
  Future<PreparedImage> prepare(Uint8List picture);

  /// The printed lines on the picture.
  Future<List<ReportRow>> read(Uint8List forReading);

  /// M6 FE-3: opens Android's share sheet with the progress report.
  Future<void> sharePdf(Uint8List pdf, String filename);
}

class DeviceReportScanner implements ReportScanner {
  @override
  Future<CameraController?> openCamera() async {
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      final back = cameras.where((c) => c.lensDirection == CameraLensDirection.back).firstOrNull ?? cameras.firstOrNull;
      if (back == null) return null;
      controller = CameraController(back, ResolutionPreset.veryHigh, enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      await controller.initialize();
      return controller;
    } on CameraException catch (error) {
      debugPrint('The camera did not open: ${error.code}');
      await controller?.dispose();
      return null;
    }
  }

  @override
  Future<Uint8List> takePicture(CameraController camera) async => _readAndDelete(await camera.takePicture());

  @override
  Future<Uint8List?> pickFromGallery() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, requestFullMetadata: false);
    // The plugin gives a copy in the app's cache; the picture in the gallery stays.
    return picked == null ? null : _readAndDelete(picked);
  }

  static Future<Uint8List> _readAndDelete(XFile file) async {
    try {
      return await file.readAsBytes();
    } finally {
      await _delete(File(file.path));
    }
  }

  static Future<void> _delete(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // Already gone.
    }
  }

  @override
  Future<PreparedImage> prepare(Uint8List picture) => compute(prepareReportImage, picture);

  @override
  Future<List<ReportRow>> read(Uint8List forReading) async {
    final file = File('${(await getTemporaryDirectory()).path}/report-${DateTime.now().microsecondsSinceEpoch}.jpg');
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      await file.writeAsBytes(forReading, flush: true);
      final text = await recognizer.processImage(InputImage.fromFilePath(file.path));
      return rowsOf([
        for (final block in text.blocks)
          for (final line in block.lines)
            for (final word in line.elements)
              (
                text: word.text,
                left: word.boundingBox.left,
                top: word.boundingBox.top,
                bottom: word.boundingBox.bottom,
                confidence: word.confidence ?? line.confidence,
              ),
      ]);
    } finally {
      await recognizer.close();
      await _delete(file);
    }
  }

  @override
  Future<void> sharePdf(Uint8List pdf, String filename) async {
    final file = File('${(await getTemporaryDirectory()).path}/$filename');
    try {
      await file.writeAsBytes(pdf, flush: true);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')]));
    } finally {
      await _delete(file);
    }
  }
}

/// The longest side of the picture that is kept, and of the one that is read.
const int _keptSide = 1600;
const int _readSide = 2200;

/// Runs in its own isolate: a phone picture takes a moment.
PreparedImage prepareReportImage(Uint8List picture) {
  final decoded = img.decodeImage(picture);
  if (decoded == null) throw const FormatException('Not a picture');
  // Redrawn upright and without the camera's metadata, such as its GPS position.
  final upright = img.bakeOrientation(decoded)..exif = img.ExifData();
  img.Image fit(int side) {
    if (upright.width <= side && upright.height <= side) return upright.clone();
    return upright.width >= upright.height
        ? img.copyResize(upright, width: side, interpolation: img.Interpolation.average)
        : img.copyResize(upright, height: side, interpolation: img.Interpolation.average);
  }

  final kept = img.encodeJpg(fit(_keptSide), quality: 80);
  final grey = img.normalize(img.grayscale(fit(_readSide)), min: 0, max: 255);
  return (jpeg: kept, forReading: img.encodeJpg(img.contrast(grey, contrast: 130), quality: 92));
}
