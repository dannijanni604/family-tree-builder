import 'dart:convert';

import 'package:family_tree_builder/app_state.dart';
import 'package:family_tree_builder/models.dart';
import 'package:family_tree_builder/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Member', () {
    test('initials and years label', () {
      final m = Member(
        id: '1',
        name: 'Ada Lovelace Byron',
        birthDate: DateTime(1815),
        deathDate: DateTime(1852),
      );
      expect(m.initials, 'AL');
      expect(m.yearsLabel, '1815 – 1852');
      expect(m.isLiving, isFalse);
      expect(Member(id: '2', name: '  ').initials, '?');
    });

    test('JSON round-trip', () {
      final m = Member(
        id: 'a',
        name: 'Test Person',
        gender: Gender.female,
        birthDate: DateTime(1990, 5, 4),
        notes: 'hello',
        fatherId: 'f',
        spouseId: 's',
      );
      final back = Member.fromJson(
        Map<String, dynamic>.from(jsonDecode(jsonEncode(m.toJson())) as Map),
      );
      expect(back.name, m.name);
      expect(back.gender, Gender.female);
      expect(back.birthDate, m.birthDate);
      expect(back.fatherId, 'f');
      expect(back.spouseId, 's');
    });
  });

  group('FamilyTree relationships', () {
    test('demo tree: generations, children, siblings, stats', () {
      final tree = demoTree('Demo');
      expect(tree.members, hasLength(9));
      expect(tree.generationCount, 4);
      final gens = tree.generations();
      expect(gens['ggp1'], 0);
      expect(gens['gp1'], 1);
      expect(gens['p1'], 2);
      expect(gens['c1'], 3);
      expect(gens['gp2'], gens['gp1']); // spouses share a row
      expect(tree.childrenOf('p1').map((m) => m.id), ['c1', 'c2']);
      expect(tree.siblingsOf(tree.byId('c1')!).map((m) => m.id), ['c2']);
      expect(tree.siblingsOf(tree.byId('p1')!).map((m) => m.id), ['a1']);
      final stats = tree.stats;
      expect(stats.total, 9);
      expect(stats.generations, 4);
      expect(stats.deceased, 3);
      expect(stats.living, 6);
      expect(stats.oldest!.id, 'ggp1');
      expect(stats.youngest!.id, 'c2');
    });

    test('search matches name and notes, case-insensitive', () {
      final tree = demoTree('Demo');
      expect(tree.search('noor').single.id, 'c2');
      expect(tree.search('FOUNDER').single.id, 'gp1');
      expect(tree.search('zzz'), isEmpty);
      expect(tree.search(''), hasLength(9));
    });

    test('spouse links stay reciprocal; delete scrubs references', () {
      final tree = FamilyTree(
        id: 't',
        name: 'T',
        members: [
          Member(id: 'a', name: 'A'),
          Member(id: 'b', name: 'B'),
          Member(id: 'c', name: 'C', fatherId: 'a', motherId: 'b'),
        ],
      );
      tree.upsertMember(Member(id: 'a', name: 'A', spouseId: 'b'));
      expect(tree.byId('b')!.spouseId, 'a');
      // Reassigning a spouse clears the previous partner.
      tree.upsertMember(Member(id: 'a', name: 'A', spouseId: 'c'));
      expect(tree.byId('b')!.spouseId, isNull);
      expect(tree.byId('c')!.spouseId, 'a');
      tree.removeMember('a');
      expect(tree.byId('c')!.fatherId, isNull);
      expect(tree.byId('c')!.spouseId, isNull);
      expect(tree.members, hasLength(2));
    });

    test('generation calc is cycle-safe', () {
      final tree = FamilyTree(
        id: 't',
        name: 'T',
        members: [
          Member(id: 'a', name: 'A', fatherId: 'b'),
          Member(id: 'b', name: 'B', fatherId: 'a'),
        ],
      );
      expect(tree.generations().keys, containsAll(['a', 'b']));
    });

    test('tree JSON round-trip and import decoding shapes', () {
      final tree = demoTree('Demo');
      final listJson = jsonEncode([tree.toJson()]);
      expect(AppState.decodeTrees(listJson).single.members, hasLength(9));
      expect(
        AppState.decodeImport(jsonEncode(tree.toJson())).single.id,
        'demo',
      );
      expect(
        AppState.decodeImport(
          jsonEncode({
            'trees': [tree.toJson()],
          }),
        ).single.name,
        'Demo',
      );
      expect(() => AppState.decodeImport('not json'), throwsFormatException);
    });
  });

  group('TreeLayout', () {
    test('rows are generations, spouses adjacent, no overlap in a row', () {
      final tree = demoTree('Demo');
      final layout = TreeLayout(tree);
      expect(layout.positions, hasLength(9));
      final gp1 = layout.positionOf('gp1')!;
      final gp2 = layout.positionOf('gp2')!;
      final c1 = layout.positionOf('c1')!;
      expect(gp1.y, gp2.y);
      expect((gp1.x - gp2.x).abs(), layout.nodeWidth + layout.hGap);
      expect(c1.y, greaterThan(gp1.y));
      expect(layout.width, greaterThan(0));
      expect(layout.height, greaterThan(c1.y));
      // Same-row cards never overlap horizontally.
      final byRow = <double, List<NodePosition>>{};
      for (final p in layout.positions) {
        byRow.putIfAbsent(p.y, () => []).add(p);
      }
      for (final row in byRow.values) {
        row.sort((a, b) => a.x.compareTo(b.x));
        for (var i = 1; i < row.length; i++) {
          expect(
            row[i].x,
            greaterThanOrEqualTo(row[i - 1].x + layout.nodeWidth),
          );
        }
      }
    });

    test('empty tree layout', () {
      final layout = TreeLayout(FamilyTree(id: 'e', name: 'Empty'));
      expect(layout.positions, isEmpty);
      expect(layout.width, greaterThan(0));
    });
  });

  group('ApiClient stub', () {
    test('empty base URL means offline / not configured', () {
      expect(ApiClient(baseUrl: '').isConfigured, isFalse);
      expect(
        ApiClient(baseUrl: ' https://api.example.com/ ').isConfigured,
        isTrue,
      );
    });
  });
}
