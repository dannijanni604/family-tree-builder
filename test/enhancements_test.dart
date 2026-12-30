import 'dart:convert';

import 'package:family_tree_builder/enhancements.dart';
import 'package:family_tree_builder/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FamilyTree sample() {
    final tree = demoTree('Demo');
    final gp2 = tree.byId('gp2')!;
    gp2.birthDate = DateTime(1952, 12, 31);
    tree.members.add(
      Member(
        id: 'dup',
        name: 'Ahmed Khan',
        gender: Gender.male,
        birthDate: DateTime(1948, 5, 1),
        photoUrl: 'https://example.com/a.jpg',
        events: [
          LifeEvent(
            id: 'e9',
            title: 'Moved',
            date: DateTime(1970),
            place: 'Lahore',
          ),
        ],
        memories: [MemoryStory(id: 'm9', title: 'Story', body: 'Once...')],
      ),
    );
    return tree;
  }

  test('timeline, places, reminders, insights', () {
    final tree = sample();
    final timeline = familyTimeline(tree);
    expect(timeline.first.date.year, 1920);
    expect(timeline.any((e) => e.kind == 'marriage'), isTrue);
    expect(timeline.any((e) => e.kind == 'memory'), isTrue);
    expect(
      familyPlaces(tree).map((p) => p.place),
      containsAll(['Okara', 'Lahore']),
    );
    expect(placeMapUrl('Okara City'), contains('Okara+City'));
    final reminders = upcomingReminders(
      tree,
      now: DateTime(2026, 12, 30),
      withinDays: 5,
    );
    expect(
      reminders.any((r) => r.kind == 'birthday' && r.member.id == 'gp2'),
      isTrue,
    );
    final insights = treeInsights(tree);
    expect(
      insights.withPhotos,
      tree.members.length,
    ); // demo portraits + added photo
    expect(insights.memories, greaterThanOrEqualTo(2));
    expect(insights.completeness, inInclusiveRange(0, 1));
    expect(insights.surnameCounts['Khan'], tree.members.length);
  });

  test('duplicates, filters and merge', () {
    final tree = sample();
    final dupes = findDuplicates(tree);
    expect(
      dupes.any((d) => {d.a.id, d.b.id}.containsAll(['gp1', 'dup'])),
      isTrue,
    );
    expect(
      filterMembers(tree, '', MemberFilter.withPhoto).length,
      tree.members.length,
    );
    expect(filterMembers(tree, 'lahore', MemberFilter.all).length, 1);
    expect(
      filterMembers(tree, '', MemberFilter.roots).map((m) => m.id),
      contains('ggp1'),
    );
    expect(tree.mergeMembers('gp1', 'dup'), isTrue);
    expect(tree.byId('dup'), isNull);
    expect(tree.byId('gp1')!.allPhotos, contains('https://example.com/a.jpg'));
    expect(tree.byId('gp1')!.memories.length, greaterThanOrEqualTo(2));
    expect(tree.byId('p1')!.fatherId, 'gp1');
  });

  test('GEDCOM round trip preserves people, parents, spouse, places', () {
    final tree = sample();
    final ged = exportGedcom(tree);
    expect(ged, contains('0 HEAD'));
    expect(ged, contains('PLAC Okara'));
    final imported = importGedcomTree(ged, name: 'Round trip');
    expect(imported.members.length, tree.members.length);
    final bilal = imported.members.firstWhere((m) => m.name == 'Bilal Khan');
    expect(imported.byId(bilal.fatherId)?.name, 'Ahmed Khan');
    expect(imported.byId(bilal.spouseId)?.name, 'Ayesha Khan');
    final ahmed = imported.members.firstWhere((m) => m.name == 'Ahmed Khan');
    expect(ahmed.birthPlace, 'Okara');
    expect(ahmed.marriageDate?.year, 1972);
  });

  test('printable SVG and PDF exports are valid', () {
    final tree = sample();
    final svg = exportTreeSvg(tree);
    expect(svg, startsWith('<svg'));
    expect(svg, contains('Ahmed Khan'));
    final pdf = exportTreePdf(tree);
    expect(latin1.decode(pdf.take(8).toList()), startsWith('%PDF-1.4'));
    expect(latin1.decode(pdf), contains('%%EOF'));
  });

  test('member JSON round trip keeps phase-3 fields', () {
    final tree = sample();
    final restored = FamilyTree.fromJson(
      jsonDecode(jsonEncode(tree.toJson())) as Map<String, dynamic>,
    );
    final gp1 = restored.byId('gp1')!;
    expect(gp1.birthPlace, 'Okara');
    expect(gp1.events.single.title, 'Built the family home');
    expect(gp1.memories.single.title, 'The old courtyard tree');
    expect(gp1.marriageDate?.year, 1972);
  });
}
