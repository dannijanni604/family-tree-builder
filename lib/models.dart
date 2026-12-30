import 'dart:math' as math;

/// Gender of a family member.
enum Gender {
  male,
  female,
  other;

  static Gender fromName(String? name) => Gender.values.firstWhere(
    (g) => g.name == name,
    orElse: () => Gender.other,
  );
}

String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '${math.Random().nextInt(1 << 30).toRadixString(36)}';

/// A dated life event (marriage, migration, graduation, ...).
class LifeEvent {
  LifeEvent({
    required this.id,
    required this.title,
    this.date,
    this.place = '',
    this.description = '',
  });
  final String id;
  String title;
  DateTime? date;
  String place;
  String description;
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date?.toIso8601String(),
    'place': place,
    'description': description,
  };
  factory LifeEvent.fromJson(Map<String, dynamic> j) => LifeEvent(
    id: j['id']?.toString() ?? newId(),
    title: j['title']?.toString() ?? '',
    date: DateTime.tryParse(j['date']?.toString() ?? ''),
    place: j['place']?.toString() ?? '',
    description: j['description']?.toString() ?? '',
  );
  LifeEvent copy() => LifeEvent(
    id: id,
    title: title,
    date: date,
    place: place,
    description: description,
  );
}

/// A written memory / story attached to a person.
class MemoryStory {
  MemoryStory({
    required this.id,
    required this.title,
    this.body = '',
    this.date,
    this.photoUrl,
  });
  final String id;
  String title;
  String body;
  DateTime? date;
  String? photoUrl;
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'date': date?.toIso8601String(),
    'photoUrl': photoUrl,
  };
  factory MemoryStory.fromJson(Map<String, dynamic> j) => MemoryStory(
    id: j['id']?.toString() ?? newId(),
    title: j['title']?.toString() ?? '',
    body: j['body']?.toString() ?? '',
    date: DateTime.tryParse(j['date']?.toString() ?? ''),
    photoUrl: j['photoUrl']?.toString(),
  );
  MemoryStory copy() => MemoryStory(
    id: id,
    title: title,
    body: body,
    date: date,
    photoUrl: photoUrl,
  );
}

/// One person in a family tree.
class Member {
  Member({
    required this.id,
    required this.name,
    this.gender = Gender.other,
    this.birthDate,
    this.deathDate,
    this.notes = '',
    this.fatherId,
    this.motherId,
    this.spouseId,
    this.claimedByMe = false,
    this.photoUrl,
    List<String>? photoUrls,
    this.birthPlace = '',
    this.deathPlace = '',
    this.livingCity = '',
    this.livingCountry = '',
    this.showOnMap = false,
    this.occupation = '',
    this.marriageDate,
    List<LifeEvent>? events,
    List<MemoryStory>? memories,
    this.updatedAt,
  }) : photoUrls = photoUrls ?? [],
       events = events ?? [],
       memories = memories ?? [];

  final String id;
  String name;
  Gender gender;
  DateTime? birthDate;
  DateTime? deathDate;
  String notes;
  String? fatherId;
  String? motherId;
  String? spouseId;

  /// True when this profile is bound to the signed-in/local user.
  bool claimedByMe;
  String? photoUrl;
  final List<String> photoUrls;
  String birthPlace;
  String deathPlace;

  /// Where this relative lives now — city + country only, never an
  /// exact address. Shown on the family map only when [showOnMap]
  /// (opt-in, off by default).
  String livingCity;
  String livingCountry;
  bool showOnMap;

  String get livingLabel => livingCity.trim().isEmpty
      ? ''
      : (livingCountry.trim().isEmpty
            ? livingCity.trim()
            : '${livingCity.trim()}, ${livingCountry.trim()}');
  String occupation;
  DateTime? marriageDate;
  final List<LifeEvent> events;
  final List<MemoryStory> memories;
  DateTime? updatedAt;
  List<String> get allPhotos => [
    if (photoUrl != null && photoUrl!.isNotEmpty) photoUrl!,
    ...photoUrls.where((u) => u.isNotEmpty && u != photoUrl),
  ];
  List<String> get places => [
    birthPlace,
    deathPlace,
    ...events.map((e) => e.place),
  ].where((x) => x.trim().isNotEmpty).toSet().toList();

  bool get isLiving => deathDate == null;

  /// Up to two initials for the avatar, e.g. "Ada Lovelace" -> "AL".
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final letters = parts
        .take(2)
        .map((p) => String.fromCharCode(p.runes.first).toUpperCase());
    return letters.join();
  }

  /// Age in whole years (at death, or today when living); null if unknown.
  int? get age {
    final birth = birthDate;
    if (birth == null) return null;
    final end = deathDate ?? DateTime.now();
    var years = end.year - birth.year;
    if (end.month < birth.month ||
        (end.month == birth.month && end.day < birth.day)) {
      years--;
    }
    return years < 0 ? null : years;
  }

  String get yearsLabel {
    final b = birthDate?.year;
    final d = deathDate?.year;
    if (b == null && d == null) return '';
    return '${b ?? '?'} – ${d ?? ''}'.trim();
  }

  Member copy() => Member(
    id: id,
    name: name,
    gender: gender,
    birthDate: birthDate,
    deathDate: deathDate,
    notes: notes,
    fatherId: fatherId,
    motherId: motherId,
    spouseId: spouseId,
    claimedByMe: claimedByMe,
    photoUrl: photoUrl,
    photoUrls: List.of(photoUrls),
    birthPlace: birthPlace,
    deathPlace: deathPlace,
    livingCity: livingCity,
    livingCountry: livingCountry,
    showOnMap: showOnMap,
    occupation: occupation,
    marriageDate: marriageDate,
    events: events.map((e) => e.copy()).toList(),
    memories: memories.map((m) => m.copy()).toList(),
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'gender': gender.name,
    'birthDate': birthDate?.toIso8601String(),
    'deathDate': deathDate?.toIso8601String(),
    'notes': notes,
    'fatherId': fatherId,
    'motherId': motherId,
    'spouseId': spouseId,
    'claimedByMe': claimedByMe,
    'photoUrl': photoUrl,
    'photoUrls': photoUrls,
    'birthPlace': birthPlace,
    'deathPlace': deathPlace,
    'livingCity': livingCity,
    'livingCountry': livingCountry,
    'showOnMap': showOnMap,
    'occupation': occupation,
    'marriageDate': marriageDate?.toIso8601String(),
    'events': events.map((e) => e.toJson()).toList(),
    'memories': memories.map((m) => m.toJson()).toList(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory Member.fromJson(Map<String, dynamic> json) => Member(
    id: json['id']?.toString() ?? newId(),
    name: json['name']?.toString() ?? '',
    gender: Gender.fromName(json['gender']?.toString()),
    birthDate: DateTime.tryParse(json['birthDate']?.toString() ?? ''),
    deathDate: DateTime.tryParse(json['deathDate']?.toString() ?? ''),
    notes: json['notes']?.toString() ?? '',
    fatherId: json['fatherId']?.toString(),
    motherId: json['motherId']?.toString(),
    spouseId: json['spouseId']?.toString(),
    claimedByMe: json['claimedByMe'] == true,
    photoUrl: json['photoUrl']?.toString(),
    photoUrls: [
      for (final u in (json['photoUrls'] as List? ?? const [])) u.toString(),
    ],
    birthPlace: json['birthPlace']?.toString() ?? '',
    deathPlace: json['deathPlace']?.toString() ?? '',
    livingCity: json['livingCity']?.toString() ?? '',
    livingCountry: json['livingCountry']?.toString() ?? '',
    showOnMap: json['showOnMap'] == true,
    occupation: json['occupation']?.toString() ?? '',
    marriageDate: DateTime.tryParse(json['marriageDate']?.toString() ?? ''),
    events: [
      for (final e in (json['events'] as List? ?? const []))
        if (e is Map) LifeEvent.fromJson(Map<String, dynamic>.from(e)),
    ],
    memories: [
      for (final m in (json['memories'] as List? ?? const []))
        if (m is Map) MemoryStory.fromJson(Map<String, dynamic>.from(m)),
    ],
    updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
  );
}

/// One photo in a family album. [url] may be a server URL, a local
/// data URI (offline upload waiting to sync) or a bundled asset.
class AlbumPhoto {
  AlbumPhoto({
    required this.id,
    required this.url,
    this.caption = '',
    this.uploadedBy = '',
    this.kind = 'image',
    this.mimeType = 'image/jpeg',
    this.createdAt,
    this.updatedAt,
  });
  final String id;
  String url;
  String caption;
  String uploadedBy;

  /// image | video (event albums hold both).
  String kind;
  String mimeType;
  bool get isVideo => kind == 'video';
  DateTime? createdAt;
  DateTime? updatedAt;
  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'caption': caption,
    'uploadedBy': uploadedBy,
    'kind': kind,
    'mimeType': mimeType,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
  factory AlbumPhoto.fromJson(Map<String, dynamic> j) => AlbumPhoto(
    id: j['id']?.toString() ?? newId(),
    url: j['url']?.toString() ?? '',
    caption: j['caption']?.toString() ?? '',
    uploadedBy: j['uploadedBy']?.toString() ?? '',
    kind: j['kind']?.toString() ?? 'image',
    mimeType: j['mimeType']?.toString() ?? 'image/jpeg',
    createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? ''),
    updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? ''),
  );
  AlbumPhoto copy() => AlbumPhoto(
    id: id,
    url: url,
    caption: caption,
    uploadedBy: uploadedBy,
    kind: kind,
    mimeType: mimeType,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

/// A shared family photo album: one relative uploads, everyone in the
/// family can view and download. Visibility: family (all members) or
/// editors (owner/editors only).
class PhotoAlbum {
  PhotoAlbum({
    required this.id,
    required this.title,
    this.description = '',
    List<AlbumPhoto>? photos,
    this.visibility = 'family',
    this.createdBy = '',
    this.createdAt,
    this.updatedAt,
  }) : photos = photos ?? [];
  final String id;
  String title;
  String description;
  final List<AlbumPhoto> photos;
  String visibility;
  String createdBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? get coverUrl => photos.isEmpty ? null : photos.first.url;
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'visibility': visibility,
    'createdBy': createdBy,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'photos': photos.map((p) => p.toJson()).toList(),
  };
  factory PhotoAlbum.fromJson(Map<String, dynamic> j) => PhotoAlbum(
    id: j['id']?.toString() ?? newId(),
    title: j['title']?.toString() ?? '',
    description: j['description']?.toString() ?? '',
    visibility: j['visibility']?.toString() ?? 'family',
    createdBy: j['createdBy']?.toString() ?? '',
    createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? ''),
    updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? ''),
    photos: [
      for (final p in (j['photos'] as List? ?? const []))
        if (p is Map) AlbumPhoto.fromJson(Map<String, dynamic>.from(p)),
    ],
  );
  PhotoAlbum copy() => PhotoAlbum(
    id: id,
    title: title,
    description: description,
    visibility: visibility,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: updatedAt,
    photos: photos.map((p) => p.copy()).toList(),
  );
}

/// A family event (wedding, birthday, gathering...) with its own
/// event-wise album of images + videos, invites and RSVPs.
/// RSVP values: going | maybe | cant. Keyed by member id ('me' when
/// the user has not bound a profile yet).
class FamilyEvent {
  FamilyEvent({
    required this.id,
    required this.title,
    this.type = 'gathering',
    this.date,
    this.place = '',
    this.description = '',
    this.hostMemberId,
    this.createdBy = '',
    this.inviteAll = true,
    List<String>? invitedMemberIds,
    Map<String, String>? rsvps,
    List<AlbumPhoto>? media,
    this.createdAt,
    this.updatedAt,
  }) : invitedMemberIds = invitedMemberIds ?? [],
       rsvps = rsvps ?? {},
       media = media ?? [];
  final String id;
  String title;
  String type;
  DateTime? date;
  String place;
  String description;
  String? hostMemberId;
  String createdBy;
  bool inviteAll;
  final List<String> invitedMemberIds;
  final Map<String, String> rsvps;
  final List<AlbumPhoto> media;
  DateTime? createdAt;
  DateTime? updatedAt;
  static const types = [
    'wedding',
    'birthday',
    'gathering',
    'reunion',
    'religious',
    'other',
  ];
  bool get isUpcoming =>
      date == null ||
      !date!.isBefore(DateTime.now().subtract(const Duration(days: 1)));
  int countRsvp(String v) => rsvps.values.where((x) => x == v).length;
  String? get coverUrl {
    for (final m in media) {
      if (!m.isVideo && m.url.isNotEmpty) return m.url;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type,
    'date': date?.toIso8601String(),
    'place': place,
    'description': description,
    'hostMemberId': hostMemberId,
    'createdBy': createdBy,
    'inviteAll': inviteAll,
    'invitedMemberIds': invitedMemberIds,
    'rsvps': rsvps,
    'media': media.map((m) => m.toJson()).toList(),
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
  factory FamilyEvent.fromJson(Map<String, dynamic> j) => FamilyEvent(
    id: j['id']?.toString() ?? newId(),
    title: j['title']?.toString() ?? '',
    type: j['type']?.toString() ?? 'gathering',
    date: DateTime.tryParse(j['date']?.toString() ?? ''),
    place: j['place']?.toString() ?? '',
    description: j['description']?.toString() ?? '',
    hostMemberId: j['hostMemberId']?.toString(),
    createdBy: j['createdBy']?.toString() ?? '',
    inviteAll: j['inviteAll'] != false,
    invitedMemberIds: [
      for (final x in (j['invitedMemberIds'] as List? ?? const []))
        x.toString(),
    ],
    rsvps: {
      for (final e in ((j['rsvps'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value}',
    },
    media: [
      for (final m in (j['media'] as List? ?? const []))
        if (m is Map) AlbumPhoto.fromJson(Map<String, dynamic>.from(m)),
    ],
    createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? ''),
    updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? ''),
  );
  FamilyEvent copy() => FamilyEvent(
    id: id,
    title: title,
    type: type,
    date: date,
    place: place,
    description: description,
    hostMemberId: hostMemberId,
    createdBy: createdBy,
    inviteAll: inviteAll,
    invitedMemberIds: List.of(invitedMemberIds),
    rsvps: Map.of(rsvps),
    media: media.map((m) => m.copy()).toList(),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

/// A named family with its members.
class FamilyTree {
  FamilyTree({
    required this.id,
    required this.name,
    List<Member>? members,
    List<PhotoAlbum>? albums,
    List<FamilyEvent>? events,
    this.updatedAt,
    Map<String, String>? tombstones,
    this.inviteCode,
    this.discoverable = false,
    this.hideLiving = true,
  }) : members = members ?? [],
       albums = albums ?? [],
       events = events ?? [],
       tombstones = tombstones ?? {};

  final String id;
  String name;
  final List<Member> members;
  final List<PhotoAlbum> albums;
  final List<FamilyEvent> events;
  DateTime? updatedAt;

  /// Deleted entity id -> deletion time (ISO), for offline sync so a
  /// delete on one device is not resurrected by another device.
  final Map<String, String> tombstones;

  /// Shareable family code relatives use to join/bind their profile.
  String? inviteCode;

  /// Opt-in: other families may get match recommendations against this tree.
  bool discoverable;

  /// Privacy: living members are hidden from matching/viewers by default.
  bool hideLiving;

  Member? byId(String? id) {
    if (id == null) return null;
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<Member> childrenOf(String id) =>
      members.where((m) => m.fatherId == id || m.motherId == id).toList()
        ..sort(_byBirthThenName);

  List<Member> parentsOf(Member member) => [
    if (byId(member.fatherId) != null) byId(member.fatherId)!,
    if (byId(member.motherId) != null) byId(member.motherId)!,
  ];

  /// Siblings share at least one known parent; derived, never stored.
  List<Member> siblingsOf(Member member) {
    if (member.fatherId == null && member.motherId == null) return const [];
    return members
        .where(
          (m) =>
              m.id != member.id &&
              ((member.fatherId != null && m.fatherId == member.fatherId) ||
                  (member.motherId != null && m.motherId == member.motherId)),
        )
        .toList()
      ..sort(_byBirthThenName);
  }

  List<Member> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List.of(members)..sort(_byBirthThenName);
    return members
        .where(
          (m) =>
              m.name.toLowerCase().contains(q) ||
              m.notes.toLowerCase().contains(q) ||
              m.birthPlace.toLowerCase().contains(q) ||
              m.occupation.toLowerCase().contains(q) ||
              m.events.any(
                (e) =>
                    e.title.toLowerCase().contains(q) ||
                    e.place.toLowerCase().contains(q),
              ) ||
              m.memories.any(
                (x) =>
                    x.title.toLowerCase().contains(q) ||
                    x.body.toLowerCase().contains(q),
              ),
        )
        .toList()
      ..sort(_byBirthThenName);
  }

  /// Generation index per member id: roots are 0, a child sits one below
  /// its deepest known parent. Cycle-safe (visited set per walk).
  Map<String, int> generations() {
    final memo = <String, int>{};
    int depth(Member m, Set<String> visiting) {
      final cached = memo[m.id];
      if (cached != null) return cached;
      if (!visiting.add(m.id)) return 0; // cycle guard
      final parents = parentsOf(m);
      final result = parents.isEmpty
          ? 0
          : 1 + parents.map((p) => depth(p, visiting)).reduce(math.max);
      visiting.remove(m.id);
      return memo[m.id] = result;
    }

    for (final m in members) {
      depth(m, <String>{});
    }
    // Spouses share a generation row even when only one side has known
    // parents (e.g. grandmother next to grandfather, below the
    // great-grandparents), and children sit below both parents.
    for (var pass = 0; pass < members.length; pass++) {
      var changed = false;
      for (final m in members) {
        final spouse = byId(m.spouseId);
        if (spouse != null) {
          final g = math.max(memo[m.id] ?? 0, memo[spouse.id] ?? 0);
          if (memo[m.id] != g || memo[spouse.id] != g) {
            memo[m.id] = g;
            memo[spouse.id] = g;
            changed = true;
          }
        }
        for (final parent in parentsOf(m)) {
          final g = (memo[parent.id] ?? 0) + 1;
          if ((memo[m.id] ?? 0) < g) {
            memo[m.id] = g;
            changed = true;
          }
        }
      }
      if (!changed) break;
    }
    return memo;
  }

  int get generationCount =>
      members.isEmpty ? 0 : generations().values.reduce(math.max) + 1;

  TreeStats get stats {
    final dated = members.where((m) => m.birthDate != null).toList()
      ..sort((a, b) => a.birthDate!.compareTo(b.birthDate!));
    return TreeStats(
      total: members.length,
      generations: generationCount,
      male: members.where((m) => m.gender == Gender.male).length,
      female: members.where((m) => m.gender == Gender.female).length,
      other: members.where((m) => m.gender == Gender.other).length,
      living: members.where((m) => m.isLiving).length,
      deceased: members.where((m) => !m.isLiving).length,
      oldest: dated.isEmpty ? null : dated.first,
      youngest: dated.isEmpty ? null : dated.last,
    );
  }

  /// Add or replace [member], keeping spouse links reciprocal and clearing
  /// a previous spouse's back-reference when the spouse changes.
  void upsertMember(Member member) {
    final existing = byId(member.id);
    if (existing != null && existing.spouseId != member.spouseId) {
      byId(existing.spouseId)?.spouseId = null;
    }
    if (existing == null) {
      members.add(member);
    } else {
      members[members.indexOf(existing)] = member;
    }
    final spouse = byId(member.spouseId);
    if (spouse != null && spouse.id != member.id) {
      if (spouse.spouseId != null && spouse.spouseId != member.id) {
        byId(spouse.spouseId)?.spouseId = null;
      }
      spouse.spouseId = member.id;
    } else {
      member.spouseId = null;
    }
  }

  /// Remove a member and scrub every reference to them.
  void removeMember(String id) {
    members.removeWhere((m) => m.id == id);
    for (final m in members) {
      if (m.fatherId == id) m.fatherId = null;
      if (m.motherId == id) m.motherId = null;
      if (m.spouseId == id) m.spouseId = null;
    }
  }

  /// Merge duplicate [dropId] into [keepId]: fills blanks, unions
  /// photos/events/memories, rewires children/spouse, removes duplicate.
  bool mergeMembers(String keepId, String dropId) {
    final keep = byId(keepId), drop = byId(dropId);
    if (keep == null || drop == null || keepId == dropId) return false;
    keep.birthDate ??= drop.birthDate;
    keep.deathDate ??= drop.deathDate;
    keep.marriageDate ??= drop.marriageDate;
    keep.photoUrl ??= drop.photoUrl;
    if (keep.notes.isEmpty) keep.notes = drop.notes;
    if (keep.birthPlace.isEmpty) keep.birthPlace = drop.birthPlace;
    if (keep.deathPlace.isEmpty) keep.deathPlace = drop.deathPlace;
    if (keep.livingCity.isEmpty) keep.livingCity = drop.livingCity;
    if (keep.livingCountry.isEmpty) keep.livingCountry = drop.livingCountry;
    keep.showOnMap = keep.showOnMap || drop.showOnMap;
    if (keep.occupation.isEmpty) keep.occupation = drop.occupation;
    if (keep.gender == Gender.other) keep.gender = drop.gender;
    keep.fatherId ??= drop.fatherId == keepId ? null : drop.fatherId;
    keep.motherId ??= drop.motherId == keepId ? null : drop.motherId;
    keep.claimedByMe = keep.claimedByMe || drop.claimedByMe;
    for (final u in drop.allPhotos) {
      if (!keep.allPhotos.contains(u)) keep.photoUrls.add(u);
    }
    final ev = keep.events.map((e) => '${e.title}|${e.date}').toSet();
    keep.events.addAll(
      drop.events.where((e) => !ev.contains('${e.title}|${e.date}')),
    );
    final mem = keep.memories.map((m) => m.title).toSet();
    keep.memories.addAll(drop.memories.where((m) => !mem.contains(m.title)));
    final spouseId =
        keep.spouseId ?? (drop.spouseId == keepId ? null : drop.spouseId);
    for (final m in members) {
      if (m.fatherId == dropId) m.fatherId = keepId;
      if (m.motherId == dropId) m.motherId = keepId;
      if (m.spouseId == dropId) m.spouseId = keepId;
    }
    members.removeWhere((m) => m.id == dropId);
    keep.spouseId = spouseId;
    final sp = byId(keep.spouseId);
    if (sp != null) sp.spouseId = keepId;
    if (keep.fatherId == keepId) keep.fatherId = null;
    if (keep.motherId == keepId) keep.motherId = null;
    return true;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'inviteCode': inviteCode,
    'discoverable': discoverable,
    'hideLiving': hideLiving,
    'members': members.map((m) => m.toJson()).toList(),
    'albums': albums.map((a) => a.toJson()).toList(),
    'events': events.map((e) => e.toJson()).toList(),
    'updatedAt': updatedAt?.toIso8601String(),
    'tombstones': tombstones,
  };

  factory FamilyTree.fromJson(Map<String, dynamic> json) => FamilyTree(
    id: json['id']?.toString() ?? newId(),
    name: json['name']?.toString() ?? '',
    inviteCode: json['inviteCode']?.toString(),
    discoverable: json['discoverable'] == true,
    hideLiving: json['hideLiving'] != false,
    members: [
      for (final m in (json['members'] as List? ?? const []))
        if (m is Map) Member.fromJson(Map<String, dynamic>.from(m)),
    ],
    albums: [
      for (final a in (json['albums'] as List? ?? const []))
        if (a is Map) PhotoAlbum.fromJson(Map<String, dynamic>.from(a)),
    ],
    events: [
      for (final e in (json['events'] as List? ?? const []))
        if (e is Map) FamilyEvent.fromJson(Map<String, dynamic>.from(e)),
    ],
    updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    tombstones: {
      for (final e in ((json['tombstones'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value}',
    },
  );
}

int _byBirthThenName(Member a, Member b) {
  final da = a.birthDate, db = b.birthDate;
  if (da != null && db != null) {
    final c = da.compareTo(db);
    if (c != 0) return c;
  } else if (da != null) {
    return -1;
  } else if (db != null) {
    return 1;
  }
  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
}

class TreeStats {
  const TreeStats({
    required this.total,
    required this.generations,
    required this.male,
    required this.female,
    required this.other,
    required this.living,
    required this.deceased,
    this.oldest,
    this.youngest,
  });

  final int total;
  final int generations;
  final int male;
  final int female;
  final int other;
  final int living;
  final int deceased;
  final Member? oldest;
  final Member? youngest;
}

/// Position of one node on the tree canvas (top-left corner, logical px).
class NodePosition {
  const NodePosition(this.member, this.x, this.y, this.generation);
  final Member member;
  final double x;
  final double y;
  final int generation;
}

/// Generations layout: one row per generation, spouses kept adjacent,
/// rows centred against the widest row. Pure logic, unit-tested.
class TreeLayout {
  TreeLayout(
    this.tree, {
    this.nodeWidth = 156,
    this.nodeHeight = 112,
    this.hGap = 36,
    this.vGap = 72,
  });

  final FamilyTree tree;
  final double nodeWidth;
  final double nodeHeight;
  final double hGap;
  final double vGap;

  late final List<NodePosition> positions = _compute();

  double get width {
    if (positions.isEmpty) return nodeWidth;
    return positions.map((p) => p.x + nodeWidth).reduce(math.max) + hGap;
  }

  double get height {
    if (positions.isEmpty) return nodeHeight;
    return positions.map((p) => p.y + nodeHeight).reduce(math.max) + vGap;
  }

  NodePosition? positionOf(String id) {
    for (final p in positions) {
      if (p.member.id == id) return p;
    }
    return null;
  }

  List<NodePosition> _compute() {
    if (tree.members.isEmpty) return const [];
    final gens = tree.generations();
    final rows = <int, List<Member>>{};
    for (final m in tree.members) {
      rows.putIfAbsent(gens[m.id] ?? 0, () => []).add(m);
    }
    // Order each row: by parents' names (keeps siblings together), then
    // birth/name; afterwards pull each spouse next to their partner.
    for (final row in rows.values) {
      row.sort((a, b) {
        String parentKey(Member m) =>
            '${tree.byId(m.fatherId)?.name ?? ''}|${tree.byId(m.motherId)?.name ?? ''}';
        final c = parentKey(a).compareTo(parentKey(b));
        return c != 0 ? c : _byBirthThenName(a, b);
      });
      final ordered = <Member>[];
      final placed = <String>{};
      for (final m in row) {
        if (!placed.add(m.id)) continue;
        ordered.add(m);
        final spouse = tree.byId(m.spouseId);
        if (spouse != null &&
            (gens[spouse.id] ?? 0) == (gens[m.id] ?? 0) &&
            placed.add(spouse.id)) {
          ordered.add(spouse);
        }
      }
      row
        ..clear()
        ..addAll(ordered);
    }
    final maxRow = rows.values.map((r) => r.length).reduce(math.max);
    final fullWidth = maxRow * (nodeWidth + hGap);
    final result = <NodePosition>[];
    final sortedGens = rows.keys.toList()..sort();
    for (final gen in sortedGens) {
      final row = rows[gen]!;
      final rowWidth = row.length * (nodeWidth + hGap);
      final startX = (fullWidth - rowWidth) / 2 + hGap / 2;
      for (var i = 0; i < row.length; i++) {
        result.add(
          NodePosition(
            row[i],
            startX + i * (nodeWidth + hGap),
            vGap / 2 + gen * (nodeHeight + vGap),
            gen,
          ),
        );
      }
    }
    return result;
  }
}

/// Four-generation sample family seeded on first run. It shows the rule:
/// one person has one family, and ancestors (great-grandfather and
/// great-grandmother) are added as people inside that same family.
FamilyTree demoTree(String name) {
  Member m(
    String id,
    String n,
    Gender g,
    int born, {
    int? died,
    String? father,
    String? mother,
    String? spouse,
    String notes = '',
  }) => Member(
    photoUrl: 'asset:assets/demo/$id.jpg',
    id: id,
    name: n,
    gender: g,
    birthDate: DateTime(born, 3, 14),
    deathDate: died == null ? null : DateTime(died, 11, 2),
    fatherId: father,
    motherId: mother,
    spouseId: spouse,
    notes: notes,
  );
  final tree = FamilyTree(
    id: 'demo',
    name: name,
    members: [
      m(
        'ggp1',
        'Haji Muhammad Khan',
        Gender.male,
        1920,
        died: 1995,
        spouse: 'ggp2',
        notes: 'Great-grandfather.',
      ),
      m(
        'ggp2',
        'Maryam Khan',
        Gender.female,
        1924,
        died: 2001,
        spouse: 'ggp1',
        notes: 'Great-grandmother.',
      ),
      m(
        'gp1',
        'Ahmed Khan',
        Gender.male,
        1948,
        died: 2020,
        father: 'ggp1',
        mother: 'ggp2',
        spouse: 'gp2',
        notes: 'Founder of the family home.',
      ),
      m('gp2', 'Fatima Khan', Gender.female, 1952, spouse: 'gp1'),
      m(
        'p1',
        'Bilal Khan',
        Gender.male,
        1975,
        father: 'gp1',
        mother: 'gp2',
        spouse: 'p2',
      ),
      m('p2', 'Ayesha Khan', Gender.female, 1978, spouse: 'p1'),
      m('a1', 'Sara Khan', Gender.female, 1979, father: 'gp1', mother: 'gp2'),
      m('c1', 'Zain Khan', Gender.male, 2005, father: 'p1', mother: 'p2'),
      m('c2', 'Noor Khan', Gender.female, 2009, father: 'p1', mother: 'p2'),
    ],
  );
  final gp1 = tree.byId('gp1')!;
  gp1.birthPlace = 'Okara';
  gp1.occupation = 'Farmer';
  gp1.marriageDate = DateTime(1972, 6, 12);
  tree.byId('gp2')!.marriageDate = DateTime(1972, 6, 12);
  gp1.events.add(
    LifeEvent(
      id: 'ev1',
      title: 'Built the family home',
      date: DateTime(1985, 4, 1),
      place: 'Okara',
    ),
  );
  gp1.memories.add(
    MemoryStory(
      id: 'mem1',
      title: 'The old courtyard tree',
      body: 'Everyone gathered under it on summer evenings.',
      date: DateTime(1990, 7, 1),
    ),
  );
  // Where the living relatives are now (opted in to the family map).
  void lives(String id, String city, String country) {
    final m = tree.byId(id)!;
    m.livingCity = city;
    m.livingCountry = country;
    m.showOnMap = true;
  }

  lives('gp2', 'Okara', 'Pakistan');
  lives('p1', 'Lahore', 'Pakistan');
  lives('p2', 'Lahore', 'Pakistan');
  lives('a1', 'Dubai', 'UAE');
  lives('c1', 'Lahore', 'Pakistan');
  lives('c2', 'London', 'United Kingdom');
  tree.byId('p1')!.birthPlace = 'Okara';
  tree.byId('p1')!.occupation = 'Teacher';
  tree.albums.add(
    PhotoAlbum(
      id: 'album-demo',
      title: 'Family gatherings',
      description: 'Everyone can add photos here.',
      createdBy: 'Bilal Khan',
      createdAt: DateTime(2026, 12, 20),
      photos: [
        AlbumPhoto(
          id: 'ap1',
          url: 'asset:assets/demo/p1.jpg',
          caption: 'Bilal',
          uploadedBy: 'Bilal Khan',
          createdAt: DateTime(2026, 12, 20),
        ),
        AlbumPhoto(
          id: 'ap2',
          url: 'asset:assets/demo/p2.jpg',
          caption: 'Ayesha',
          uploadedBy: 'Ayesha Khan',
          createdAt: DateTime(2026, 12, 21),
        ),
        AlbumPhoto(
          id: 'ap3',
          url: 'asset:assets/demo/c1.jpg',
          caption: 'Zain',
          uploadedBy: 'Bilal Khan',
          createdAt: DateTime(2026, 12, 22),
        ),
        AlbumPhoto(
          id: 'ap4',
          url: 'asset:assets/demo/c2.jpg',
          caption: 'Noor',
          uploadedBy: 'Sara Khan',
          createdAt: DateTime(2026, 12, 23),
        ),
      ],
    ),
  );
  final now = DateTime.now();
  tree.events.addAll([
    FamilyEvent(
      id: 'event-demo-wedding',
      title: "Zain & Noor's Walima",
      type: 'wedding',
      date: DateTime(now.year, now.month, now.day + 21, 19),
      place: 'Lahore, Pakistan',
      description: 'Whole family invited. Add your photos and videos here after the event.',
      hostMemberId: 'p1',
      createdBy: 'Bilal Khan',
      inviteAll: true,
      rsvps: {'p1': 'going', 'p2': 'going', 'a1': 'maybe', 'c2': 'going'},
      createdAt: now,
      updatedAt: now,
    ),
    FamilyEvent(
      id: 'event-demo-eid',
      title: 'Eid family gathering',
      type: 'gathering',
      date: DateTime(now.year, now.month, now.day - 14, 17),
      place: 'Okara, Pakistan',
      description: 'Eid lunch at the family home.',
      hostMemberId: 'gp2',
      createdBy: 'Fatima Khan',
      inviteAll: true,
      rsvps: {'gp2': 'going', 'p1': 'going', 'p2': 'going', 'c1': 'going'},
      media: [
        AlbumPhoto(
          id: 'em1',
          url: 'asset:assets/demo/gp2.jpg',
          caption: 'Fatima Khan',
          uploadedBy: 'Bilal Khan',
          createdAt: now,
        ),
        AlbumPhoto(
          id: 'em2',
          url: 'asset:assets/demo/p1.jpg',
          caption: 'Bilal Khan',
          uploadedBy: 'Ayesha Khan',
          createdAt: now,
        ),
        AlbumPhoto(
          id: 'em3',
          url: '',
          caption: 'Courtyard video',
          uploadedBy: 'Zain Khan',
          kind: 'video',
          mimeType: 'video/mp4',
          createdAt: now,
        ),
        AlbumPhoto(
          id: 'em4',
          url: 'asset:assets/demo/c2.jpg',
          caption: 'Noor Khan',
          uploadedBy: 'Sara Khan',
          createdAt: now,
        ),
      ],
      createdAt: now,
      updatedAt: now,
    ),
  ]);
  return tree;
}
