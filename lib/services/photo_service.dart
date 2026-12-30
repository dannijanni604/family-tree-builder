import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// A cropped, compressed profile photo ready to store or upload.
class PickedProfilePhoto {
  const PickedProfilePhoto(this.bytes);
  final Uint8List bytes;
  String get dataUri => 'data:image/jpeg;base64,${base64Encode(bytes)}';
}

/// Gallery / camera / web-file picking plus square crop + JPEG
/// compression. On web both sources open the browser file picker.
class PhotoService {
  PhotoService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  Future<Uint8List?> pickRaw({required bool camera}) async {
    final file = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 92,
    );
    return file?.readAsBytes();
  }
}

/// Crop [source] to the square described by [zoom] (1 = largest square
/// that fits) and fractional [offsetX]/[offsetY] in -1..1, then resize
/// to 512x512 and JPEG-encode. Pure function, unit-tested.
Uint8List cropCompressSquare(
  Uint8List source, {
  double zoom = 1,
  double offsetX = 0,
  double offsetY = 0,
  int outputSize = 512,
  int quality = 82,
}) {
  final decoded = img.decodeImage(source);
  if (decoded == null) throw const FormatException('Unsupported image');
  final oriented = img.bakeOrientation(decoded);
  final side =
      (oriented.width < oriented.height ? oriented.width : oriented.height) /
      zoom.clamp(1, 4);
  final maxX = oriented.width - side;
  final maxY = oriented.height - side;
  final x = (maxX / 2 + offsetX.clamp(-1, 1) * maxX / 2).round();
  final y = (maxY / 2 + offsetY.clamp(-1, 1) * maxY / 2).round();
  final cropped = img.copyCrop(
    oriented,
    x: x.clamp(0, oriented.width - 1),
    y: y.clamp(0, oriented.height - 1),
    width: side.round().clamp(1, oriented.width),
    height: side.round().clamp(1, oriented.height),
  );
  final resized = img.copyResize(
    cropped,
    width: outputSize,
    height: outputSize,
    interpolation: img.Interpolation.average,
  );
  return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
}
