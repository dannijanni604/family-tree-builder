import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../models.dart';
import '../widgets/design.dart';
import '../widgets/photo_picker.dart';

/// Shared family photo albums: one relative uploads, everyone in the
/// family can view and download. Uploads work offline (stored as data
/// URIs, queued) and sync when a backend is configured.
class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key, required this.tree});
  final FamilyTree tree;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final albums = state.myFamily?.albums ?? tree.albums;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoAlbums)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _albumDialog(context, state),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: Text(l10n.newAlbum),
      ),
      body: HeritageBackground(
        child: albums.isEmpty
            ? Center(child: Text(l10n.noAlbumsYet))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  Text(l10n.albumsSubtitle),
                  const SizedBox(height: 14),
                  for (final album in albums)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: GlassCard(
                        padding: EdgeInsets.zero,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AlbumDetailScreen(albumId: album.id),
                          ),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(24),
                              ),
                              child: SizedBox(
                                width: 104,
                                height: 104,
                                child: album.coverUrl == null
                                    ? const ColoredBox(
                                        color: Heritage.parchment,
                                        child: Icon(
                                          Icons.photo_album_outlined,
                                          size: 40,
                                          color: Heritage.gold,
                                        ),
                                      )
                                    : Image(
                                        image: memberPhotoProvider(
                                          album.coverUrl,
                                        )!,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    album.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  if (album.description.isNotEmpty)
                                    Text(
                                      album.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  const SizedBox(height: 6),
                                  StatPill(
                                    icon: Icons.photo_library_outlined,
                                    label: l10n.photosCount(
                                      album.photos.length,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (v) async {
                                if (v == 'edit') {
                                  await _albumDialog(
                                    context,
                                    state,
                                    album: album,
                                  );
                                } else if (v == 'delete') {
                                  await state.deleteAlbum(
                                    state.myFamily!,
                                    album.id,
                                  );
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(l10n.editAlbum),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l10n.deleteAlbum),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

Future<void> _albumDialog(
  BuildContext context,
  AppState state, {
  PhotoAlbum? album,
}) async {
  final l10n = AppLocalizations.of(context);
  final title = TextEditingController(text: album?.title ?? '');
  final desc = TextEditingController(text: album?.description ?? '');
  var visibility = album?.visibility ?? 'family';
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (dialog, setState) => AlertDialog(
        title: Text(album == null ? l10n.newAlbum : l10n.editAlbum),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: InputDecoration(labelText: l10n.albumTitle),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: desc,
              decoration: InputDecoration(labelText: l10n.albumDescription),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: visibility,
              decoration: InputDecoration(labelText: l10n.albumVisibility),
              items: [
                DropdownMenuItem(
                  value: 'family',
                  child: Text(l10n.visibilityFamily),
                ),
                DropdownMenuItem(
                  value: 'editors',
                  child: Text(l10n.visibilityEditors),
                ),
              ],
              onChanged: (v) => setState(() => visibility = v ?? 'family'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
  if (saved != true || title.text.trim().isEmpty) return;
  final tree = state.myFamily!;
  if (album == null) {
    await state.createAlbum(
      tree,
      title: title.text,
      description: desc.text,
      visibility: visibility,
    );
  } else {
    await state.updateAlbum(
      tree,
      album,
      title: title.text,
      description: desc.text,
      visibility: visibility,
    );
  }
}

class AlbumDetailScreen extends StatelessWidget {
  const AlbumDetailScreen({super.key, required this.albumId});
  final String albumId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final tree = state.myFamily!;
    final album = tree.albums.where((a) => a.id == albumId).firstOrNull;
    if (album == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.photoAlbums)));
    }
    return Scaffold(
      appBar: AppBar(title: Text(album.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _upload(context, state, tree, album),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(l10n.addPhotos),
      ),
      body: HeritageBackground(
        child: album.photos.isEmpty
            ? Center(child: Text(l10n.noAlbumsYet))
            : GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: album.photos.length,
                itemBuilder: (context, i) {
                  final photo = album.photos[i];
                  final provider = memberPhotoProvider(photo.url);
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AlbumPhotoScreen(
                            albumId: album.id,
                            photoId: photo.id,
                          ),
                        ),
                      ),
                      child: provider == null
                          ? const ColoredBox(
                              color: Heritage.parchment,
                              child: Icon(Icons.broken_image_outlined),
                            )
                          : Image(image: provider, fit: BoxFit.cover),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _upload(
    BuildContext context,
    AppState state,
    FamilyTree tree,
    PhotoAlbum album,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await ImagePicker().pickMultiImage(
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 90,
    );
    if (picked.isEmpty || !context.mounted) return;
    final caption = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.uploadPhotos),
        content: TextField(
          controller: caption,
          decoration: InputDecoration(labelText: l10n.captionOptional),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.uploadPhotos),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final photos = <({String url, String caption})>[];
    for (final file in picked) {
      final raw = await file.readAsBytes();
      final decoded = img.decodeImage(raw);
      if (decoded == null) continue;
      final resized = decoded.width > 1600
          ? img.copyResize(decoded, width: 1600)
          : decoded;
      final jpeg = img.encodeJpg(img.bakeOrientation(resized), quality: 85);
      photos.add((
        url: 'data:image/jpeg;base64,${base64Encode(jpeg)}',
        caption: caption.text.trim(),
      ));
    }
    await state.addAlbumPhotos(tree, album, photos);
    if (state.syncConfigured) await state.syncNow();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.offlineSaved)));
    }
  }
}

class AlbumPhotoScreen extends StatelessWidget {
  const AlbumPhotoScreen({
    super.key,
    required this.albumId,
    required this.photoId,
  });
  final String albumId;
  final String photoId;

  Future<Uint8List?> _bytes(BuildContext context, AlbumPhoto photo) async {
    if (photo.url.startsWith('data:image/')) {
      return base64Decode(photo.url.substring(photo.url.indexOf(',') + 1));
    }
    if (photo.url.startsWith('asset:')) {
      final data = await DefaultAssetBundle.of(
        context,
      ).load(photo.url.substring(6));
      return data.buffer.asUint8List();
    }
    final res = await http.get(Uri.parse(photo.url));
    return res.statusCode == 200 ? res.bodyBytes : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final tree = state.myFamily!;
    final album = tree.albums.where((a) => a.id == albumId).firstOrNull;
    final photo = album?.photos.where((p) => p.id == photoId).firstOrNull;
    if (album == null || photo == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.photoAlbums)));
    }
    final provider = memberPhotoProvider(photo.url);
    return Scaffold(
      appBar: AppBar(
        title: Text(photo.caption.isEmpty ? album.title : photo.caption),
        actions: [
          IconButton(
            tooltip: l10n.downloadPhoto,
            icon: const Icon(Icons.download_rounded),
            onPressed: () async {
              final bytes = await _bytes(context, photo);
              if (bytes == null || !context.mounted) return;
              await SharePlus.instance.share(
                ShareParams(
                  files: [
                    XFile.fromData(
                      bytes,
                      name: 'family-photo-${photo.id}.jpg',
                      mimeType: 'image/jpeg',
                    ),
                  ],
                  text: photo.caption,
                ),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.photoSaved)));
              }
            },
          ),
          IconButton(
            tooltip: l10n.deletePhoto,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await state.deleteAlbumPhoto(tree, album, photo.id);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: HeritageBackground(
        child: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                child: Center(
                  child: provider == null
                      ? const Icon(Icons.broken_image_outlined, size: 64)
                      : Image(image: provider, fit: BoxFit.contain),
                ),
              ),
            ),
            if (photo.caption.isNotEmpty || photo.uploadedBy.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    if (photo.caption.isNotEmpty) Text(photo.caption),
                    if (photo.uploadedBy.isNotEmpty)
                      Text(
                        l10n.uploadedBy(photo.uploadedBy),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
