import 'package:family_tree_builder/app_state.dart';
import 'package:family_tree_builder/models.dart';
import 'package:family_tree_builder/notifications_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('albums', () {
    test('album + photo JSON round trip', () {
      final tree = demoTree('Demo');
      expect(tree.albums, isNotEmpty);
      final restored = FamilyTree.fromJson(tree.toJson());
      expect(restored.albums.first.title, 'Family gatherings');
      expect(restored.albums.first.photos.length, 4);
      expect(restored.albums.first.coverUrl, startsWith('asset:'));
    });

    test('create album, add photos, delete photo/album with tombstones',
        () async {
      SharedPreferences.setMockInitialValues({'ftb.onboardingSeen': true});
      final state = await AppState.load(demoName: 'Demo');
      final tree = state.myFamily!;
      final album = await state.createAlbum(tree, title: 'Eid 2026');
      await state.addAlbumPhotos(tree, album, [
        (url: 'data:image/jpeg;base64,AAAA', caption: 'Group photo'),
      ]);
      expect(album.photos.single.caption, 'Group photo');
      expect(state.notifications.any((n) => n.kind == 'album_photo'), isTrue);
      expect(state.pendingSyncCount, greaterThan(0));
      final photoId = album.photos.single.id;
      await state.deleteAlbumPhoto(tree, album, photoId);
      expect(album.photos, isEmpty);
      expect(tree.tombstones.containsKey(photoId), isTrue);
      await state.deleteAlbum(tree, album.id);
      expect(tree.albums.any((a) => a.id == album.id), isFalse);
      expect(tree.tombstones.containsKey(album.id), isTrue);
    });
  });

  group('notifications', () {
    test('birthday/anniversary/remembrance reminders generated', () {
      final now = DateTime(2026, 12, 30);
      final tree = FamilyTree(id: 't', name: 'F', members: [
        Member(
          id: 'a',
          name: 'Ayesha',
          birthDate: DateTime(1990, 1, 3),
          marriageDate: DateTime(2015, 1, 2),
          spouseId: 'b',
        ),
        Member(id: 'b', name: 'Bilal', spouseId: 'a'),
        Member(
          id: 'c',
          name: 'Dada',
          birthDate: DateTime(1940, 5, 1),
          deathDate: DateTime(2020, 1, 5),
        ),
      ]);
      final notes = reminderNotifications(tree, NotificationPrefs(), now: now);
      expect(notes.map((n) => n.kind),
          containsAll(['birthday', 'anniversary', 'remembrance']));
      expect(notes.firstWhere((n) => n.kind == 'birthday').daysAway, 4);
      // Idempotent ids.
      final again = reminderNotifications(tree, NotificationPrefs(), now: now);
      expect(again.map((n) => n.id), notes.map((n) => n.id));
      // Prefs filter.
      final filtered = reminderNotifications(
        tree,
        NotificationPrefs(birthdays: false),
        now: now,
      );
      expect(filtered.any((n) => n.kind == 'birthday'), isFalse);
    });

    test('new member creates notification, mark read persists', () async {
      SharedPreferences.setMockInitialValues({'ftb.onboardingSeen': true});
      final state = await AppState.load(demoName: 'Demo');
      await state.upsertMember(
        state.myFamily!,
        Member(id: 'new1', name: 'New Cousin'),
      );
      expect(
        state.notifications.any(
          (n) => n.kind == 'new_member' && n.memberName == 'New Cousin',
        ),
        isTrue,
      );
      await state.markAllNotificationsRead();
      expect(state.unreadNotifications, 0);
    });
  });

  group('offline sync merge', () {
    test('last-write-wins per member, tombstone deletes, photos union', () {
      final local = FamilyTree(
        id: 't',
        name: 'Local',
        updatedAt: DateTime(2026, 12, 30, 10),
        members: [
          Member(
            id: 'a',
            name: 'Ayesha Local',
            updatedAt: DateTime(2026, 12, 30, 10),
          ),
          Member(
            id: 'gone',
            name: 'Gone',
            updatedAt: DateTime(2026, 12, 29),
          ),
        ],
        albums: [
          PhotoAlbum(
            id: 'al',
            title: 'Eid',
            updatedAt: DateTime(2026, 12, 30, 10),
            photos: [AlbumPhoto(id: 'p1', url: 'https://x/1.jpg')],
          ),
        ],
        tombstones: {'gone': '2026-12-30T09:00:00.000'},
      );
      final remote = FamilyTree(
        id: 't',
        name: 'Remote',
        updatedAt: DateTime(2026, 12, 30, 9),
        members: [
          Member(
            id: 'a',
            name: 'Ayesha Remote',
            updatedAt: DateTime(2026, 12, 30, 9),
          ),
          Member(
            id: 'gone',
            name: 'Gone',
            updatedAt: DateTime(2026, 12, 29),
          ),
          Member(
            id: 'b',
            name: 'Bilal',
            updatedAt: DateTime(2026, 12, 30, 9),
          ),
        ],
        albums: [
          PhotoAlbum(
            id: 'al',
            title: 'Eid old',
            updatedAt: DateTime(2026, 12, 30, 9),
            photos: [AlbumPhoto(id: 'p2', url: 'https://x/2.jpg')],
          ),
        ],
      );
      final result = mergeTreesLww(local, remote);
      expect(result.tree.byId('a')!.name, 'Ayesha Local');
      expect(result.tree.byId('gone'), isNull);
      expect(result.tree.byId('b'), isNotNull);
      expect(result.tree.albums.single.photos.length, 2);
      expect(result.conflicts, greaterThan(0));
    });

    test('sync queue persists offline changes', () async {
      SharedPreferences.setMockInitialValues({'ftb.onboardingSeen': true});
      final state = await AppState.load(demoName: 'Demo');
      await state.createAlbum(state.myFamily!, title: 'Offline album');
      expect(state.pendingSyncCount, greaterThan(0));
      expect(state.syncStatus, SyncStatus.localOnly);
      final reloaded = await AppState.load(demoName: 'Demo');
      expect(reloaded.pendingSyncCount, greaterThan(0));
      expect(
        reloaded.myFamily!.albums.any((a) => a.title == 'Offline album'),
        isTrue,
      );
    });
  });
}
