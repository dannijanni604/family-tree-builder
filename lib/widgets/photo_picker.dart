import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/photo_service.dart';

/// Image provider for every stored photo form: bundled demo asset
/// (`asset:...`), uploaded/local data URI, or remote URL.
ImageProvider? memberPhotoProvider(String? photo) {
  if (photo == null || photo.isEmpty) return null;
  if (photo.startsWith('asset:')) return AssetImage(photo.substring(6));
  if (photo.startsWith('data:image/')) {
    final comma = photo.indexOf(',');
    if (comma < 0) return null;
    try {
      return MemoryImage(base64Decode(photo.substring(comma + 1)));
    } catch (_) {
      return null;
    }
  }
  if (photo.startsWith('http://') || photo.startsWith('https://')) {
    return NetworkImage(photo);
  }
  return null;
}

enum PhotoChoice { gallery, camera, url, remove }

/// Bottom sheet: gallery, camera, URL, or remove (when a photo exists).
Future<PhotoChoice?> showPhotoChoiceSheet(
  BuildContext context, {
  required bool hasPhoto,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<PhotoChoice>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.chooseFromGallery),
            onTap: () => Navigator.pop(sheet, PhotoChoice.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.takePhoto),
            onTap: () => Navigator.pop(sheet, PhotoChoice.camera),
          ),
          ListTile(
            leading: const Icon(Icons.link_outlined),
            title: Text(l10n.usePhotoUrl),
            onTap: () => Navigator.pop(sheet, PhotoChoice.url),
          ),
          if (hasPhoto)
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.removePhoto),
              onTap: () => Navigator.pop(sheet, PhotoChoice.remove),
            ),
        ],
      ),
    ),
  );
}

/// Pick from gallery/camera (web: file picker), then square-crop with
/// drag + zoom, returning compressed JPEG bytes. Null if cancelled.
Future<PickedProfilePhoto?> pickAndCropPhoto(
  BuildContext context, {
  required bool camera,
}) async {
  final raw = await PhotoService().pickRaw(camera: camera);
  if (raw == null || !context.mounted) return null;
  return Navigator.push<PickedProfilePhoto>(
    context,
    MaterialPageRoute(builder: (_) => _CropPhotoScreen(raw: raw)),
  );
}

class _CropPhotoScreen extends StatefulWidget {
  const _CropPhotoScreen({required this.raw});
  final Uint8List raw;
  @override
  State<_CropPhotoScreen> createState() => _CropPhotoScreenState();
}

class _CropPhotoScreenState extends State<_CropPhotoScreen> {
  double _zoom = 1;
  Offset _offset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cropPhoto)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: GestureDetector(
                        onPanUpdate: (d) => setState(() {
                          _offset += d.delta / 140;
                          _offset = Offset(
                            _offset.dx.clamp(-1, 1),
                            _offset.dy.clamp(-1, 1),
                          );
                        }),
                        child: Transform.scale(
                          scale: _zoom,
                          child: Transform.translate(
                            offset: Offset(-_offset.dx * 60, -_offset.dy * 60),
                            child: Image.memory(widget.raw, fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(l10n.dragToPosition),
              Slider(
                value: _zoom,
                min: 1,
                max: 3,
                divisions: 40,
                label: '${_zoom.toStringAsFixed(1)}x',
                onChanged: (v) => setState(() => _zoom = v),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.check),
                label: Text(l10n.usePhoto),
                onPressed: () {
                  final bytes = cropCompressSquare(
                    widget.raw,
                    zoom: _zoom,
                    offsetX: _offset.dx,
                    offsetY: _offset.dy,
                  );
                  Navigator.pop(context, PickedProfilePhoto(bytes));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
