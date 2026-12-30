import 'dart:convert';

import 'matching.dart';
import 'models.dart';

/// Phase-3 heritage features: timeline, places, reminders, duplicates,
/// GEDCOM import/export, printable exports, insights and search filters.
/// Pure logic (no Flutter imports) so everything is unit-testable.

// ---------- timeline ----------
class TimelineEntry {
  const TimelineEntry({
    required this.date,
    required this.member,
    required this.kind,
    required this.title,
    this.place = '',
  });
  final DateTime date;
  final Member member;

  /// birth | death | marriage | event | memory
  final String kind;
  final String title;
  final String place;
}

List<TimelineEntry> familyTimeline(FamilyTree tree) {
  final out = <TimelineEntry>[];
  final seenMarriages = <String>{};
  for (final m in tree.members) {
    if (m.birthDate != null) {
      out.add(
        TimelineEntry(
          date: m.birthDate!,
          member: m,
          kind: 'birth',
          title: m.name,
          place: m.birthPlace,
        ),
      );
    }
    if (m.deathDate != null) {
      out.add(
        TimelineEntry(
          date: m.deathDate!,
          member: m,
          kind: 'death',
          title: m.name,
          place: m.deathPlace,
        ),
      );
    }
    if (m.marriageDate != null) {
      final key = ([m.id, m.spouseId ?? '']..sort()).join('|');
      if (seenMarriages.add(key)) {
        final spouse = tree.byId(m.spouseId);
        out.add(
          TimelineEntry(
            date: m.marriageDate!,
            member: m,
            kind: 'marriage',
            title: spouse == null ? m.name : '${m.name} & ${spouse.name}',
          ),
        );
      }
    }
    for (final e in m.events) {
      if (e.date != null) {
        out.add(
          TimelineEntry(
            date: e.date!,
            member: m,
            kind: 'event',
            title: e.title,
            place: e.place,
          ),
        );
      }
    }
    for (final s in m.memories) {
      if (s.date != null) {
        out.add(
          TimelineEntry(
            date: s.date!,
            member: m,
            kind: 'memory',
            title: s.title,
          ),
        );
      }
    }
  }
  out.sort((a, b) => a.date.compareTo(b.date));
  return out;
}

// ---------- places ----------
class PlaceGroup {
  const PlaceGroup(this.place, this.members, this.eventCount);
  final String place;
  final List<Member> members;
  final int eventCount;
}

List<PlaceGroup> familyPlaces(FamilyTree tree) {
  final map = <String, Set<String>>{};
  final events = <String, int>{};
  void add(String place, Member m) {
    final p = place.trim();
    if (p.isEmpty) return;
    map.putIfAbsent(p, () => {}).add(m.id);
  }

  for (final m in tree.members) {
    add(m.birthPlace, m);
    add(m.deathPlace, m);
    for (final e in m.events) {
      add(e.place, m);
      if (e.place.trim().isNotEmpty) {
        events[e.place.trim()] = (events[e.place.trim()] ?? 0) + 1;
      }
    }
  }
  final out = [
    for (final e in map.entries)
      PlaceGroup(
        e.key,
        e.value.map((id) => tree.byId(id)!).toList()
          ..sort((a, b) => a.name.compareTo(b.name)),
        events[e.key] ?? 0,
      ),
  ]..sort((a, b) => b.members.length.compareTo(a.members.length));
  return out;
}

/// OpenStreetMap search link for a place name (no API key needed).
String placeMapUrl(String place) =>
    'https://www.openstreetmap.org/search?query=${Uri.encodeQueryComponent(place)}';

// ---------- reminders ----------
class Reminder {
  const Reminder({
    required this.member,
    required this.kind,
    required this.date,
    required this.daysAway,
    required this.years,
    this.spouse,
  });
  final Member member;

  /// birthday | anniversary | remembrance
  final String kind;
  final DateTime date;
  final int daysAway;
  final int years;
  final Member? spouse;
}

DateTime _nextAnnual(DateTime original, DateTime today) {
  var candidate = DateTime(today.year, original.month, original.day);
  final t = DateTime(today.year, today.month, today.day);
  if (candidate.isBefore(t)) {
    candidate = DateTime(today.year + 1, original.month, original.day);
  }
  return candidate;
}

/// Birthdays (living), wedding anniversaries and remembrance days
/// coming up within [withinDays], soonest first.
List<Reminder> upcomingReminders(
  FamilyTree tree, {
  DateTime? now,
  int withinDays = 60,
}) {
  final today = now ?? DateTime.now();
  final t = DateTime(today.year, today.month, today.day);
  final out = <Reminder>[];
  final seenAnniv = <String>{};
  void add(Member m, String kind, DateTime original, [Member? spouse]) {
    final date = _nextAnnual(original, today);
    final days = date.difference(t).inDays;
    if (days <= withinDays) {
      out.add(
        Reminder(
          member: m,
          kind: kind,
          date: date,
          daysAway: days,
          years: date.year - original.year,
          spouse: spouse,
        ),
      );
    }
  }

  for (final m in tree.members) {
    if (m.isLiving && m.birthDate != null) add(m, 'birthday', m.birthDate!);
    if (!m.isLiving && m.deathDate != null) {
      add(m, 'remembrance', m.deathDate!);
    }
    if (m.marriageDate != null) {
      final key = ([m.id, m.spouseId ?? '']..sort()).join('|');
      if (seenAnniv.add(key)) {
        add(m, 'anniversary', m.marriageDate!, tree.byId(m.spouseId));
      }
    }
  }
  out.sort((a, b) => a.daysAway.compareTo(b.daysAway));
  return out;
}

// ---------- duplicates ----------
class DuplicatePair {
  const DuplicatePair(this.a, this.b, this.score, this.reasons);
  final Member a;
  final Member b;
  final int score;
  final List<String> reasons;
}

/// Likely duplicate people inside one tree (same/similar name + dates).
List<DuplicatePair> findDuplicates(FamilyTree tree, {int threshold = 55}) {
  final out = <DuplicatePair>[];
  final members = tree.members;
  for (var i = 0; i < members.length; i++) {
    for (var j = i + 1; j < members.length; j++) {
      final a = members[i], b = members[j];
      var score = nameScore(a.name, b.name);
      final reasons = <String>[];
      if (score >= 90) reasons.add('name');
      if (a.birthDate != null && b.birthDate != null) {
        final diff = (a.birthDate!.year - b.birthDate!.year).abs();
        if (diff == 0) {
          score += 25;
          reasons.add('birthYear');
        } else if (diff <= 2) {
          score += 10;
          reasons.add('birthYearNear');
        } else if (diff > 10) {
          score -= 30;
        }
      }
      if (a.gender == b.gender && a.gender != Gender.other) score += 5;
      if (a.fatherId != null && a.fatherId == b.fatherId) {
        score += 15;
        reasons.add('sameFather');
      }
      if (a.spouseId != null && a.spouseId == b.spouseId) {
        score += 15;
        reasons.add('sameSpouse');
      }
      if (score >= threshold && reasons.isNotEmpty) {
        out.add(DuplicatePair(a, b, score > 100 ? 100 : score, reasons));
      }
    }
  }
  out.sort((x, y) => y.score.compareTo(x.score));
  return out;
}

// ---------- search filters ----------
enum MemberFilter { all, living, deceased, withPhoto, withMemories, roots }

List<Member> filterMembers(
  FamilyTree tree,
  String query,
  MemberFilter filter, {
  Gender? gender,
  int? generation,
}) {
  var results = tree.search(query);
  results = switch (filter) {
    MemberFilter.all => results,
    MemberFilter.living => results.where((m) => m.isLiving).toList(),
    MemberFilter.deceased => results.where((m) => !m.isLiving).toList(),
    MemberFilter.withPhoto =>
      results.where((m) => m.allPhotos.isNotEmpty).toList(),
    MemberFilter.withMemories =>
      results.where((m) => m.memories.isNotEmpty).toList(),
    MemberFilter.roots =>
      results.where((m) => m.fatherId == null && m.motherId == null).toList(),
  };
  if (gender != null) {
    results = results.where((m) => m.gender == gender).toList();
  }
  if (generation != null) {
    final gens = tree.generations();
    results = results.where((m) => gens[m.id] == generation).toList();
  }
  return results;
}

// ---------- insights ----------
class TreeInsights {
  const TreeInsights({
    required this.averageLifespan,
    required this.longestLived,
    required this.mostChildren,
    required this.mostChildrenCount,
    required this.surnameCounts,
    required this.birthDecades,
    required this.withPhotos,
    required this.memories,
    required this.events,
    required this.places,
    required this.completeness,
  });
  final double? averageLifespan;
  final Member? longestLived;
  final Member? mostChildren;
  final int mostChildrenCount;
  final Map<String, int> surnameCounts;
  final Map<int, int> birthDecades;
  final int withPhotos;
  final int memories;
  final int events;
  final int places;

  /// 0..1 share of key fields filled across members.
  final double completeness;
}

TreeInsights treeInsights(FamilyTree tree) {
  final deceased = tree.members
      .where((m) => m.age != null && !m.isLiving)
      .toList();
  Member? longest;
  for (final m in deceased) {
    if (longest == null || m.age! > longest.age!) longest = m;
  }
  Member? mostChildren;
  var mostCount = 0;
  for (final m in tree.members) {
    final c = tree.childrenOf(m.id).length;
    if (c > mostCount) {
      mostCount = c;
      mostChildren = m;
    }
  }
  final surnames = <String, int>{};
  final decades = <int, int>{};
  for (final m in tree.members) {
    final parts = m.name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      surnames[parts.last] = (surnames[parts.last] ?? 0) + 1;
    }
    if (m.birthDate != null) {
      final d = (m.birthDate!.year ~/ 10) * 10;
      decades[d] = (decades[d] ?? 0) + 1;
    }
  }
  var filled = 0, total = 0;
  for (final m in tree.members) {
    for (final ok in [
      m.birthDate != null,
      m.gender != Gender.other,
      m.fatherId != null || m.motherId != null,
      m.allPhotos.isNotEmpty,
      m.birthPlace.isNotEmpty,
      m.notes.isNotEmpty,
    ]) {
      total++;
      if (ok) filled++;
    }
  }
  return TreeInsights(
    averageLifespan: deceased.isEmpty
        ? null
        : deceased.map((m) => m.age!).reduce((a, b) => a + b) / deceased.length,
    longestLived: longest,
    mostChildren: mostChildren,
    mostChildrenCount: mostCount,
    surnameCounts: surnames,
    birthDecades: decades,
    withPhotos: tree.members.where((m) => m.allPhotos.isNotEmpty).length,
    memories: tree.members.fold(0, (s, m) => s + m.memories.length),
    events: tree.members.fold(0, (s, m) => s + m.events.length),
    places: familyPlaces(tree).length,
    completeness: total == 0 ? 0 : filled / total,
  );
}

// ---------- GEDCOM ----------
const _months = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
];

String _gedDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

DateTime? _parseGedDate(String value) {
  final m = RegExp(r'(\d{1,2})\s+([A-Z]{3})\s+(\d{3,4})')
      .firstMatch(value.toUpperCase());
  if (m != null) {
    final month = _months.indexOf(m.group(2)!) + 1;
    if (month > 0) {
      return DateTime(int.parse(m.group(3)!), month, int.parse(m.group(1)!));
    }
  }
  final y = RegExp(r'\b(\d{4})\b').firstMatch(value);
  return y == null ? null : DateTime(int.parse(y.group(1)!));
}

/// GEDCOM 5.5.1 export (Ancestry / MyHeritage / FamilySearch interchange).
String exportGedcom(FamilyTree tree) {
  final b = StringBuffer()
    ..writeln('0 HEAD')
    ..writeln('1 SOUR Family Tree Builder')
    ..writeln('1 GEDC')
    ..writeln('2 VERS 5.5.1')
    ..writeln('2 FORM LINEAGE-LINKED')
    ..writeln('1 CHAR UTF-8');
  final ids = <String, String>{};
  for (var i = 0; i < tree.members.length; i++) {
    ids[tree.members[i].id] = '@I${i + 1}@';
  }
  // Families: spouse pairs + children grouped by parent pair.
  final families =
      <
        String,
        ({
          String? husb,
          String? wife,
          List<String> children,
          DateTime? marriage,
        })
      >{};
  String famKey(String? a, String? b) => ([a ?? '', b ?? '']..sort()).join('|');
  for (final m in tree.members) {
    if (m.spouseId != null && tree.byId(m.spouseId) != null) {
      final key = famKey(m.id, m.spouseId);
      families.putIfAbsent(key, () {
        final spouse = tree.byId(m.spouseId)!;
        final husb = m.gender == Gender.female ? spouse : m;
        final wife = husb.id == m.id ? spouse : m;
        return (
          husb: husb.id,
          wife: wife.id,
          children: <String>[],
          marriage: m.marriageDate ?? spouse.marriageDate,
        );
      });
    }
    if (m.fatherId != null || m.motherId != null) {
      final key = famKey(m.fatherId, m.motherId);
      final fam = families.putIfAbsent(
        key,
        () => (
          husb: m.fatherId,
          wife: m.motherId,
          children: <String>[],
          marriage: null,
        ),
      );
      fam.children.add(m.id);
    }
  }
  final famIds = <String, String>{};
  var fi = 0;
  for (final key in families.keys) {
    famIds[key] = '@F${++fi}@';
  }
  for (final m in tree.members) {
    b.writeln('0 ${ids[m.id]} INDI');
    final parts = m.name.trim().split(RegExp(r'\s+'));
    final surname = parts.length > 1 ? parts.last : '';
    final given = surname.isEmpty
        ? m.name
        : parts.sublist(0, parts.length - 1).join(' ');
    b.writeln('1 NAME $given${surname.isEmpty ? '' : ' /$surname/'}');
    b.writeln(
      '1 SEX ${switch (m.gender) {
        Gender.male => 'M',
        Gender.female => 'F',
        Gender.other => 'U',
      }}',
    );
    if (m.birthDate != null || m.birthPlace.isNotEmpty) {
      b.writeln('1 BIRT');
      if (m.birthDate != null) b.writeln('2 DATE ${_gedDate(m.birthDate!)}');
      if (m.birthPlace.isNotEmpty) b.writeln('2 PLAC ${m.birthPlace}');
    }
    if (m.deathDate != null || m.deathPlace.isNotEmpty) {
      b.writeln('1 DEAT');
      if (m.deathDate != null) b.writeln('2 DATE ${_gedDate(m.deathDate!)}');
      if (m.deathPlace.isNotEmpty) b.writeln('2 PLAC ${m.deathPlace}');
    }
    if (m.occupation.isNotEmpty) b.writeln('1 OCCU ${m.occupation}');
    for (final e in m.events) {
      b.writeln('1 EVEN ${e.title}');
      if (e.date != null) b.writeln('2 DATE ${_gedDate(e.date!)}');
      if (e.place.isNotEmpty) b.writeln('2 PLAC ${e.place}');
    }
    if (m.notes.isNotEmpty) {
      b.writeln('1 NOTE ${m.notes.replaceAll('\n', ' ')}');
    }
    if (m.fatherId != null || m.motherId != null) {
      final key = famKey(m.fatherId, m.motherId);
      if (famIds[key] != null) b.writeln('1 FAMC ${famIds[key]}');
    }
    if (m.spouseId != null) {
      final key = famKey(m.id, m.spouseId);
      if (famIds[key] != null) b.writeln('1 FAMS ${famIds[key]}');
    }
  }
  for (final entry in families.entries) {
    final fam = entry.value;
    b.writeln('0 ${famIds[entry.key]} FAM');
    if (fam.husb != null && ids[fam.husb] != null) {
      b.writeln('1 HUSB ${ids[fam.husb]}');
    }
    if (fam.wife != null && ids[fam.wife] != null) {
      b.writeln('1 WIFE ${ids[fam.wife]}');
    }
    if (fam.marriage != null) {
      b.writeln('1 MARR');
      b.writeln('2 DATE ${_gedDate(fam.marriage!)}');
    }
    for (final child in fam.children) {
      if (ids[child] != null) b.writeln('1 CHIL ${ids[child]}');
    }
  }
  b.writeln('0 TRLR');
  return b.toString();
}

/// Parse GEDCOM 5.5.1 (INDI/FAM, NAME/SEX/BIRT/DEAT/MARR/OCCU/NOTE/EVEN).
FamilyTree importGedcomTree(String text, {String name = 'Imported family'}) {
  final members = <String, Member>{};
  final families = <String, Map<String, dynamic>>{};
  String? currentId;
  var currentKind = '';
  String? currentEvent; // BIRT/DEAT/MARR/EVEN
  Member? currentMember;
  Map<String, dynamic>? currentFam;

  for (final raw in const LineSplitter().convert(text)) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final match = RegExp(r'^(\d+)\s+(?:(@[^@]+@)\s+)?(\S+)(?:\s+(.*))?$')
        .firstMatch(line);
    if (match == null) continue;
    final level = int.parse(match.group(1)!);
    final xref = match.group(2);
    final tag = match.group(3)!;
    final value = (match.group(4) ?? '').trim();
    if (level == 0) {
      currentId = xref;
      currentKind = tag;
      currentEvent = null;
      currentMember = null;
      currentFam = null;
      if (tag == 'INDI' && xref != null) {
        currentMember = Member(id: newId(), name: '');
        members[xref] = currentMember;
      } else if (tag == 'FAM' && xref != null) {
        currentFam = {'children': <String>[]};
        families[xref] = currentFam;
      }
      continue;
    }
    if (currentKind == 'INDI' && currentMember != null) {
      final m = currentMember;
      if (level == 1) {
        currentEvent = ['BIRT', 'DEAT', 'EVEN'].contains(tag) ? tag : null;
        switch (tag) {
          case 'NAME':
            m.name = value
                .replaceAll('/', '')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
          case 'SEX':
            m.gender = value == 'M'
                ? Gender.male
                : value == 'F'
                ? Gender.female
                : Gender.other;
          case 'OCCU':
            m.occupation = value;
          case 'NOTE':
            m.notes = m.notes.isEmpty ? value : '${m.notes}\n$value';
          case 'EVEN':
            m.events.add(
              LifeEvent(id: newId(), title: value.isEmpty ? 'Event' : value),
            );
        }
      } else if (level == 2) {
        if (tag == 'DATE') {
          final d = _parseGedDate(value);
          if (currentEvent == 'BIRT') m.birthDate = d;
          if (currentEvent == 'DEAT') m.deathDate = d;
          if (currentEvent == 'EVEN' && m.events.isNotEmpty) {
            m.events.last.date = d;
          }
        }
        if (tag == 'PLAC') {
          if (currentEvent == 'BIRT') m.birthPlace = value;
          if (currentEvent == 'DEAT') m.deathPlace = value;
          if (currentEvent == 'EVEN' && m.events.isNotEmpty) {
            m.events.last.place = value;
          }
        }
      }
    } else if (currentKind == 'FAM' && currentFam != null) {
      if (level == 1) {
        currentEvent = tag == 'MARR' ? 'MARR' : null;
        switch (tag) {
          case 'HUSB':
            currentFam['husb'] = value;
          case 'WIFE':
            currentFam['wife'] = value;
          case 'CHIL':
            (currentFam['children'] as List<String>).add(value);
        }
      } else if (level == 2 && tag == 'DATE' && currentEvent == 'MARR') {
        currentFam['marriage'] = _parseGedDate(value);
      }
    }
    // currentId kept for clarity/debugging
    assert(currentId == null || currentId.startsWith('@'));
  }

  for (final fam in families.values) {
    final husb = members[fam['husb']];
    final wife = members[fam['wife']];
    if (husb != null && wife != null) {
      husb.spouseId = wife.id;
      wife.spouseId = husb.id;
    }
    final marriage = fam['marriage'] as DateTime?;
    if (marriage != null) {
      husb?.marriageDate = marriage;
      wife?.marriageDate = marriage;
    }
    for (final childRef in fam['children'] as List<String>) {
      final child = members[childRef];
      if (child == null) continue;
      if (husb != null) child.fatherId = husb.id;
      if (wife != null) child.motherId = wife.id;
    }
  }
  final list = members.values.where((m) => m.name.isNotEmpty).toList();
  if (list.isEmpty) throw const FormatException('No people found in GEDCOM');
  return FamilyTree(id: newId(), name: name, members: list);
}

// ---------- printable exports ----------
String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Printable family-tree poster as SVG (opens/prints anywhere, scales).
String exportTreeSvg(FamilyTree tree) {
  final layout = TreeLayout(tree);
  final w = layout.width.ceil() + 40;
  final h = layout.height.ceil() + 110;
  final b = StringBuffer()
    ..writeln(
      '<svg xmlns="http://www.w3.org/2000/svg" width="$w" height="$h" viewBox="0 0 $w $h">',
    )
    ..writeln('<rect width="100%" height="100%" fill="#F7F5EF"/>')
    ..writeln(
      '<text x="${w / 2}" y="44" text-anchor="middle" font-family="Georgia,serif" font-size="30" fill="#147A5C">${_esc(tree.name)}</text>',
    );
  for (final pos in layout.positions) {
    final m = pos.member;
    for (final parentId in [m.fatherId, m.motherId]) {
      final parent = parentId == null ? null : layout.positionOf(parentId);
      if (parent == null) continue;
      final x1 = parent.x + 20 + layout.nodeWidth / 2;
      final y1 = parent.y + 70 + layout.nodeHeight;
      final x2 = pos.x + 20 + layout.nodeWidth / 2;
      final y2 = pos.y + 70;
      b.writeln(
        '<path d="M$x1 $y1 C $x1 ${(y1 + y2) / 2}, $x2 ${(y1 + y2) / 2}, $x2 $y2" fill="none" stroke="#C98A2D" stroke-width="2"/>',
      );
    }
  }
  for (final pos in layout.positions) {
    final m = pos.member;
    final x = pos.x + 20, y = pos.y + 70;
    b
      ..writeln(
        '<rect x="$x" y="$y" width="${layout.nodeWidth}" height="${layout.nodeHeight}" rx="14" fill="white" stroke="#147A5C" stroke-width="1.5"/>',
      )
      ..writeln(
        '<circle cx="${x + layout.nodeWidth / 2}" cy="${y + 30}" r="20" fill="#EAF1EC"/>',
      )
      ..writeln(
        '<text x="${x + layout.nodeWidth / 2}" y="${y + 37}" text-anchor="middle" font-family="Arial" font-weight="bold" font-size="15" fill="#147A5C">${_esc(m.initials)}</text>',
      )
      ..writeln(
        '<text x="${x + layout.nodeWidth / 2}" y="${y + 68}" text-anchor="middle" font-family="Arial" font-weight="bold" font-size="13" fill="#1c1c1c">${_esc(m.name)}</text>',
      )
      ..writeln(
        '<text x="${x + layout.nodeWidth / 2}" y="${y + 88}" text-anchor="middle" font-family="Arial" font-size="11" fill="#666">${_esc(m.yearsLabel)}</text>',
      );
  }
  b.writeln('</svg>');
  return b.toString();
}

/// Minimal valid multi-page PDF (text roster + timeline), no dependencies.
/// Non-Latin text is kept as UTF-8 in content streams; viewers vary, so the
/// SVG poster remains the pixel-perfect print option.
List<int> exportTreePdf(FamilyTree tree) {
  final lines = <String>[
    tree.name,
    '${tree.members.length} members - ${tree.generationCount} generations',
    '',
    ...tree
        .search('')
        .map(
          (m) =>
              '${m.name}${m.yearsLabel.isEmpty ? '' : ' (${m.yearsLabel})'}'
              '${m.birthPlace.isEmpty ? '' : ' - ${m.birthPlace}'}'
              '${m.occupation.isEmpty ? '' : ' - ${m.occupation}'}',
        ),
    '',
    'Timeline',
    ...familyTimeline(tree).map(
      (e) =>
          '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}  ${e.kind}: ${e.title}',
    ),
  ];
  const perPage = 44;
  final pages = <List<String>>[];
  for (var i = 0; i < lines.length; i += perPage) {
    pages.add(
      lines.sublist(i, i + perPage > lines.length ? lines.length : i + perPage),
    );
  }
  if (pages.isEmpty) pages.add([tree.name]);

  String pdfEsc(String s) => s
      .replaceAll('\\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)')
      .replaceAll(RegExp(r'[^\x20-\x7E]'), '?');

  final objects = <String>[];
  // 1 catalog, 2 pages, 3 font; page/content pairs follow.
  final pageIds = [for (var i = 0; i < pages.length; i++) 4 + i * 2];
  objects.add('<< /Type /Catalog /Pages 2 0 R >>');
  objects.add(
    '<< /Type /Pages /Kids [${pageIds.map((id) => '$id 0 R').join(' ')}] /Count ${pages.length} >>',
  );
  objects.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');
  for (var i = 0; i < pages.length; i++) {
    final contentId = pageIds[i] + 1;
    objects.add(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
      '/Resources << /Font << /F1 3 0 R >> >> /Contents $contentId 0 R >>',
    );
    final stream = StringBuffer('BT /F1 18 Tf 48 790 Td 22 TL\n');
    for (var j = 0; j < pages[i].length; j++) {
      if (j == 1) stream.write('/F1 11 Tf\n');
      stream.write('(${pdfEsc(pages[i][j])}) Tj T*\n');
    }
    stream.write('ET');
    final s = stream.toString();
    objects.add('<< /Length ${s.length} >>\nstream\n$s\nendstream');
  }

  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    out.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write(
    'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF',
  );
  return latin1.encode(out.toString());
}
