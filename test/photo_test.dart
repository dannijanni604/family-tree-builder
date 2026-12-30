import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:family_tree_builder/models.dart';
import 'package:family_tree_builder/services/photo_service.dart';
import 'package:family_tree_builder/widgets/photo_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  test('cropCompressSquare makes a 512px JPEG from a wide photo', () {
    final source = img.Image(width: 800, height: 400);
    img.fill(source, color: img.ColorRgb8(20, 120, 80));
    final bytes = cropCompressSquare(
      Uint8List.fromList(img.encodePng(source)),
      zoom: 1.5,
      offsetX: 0.5,
    );
    expect(bytes[0], 0xff);
    expect(bytes[1], 0xd8); // JPEG magic
    final out = img.decodeImage(bytes)!;
    expect(out.width, 512);
    expect(out.height, 512);
    expect(
      PickedProfilePhoto(bytes).dataUri,
      startsWith('data:image/jpeg;base64,'),
    );
  });

  test('memberPhotoProvider handles asset, data URI, URL and fallback', () {
    expect(memberPhotoProvider('asset:assets/demo/gp1.jpg'), isA<AssetImage>());
    final dataUri = 'data:image/jpeg;base64,${base64Encode([1, 2, 3])}';
    expect(memberPhotoProvider(dataUri), isA<MemoryImage>());
    expect(
      memberPhotoProvider('https://example.com/a.jpg'),
      isA<NetworkImage>(),
    );
    expect(memberPhotoProvider(null), isNull);
    expect(memberPhotoProvider(''), isNull);
    expect(memberPhotoProvider('not-a-photo'), isNull);
  });

  test('demo family members have bundled real portrait photos', () {
    final tree = demoTree('Demo');
    for (final member in tree.members) {
      expect(member.photoUrl, 'asset:assets/demo/${member.id}.jpg');
      final file = File('assets/demo/${member.id}.jpg');
      expect(file.existsSync(), isTrue, reason: member.id);
      expect(file.lengthSync(), greaterThan(5000));
    }
  });
}
