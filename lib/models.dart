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
  });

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
  );
}

/// A named family with its members.
class FamilyTree {
  FamilyTree({
    required this.id,
    required this.name,
    List<Member>? members,
    this.inviteCode,
    this.discoverable = false,
    this.hideLiving = true,
  }) : members = members ?? [];

  final String id;
  String name;
  final List<Member> members;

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
              m.notes.toLowerCase().contains(q),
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

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'inviteCode': inviteCode,
    'discoverable': discoverable,
    'hideLiving': hideLiving,
    'members': members.map((m) => m.toJson()).toList(),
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
    this.nodeWidth = 148,
    this.nodeHeight = 104,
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

/// Three-generation sample family seeded on first run.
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
  return FamilyTree(
    id: 'demo',
    name: name,
    members: [
      m(
        'gp1',
        'Ahmed Khan',
        Gender.male,
        1948,
        died: 2020,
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
}
