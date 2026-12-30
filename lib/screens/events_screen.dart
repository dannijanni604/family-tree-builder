import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../models.dart';
import '../widgets/design.dart';
import '../widgets/photo_picker.dart';
import '../widgets/tree_canvas.dart';

IconData eventTypeIcon(String type) => switch (type) {
  'wedding' => Icons.favorite_rounded,
  'birthday' => Icons.cake_rounded,
  'reunion' => Icons.groups_rounded,
  'religious' => Icons.mosque_rounded,
  'gathering' => Icons.celebration_rounded,
  _ => Icons.event_rounded,
};

String eventTypeLabel(AppLocalizations l10n, String type) => switch (type) {
  'wedding' => l10n.wedding,
  'birthday' => l10n.birthdayParty,
  'reunion' => l10n.reunion,
  'religious' => l10n.religiousEvent,
  'gathering' => l10n.gathering,
  _ => l10n.otherEvent,
};

String _fmt(BuildContext context, DateTime? d) => d == null
    ? ''
    : DateFormat.yMMMd(Localizations.localeOf(context).toString())
          .add_jm()
          .format(d);

/// Family events: create an event, invite the family, collect RSVPs
/// and everyone's photos + videos in the event's own album.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, required this.tree});
  final FamilyTree tree;
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  bool _calendar = false;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final tree = state.myFamily ?? widget.tree;
    final events = [...tree.events]
      ..sort(
        (a, b) =>
            (a.date ?? DateTime(9999)).compareTo(b.date ?? DateTime(9999)),
      );
    final upcoming = events.where((e) => e.isUpcoming).toList();
    final past = events.where((e) => !e.isUpcoming).toList().reversed.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.familyEvents),
        actions: [
          IconButton(
            tooltip: _calendar ? l10n.listView : l10n.calendarView,
            icon: Icon(
              _calendar
                  ? Icons.view_list_rounded
                  : Icons.calendar_month_rounded,
            ),
            onPressed: () => setState(() => _calendar = !_calendar),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showEventForm(context, state, tree),
        icon: const Icon(Icons.event_available_rounded),
        label: Text(l10n.createEvent),
      ),
      body: HeritageBackground(
        child: events.isEmpty
            ? Center(child: Text(l10n.noEventsYet))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  Text(l10n.eventsSubtitle),
                  const SizedBox(height: 14),
                  if (_calendar) ...[
                    _Calendar(
                      month: _month,
                      events: events,
                      onMonth: (m) => setState(() => _month = m),
                      onEvent: (e) => _open(context, e),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (upcoming.isNotEmpty) ...[
                    SectionHeader(
                      icon: Icons.upcoming_rounded,
                      title: l10n.upcomingEvents,
                    ),
                    for (final e in upcoming) _card(context, tree, e),
                  ],
                  if (past.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SectionHeader(
                      icon: Icons.history_rounded,
                      title: l10n.pastEvents,
                    ),
                    for (final e in past) _card(context, tree, e),
                  ],
                ],
              ),
      ),
    );
  }

  void _open(BuildContext context, FamilyEvent e) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)),
  );

  Widget _card(BuildContext context, FamilyTree tree, FamilyEvent e) {
    final l10n = AppLocalizations.of(context);
    final cover = e.coverUrl == null ? null : memberPhotoProvider(e.coverUrl);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        padding: EdgeInsets.zero,
        onTap: () => _open(context, e),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(24),
              ),
              child: SizedBox(
                width: 104,
                height: 112,
                child: cover == null
                    ? ColoredBox(
                        color: Heritage.parchment,
                        child: Icon(
                          eventTypeIcon(e.type),
                          size: 42,
                          color: Heritage.gold,
                        ),
                      )
                    : Image(image: cover, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    '${eventTypeLabel(l10n, e.type)} · ${_fmt(context, e.date)}',
                  ),
                  if (e.place.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.place_rounded, size: 15),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            e.place,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      StatPill(
                        icon: Icons.how_to_reg_rounded,
                        label: l10n.guestsGoing(e.countRsvp('going')),
                      ),
                      StatPill(
                        icon: Icons.perm_media_rounded,
                        label: l10n.mediaCount(e.media.length),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.month,
    required this.events,
    required this.onMonth,
    required this.onEvent,
  });
  final DateTime month;
  final List<FamilyEvent> events;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<FamilyEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final first = DateTime(month.year, month.month, 1);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final lead = first.weekday % 7;
    final byDay = <int, List<FamilyEvent>>{};
    for (final e in events) {
      if (e.date != null &&
          e.date!.year == month.year &&
          e.date!.month == month.month) {
        byDay.putIfAbsent(e.date!.day, () => []).add(e);
      }
    }
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => onMonth(DateTime(month.year, month.month - 1)),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(locale).format(month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => onMonth(DateTime(month.year, month.month + 1)),
              ),
            ],
          ),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.82,
            children: [
              for (var i = 0; i < lead; i++) const SizedBox(),
              for (var d = 1; d <= days; d++)
                InkWell(
                  onTap: byDay[d] == null
                      ? null
                      : () => onEvent(byDay[d]!.first),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$d',
                        style: TextStyle(
                          fontWeight: byDay[d] == null
                              ? FontWeight.normal
                              : FontWeight.w800,
                        ),
                      ),
                      if (byDay[d] != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < byDay[d]!.length && i < 3; i++)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                decoration: const BoxDecoration(
                                  color: Heritage.gold,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
            ],
          ),
          for (final e in events.where(
            (e) =>
                e.date != null &&
                e.date!.year == month.year &&
                e.date!.month == month.month,
          ))
            ListTile(
              dense: true,
              leading: Icon(eventTypeIcon(e.type), color: Heritage.gold),
              title: Text(e.title),
              subtitle: Text(_fmt(context, e.date)),
              onTap: () => onEvent(e),
            ),
        ],
      ),
    );
  }
}

Future<void> showEventForm(
  BuildContext context,
  AppState state,
  FamilyTree tree, {
  FamilyEvent? event,
}) async {
  final l10n = AppLocalizations.of(context);
  final title = TextEditingController(text: event?.title ?? '');
  final place = TextEditingController(text: event?.place ?? '');
  final desc = TextEditingController(text: event?.description ?? '');
  var type = event?.type ?? 'gathering';
  var date = event?.date ?? DateTime.now().add(const Duration(days: 7));
  var inviteAll = event?.inviteAll ?? true;
  var hostId = event?.hostMemberId;
  final invited = {...?event?.invitedMemberIds};
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (dialog, setState) => AlertDialog(
        title: Text(event == null ? l10n.createEvent : l10n.editFamilyEvent),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: InputDecoration(labelText: l10n.eventTitle),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: InputDecoration(labelText: l10n.eventType),
                  items: [
                    for (final t in FamilyEvent.types)
                      DropdownMenuItem(
                        value: t,
                        child: Text(eventTypeLabel(l10n, t)),
                      ),
                  ],
                  onChanged: (v) => setState(() => type = v ?? 'gathering'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_rounded),
                  title: Text(l10n.eventDate),
                  subtitle: Text(_fmt(dialog, date)),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: dialog,
                      initialDate: date,
                      firstDate: DateTime(1950),
                      lastDate: DateTime(2100),
                    );
                    if (d == null || !dialog.mounted) return;
                    final t = await showTimePicker(
                      context: dialog,
                      initialTime: TimeOfDay.fromDateTime(date),
                    );
                    setState(
                      () => date = DateTime(
                        d.year,
                        d.month,
                        d.day,
                        t?.hour ?? date.hour,
                        t?.minute ?? date.minute,
                      ),
                    );
                  },
                ),
                TextField(
                  controller: place,
                  decoration: InputDecoration(labelText: l10n.eventPlace),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: desc,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: l10n.eventDescription),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: hostId,
                  decoration: InputDecoration(labelText: l10n.eventHost),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('—')),
                    for (final m in tree.members.where((m) => m.isLiving))
                      DropdownMenuItem(value: m.id, child: Text(m.name)),
                  ],
                  onChanged: (v) => setState(() => hostId = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.inviteWholeFamily),
                  value: inviteAll,
                  onChanged: (v) => setState(() => inviteAll = v),
                ),
                if (!inviteAll) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(l10n.invitedMembers),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in tree.members.where((m) => m.isLiving))
                        FilterChip(
                          label: Text(m.name),
                          selected: invited.contains(m.id),
                          onSelected: (v) => setState(
                            () => v ? invited.add(m.id) : invited.remove(m.id),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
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
  if (event == null) {
    await state.createEvent(
      tree,
      title: title.text,
      type: type,
      date: date,
      place: place.text,
      description: desc.text,
      hostMemberId: hostId,
      inviteAll: inviteAll,
      invitedMemberIds: invited.toList(),
    );
  } else {
    await state.updateEvent(
      tree,
      event,
      title: title.text,
      type: type,
      date: date,
      place: place.text,
      description: desc.text,
      hostMemberId: hostId,
      inviteAll: inviteAll,
      invitedMemberIds: invited.toList(),
    );
  }
}

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final tree = state.myFamily!;
    final event = tree.events.where((e) => e.id == eventId).firstOrNull;
    if (event == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.familyEvents)));
    }
    final myKey = state.myProfile?.id ?? 'me';
    final myRsvp = event.rsvps[myKey];
    final invited = event.inviteAll
        ? tree.members.where((m) => m.isLiving).toList()
        : tree.members
              .where((m) => event.invitedMemberIds.contains(m.id))
              .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        actions: [
          IconButton(
            tooltip: l10n.editFamilyEvent,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showEventForm(context, state, tree, event: event),
          ),
          IconButton(
            tooltip: l10n.deleteFamilyEvent,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await state.deleteEvent(tree, event.id);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _upload(context, state, tree, event),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(l10n.addMedia),
      ),
      body: HeritageBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Medallion(icon: eventTypeIcon(event.type), size: 52),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${eventTypeLabel(l10n, event.type)} · ${_fmt(context, event.date)}',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (event.place.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.place_rounded, size: 18),
                        const SizedBox(width: 6),
                        Expanded(child: Text(event.place)),
                      ],
                    ),
                  ],
                  if (tree.byId(event.hostMemberId) != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.person_rounded, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          '${l10n.eventHost}: ${tree.byId(event.hostMemberId)!.name}',
                        ),
                      ],
                    ),
                  ],
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(event.description),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    l10n.rsvp,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (value, label, icon) in [
                        ('going', l10n.going, Icons.check_circle_rounded),
                        ('maybe', l10n.maybeGoing, Icons.help_rounded),
                        ('cant', l10n.cantGo, Icons.cancel_rounded),
                      ])
                        ChoiceChip(
                          avatar: Icon(icon, size: 17),
                          label: Text('$label · ${event.countRsvp(value)}'),
                          selected: myRsvp == value,
                          onSelected: (v) =>
                              state.rsvpEvent(tree, event, v ? value : ''),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    event.inviteAll
                        ? l10n.inviteWholeFamily
                        : l10n.invitedMembers,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in invited)
                        Chip(
                          avatar: MemberAvatar(member: m, radius: 13),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(m.name),
                              if (event.rsvps[m.id] != null) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  event.rsvps[m.id] == 'going'
                                      ? Icons.check_circle_rounded
                                      : event.rsvps[m.id] == 'maybe'
                                      ? Icons.help_rounded
                                      : Icons.cancel_rounded,
                                  size: 15,
                                  color: Heritage.emerald,
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionHeader(
              icon: Icons.perm_media_rounded,
              title: l10n.eventAlbum,
            ),
            if (event.media.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text(l10n.noMediaYet)),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: event.media.length,
                itemBuilder: (context, i) {
                  final media = event.media[i];
                  final provider = media.isVideo
                      ? null
                      : memberPhotoProvider(media.url);
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventMediaScreen(
                            eventId: event.id,
                            mediaId: media.id,
                          ),
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          provider == null
                              ? const ColoredBox(
                                  color: Heritage.parchment,
                                  child: Icon(
                                    Icons.movie_rounded,
                                    size: 38,
                                    color: Heritage.gold,
                                  ),
                                )
                              : Image(image: provider, fit: BoxFit.cover),
                          if (media.isVideo)
                            const Center(
                              child: Icon(
                                Icons.play_circle_fill_rounded,
                                size: 42,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _upload(
    BuildContext context,
    AppState state,
    FamilyTree tree,
    FamilyEvent event,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await ImagePicker().pickMultipleMedia();
    if (picked.isEmpty || !context.mounted) return;
    final caption = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.uploadMedia),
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
            child: Text(l10n.uploadMedia),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final items =
        <({String url, String caption, String kind, String mimeType})>[];
    for (final file in picked) {
      final mime = file.mimeType ?? '';
      final isVideo =
          mime.startsWith('video/') ||
          RegExp(
            r'\.(mp4|mov|webm|mkv)$',
            caseSensitive: false,
          ).hasMatch(file.name);
      final raw = await file.readAsBytes();
      if (isVideo) {
        // Keep videos as-is (offline data URI, synced to backend).
        final vmime = mime.isNotEmpty ? mime : 'video/mp4';
        items.add((
          url: 'data:$vmime;base64,${base64Encode(raw)}',
          caption: caption.text.trim(),
          kind: 'video',
          mimeType: vmime,
        ));
      } else {
        final decoded = img.decodeImage(raw);
        if (decoded == null) continue;
        final resized = decoded.width > 1600
            ? img.copyResize(decoded, width: 1600)
            : decoded;
        final jpeg = img.encodeJpg(img.bakeOrientation(resized), quality: 85);
        items.add((
          url: 'data:image/jpeg;base64,${base64Encode(jpeg)}',
          caption: caption.text.trim(),
          kind: 'image',
          mimeType: 'image/jpeg',
        ));
      }
    }
    await state.addEventMedia(tree, event, items);
    if (state.syncConfigured) await state.syncNow();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.offlineSaved)));
    }
  }
}

class EventMediaScreen extends StatefulWidget {
  const EventMediaScreen({
    super.key,
    required this.eventId,
    required this.mediaId,
  });
  final String eventId;
  final String mediaId;
  @override
  State<EventMediaScreen> createState() => _EventMediaScreenState();
}

class _EventMediaScreenState extends State<EventMediaScreen> {
  VideoPlayerController? _video;

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  Future<Uint8List?> _bytes(BuildContext context, AlbumPhoto media) async {
    if (media.url.startsWith('data:')) {
      return base64Decode(media.url.substring(media.url.indexOf(',') + 1));
    }
    if (media.url.startsWith('asset:')) {
      final data = await DefaultAssetBundle.of(context)
          .load(media.url.substring(6));
      return data.buffer.asUint8List();
    }
    if (media.url.isEmpty) return null;
    final res = await http.get(Uri.parse(media.url));
    return res.statusCode == 200 ? res.bodyBytes : null;
  }

  Future<void> _play(AlbumPhoto media) async {
    if (_video != null) {
      _video!.value.isPlaying ? _video!.pause() : _video!.play();
      setState(() {});
      return;
    }
    final uri = Uri.tryParse(media.url);
    if (uri == null || !uri.hasScheme || media.url.startsWith('asset:')) return;
    final controller = VideoPlayerController.networkUrl(uri);
    await controller.initialize();
    await controller.play();
    if (mounted) setState(() => _video = controller);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final tree = state.myFamily!;
    final event = tree.events.where((e) => e.id == widget.eventId).firstOrNull;
    final media = event?.media.where((m) => m.id == widget.mediaId).firstOrNull;
    if (event == null || media == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.eventAlbum)));
    }
    final provider = media.isVideo ? null : memberPhotoProvider(media.url);
    return Scaffold(
      appBar: AppBar(
        title: Text(media.caption.isEmpty ? event.title : media.caption),
        actions: [
          IconButton(
            tooltip: l10n.downloadMedia,
            icon: const Icon(Icons.download_rounded),
            onPressed: () async {
              final bytes = await _bytes(context, media);
              if (bytes == null || !context.mounted) return;
              final ext = media.isVideo ? 'mp4' : 'jpg';
              await SharePlus.instance.share(
                ShareParams(
                  files: [
                    XFile.fromData(
                      bytes,
                      name: 'family-event-${media.id}.$ext',
                      mimeType: media.mimeType,
                    ),
                  ],
                  text: media.caption,
                ),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l10n.photoSaved)));
              }
            },
          ),
          IconButton(
            tooltip: l10n.deleteMedia,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await state.deleteEventMedia(tree, event, media.id);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: HeritageBackground(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: media.isVideo
                    ? (_video == null
                          ? InkWell(
                              onTap: () => _play(media),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.play_circle_fill_rounded,
                                    size: 84,
                                    color: Heritage.gold,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(l10n.watchVideo),
                                ],
                              ),
                            )
                          : InkWell(
                              onTap: () => _play(media),
                              child: AspectRatio(
                                aspectRatio: _video!.value.aspectRatio,
                                child: VideoPlayer(_video!),
                              ),
                            ))
                    : InteractiveViewer(
                        child: provider == null
                            ? const Icon(Icons.broken_image_outlined, size: 64)
                            : Image(image: provider, fit: BoxFit.contain),
                      ),
              ),
            ),
            if (media.caption.isNotEmpty || media.uploadedBy.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    if (media.caption.isNotEmpty) Text(media.caption),
                    if (media.uploadedBy.isNotEmpty)
                      Text(
                        l10n.uploadedBy(media.uploadedBy),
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
