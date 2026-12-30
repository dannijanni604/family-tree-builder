import 'package:family_tree_builder/app_state.dart';
import 'package:family_tree_builder/models.dart';
import 'package:family_tree_builder/notifications_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('event json round-trip with media, invites and rsvps', () {
    final tree = demoTree('Demo');
    final decoded = FamilyTree.fromJson(tree.toJson());
    expect(decoded.events.length, 2);
    final eid = decoded.events.firstWhere((e) => e.id == 'event-demo-eid');
    expect(eid.media.length, 4);
    expect(eid.media.where((m) => m.isVideo).length, 1);
    expect(eid.countRsvp('going'), 4);
    expect(eid.coverUrl, contains('gp2.jpg'));
  });

  test('create event, rsvp, add image+video, delete media/event', () async {
    SharedPreferences.setMockInitialValues({'ftb.onboardingSeen': true});
    final state = await AppState.load(demoName: 'Demo');
    final tree = state.myFamily!;
    final event = await state.createEvent(tree,
        title: 'Cousins reunion',
        type: 'reunion',
        date: DateTime.now().add(const Duration(days: 3)),
        place: 'Lahore',
        inviteAll: false,
        invitedMemberIds: ['p1', 'a1']);
    expect(tree.events.contains(event), isTrue);
    expect(state.syncQueue.any((o) => o.type == 'upsert_event'), isTrue);
    expect(
        state.notifications
            .any((n) => n.kind == NotificationKind.familyEvent),
        isTrue);

    await state.rsvpEvent(tree, event, 'going');
    expect(event.countRsvp('going'), 1);
    await state.rsvpEvent(tree, event, 'maybe');
    expect(event.countRsvp('going'), 0);
    expect(event.countRsvp('maybe'), 1);

    await state.addEventMedia(tree, event, [
      (url: 'data:image/jpeg;base64,AA==', caption: 'pic', kind: 'image', mimeType: 'image/jpeg'),
      (url: 'data:video/mp4;base64,AA==', caption: 'clip', kind: 'video', mimeType: 'video/mp4'),
    ]);
    expect(event.media.length, 2);
    expect(event.media.last.isVideo, isTrue);
    await state.deleteEventMedia(tree, event, event.media.first.id);
    expect(event.media.length, 1);
    expect(tree.tombstones.isNotEmpty, isTrue);

    await state.deleteEvent(tree, event.id);
    expect(tree.events.any((e) => e.id == event.id), isFalse);
  });

  test('event reminder inside lead window only', () {
    final tree = demoTree('Demo');
    final prefs = NotificationPrefs(remindDaysBefore: 30);
    final notes = eventReminderNotifications(tree, prefs);
    expect(notes.any((n) => n.memberName.contains('Walima')), isTrue);
    prefs.events = false;
    expect(eventReminderNotifications(tree, prefs), isEmpty);
  });

  test('offline merge unions event media and rsvps, tombstone deletes', () {
    final local = demoTree('Demo');
    final remote = demoTree('Demo');
    final le = local.events.firstWhere((e) => e.id == 'event-demo-eid');
    le.media.add(AlbumPhoto(
        id: 'local-media', url: 'https://x/y.jpg', updatedAt: DateTime.now()));
    le.rsvps['a1'] = 'going';
    le.updatedAt = DateTime.now().add(const Duration(minutes: 1));
    final merged = mergeTreesLww(local, remote).tree;
    final me = merged.events.firstWhere((e) => e.id == 'event-demo-eid');
    expect(me.media.any((m) => m.id == 'local-media'), isTrue);
    expect(me.rsvps['a1'], 'going');

    local.tombstones['event-demo-eid'] =
        DateTime.now().add(const Duration(days: 1)).toIso8601String();
    final merged2 = mergeTreesLww(local, remote).tree;
    expect(merged2.events.any((e) => e.id == 'event-demo-eid'), isFalse);
  });
}
