import 'dart:math';

import 'package:family_tree_builder/matching.dart';
import 'package:family_tree_builder/models.dart';
import 'package:flutter_test/flutter_test.dart';

FamilyTree branch(String id, String gfName, String selfName) {
  Member m(String mid, String name, int born, {int? died, String? father}) =>
      Member(
        id: mid,
        name: name,
        gender: Gender.male,
        birthDate: DateTime(born),
        deathDate: died == null ? null : DateTime(died),
        fatherId: father,
      );
  return FamilyTree(
    id: id,
    name: id,
    members: [
      m('ggf', 'Haji Allah Ditta', 1910, died: 1980),
      m('gf', gfName, 1940, died: 2010, father: 'ggf'),
      m('father', '$selfName Senior', 1970, father: 'gf'),
      m('self', selfName, 2000, father: 'father'),
    ],
  );
}

void main() {
  test('common ancestor: father of his grandfather and mine are same', () {
    final mine = branch('mine', 'Muhammad Sharif', 'Adnan Ashraf');
    final theirs = branch('theirs', 'Ghulam Sharif', 'Bilal Sharif');
    final recs = recommendationsBetween(mine, theirs);
    expect(recs, isNotEmpty);
    final hit = recs.firstWhere(
      (r) => r.otherMember.name == 'Haji Allah Ditta',
    );
    expect(hit.score, greaterThanOrEqualTo(55));
    // living members of the other family stay hidden (hideLiving default)
    expect(recs.any((r) => r.otherMember.id == 'self'), isFalse);
  });

  test('relationship finder: cousins and ancestor', () {
    final tree = branch('t', 'GF', 'Self');
    // add an uncle + cousin under grandfather
    tree.members.addAll([
      Member(id: 'uncle', name: 'Uncle', gender: Gender.male, fatherId: 'gf'),
      Member(
        id: 'cousin',
        name: 'Cousin',
        gender: Gender.male,
        fatherId: 'uncle',
      ),
    ]);
    final self = tree.byId('self')!;
    expect(relationshipBetween(tree, self, tree.byId('ggf')!).kind, 'ancestor');
    expect(relationshipBetween(tree, self, tree.byId('ggf')!).generations, 3);
    final cousin = relationshipBetween(tree, self, tree.byId('cousin')!);
    expect(cousin.kind, 'cousin');
    expect(cousin.cousinDegree, 1);
  });

  test('family code generation and validation', () {
    final code = generateFamilyCode(Random(7));
    expect(code, matches(RegExp(r'^FTB-[A-Z2-9]{4}-[A-Z2-9]{4}$')));
    expect(isValidFamilyCode(code.toLowerCase()), isTrue);
    expect(isValidFamilyCode('FTB-0000-0000'), isFalse);
    expect(normalizeFamilyCode('ftb-abcd-2345'), 'FTBABCD2345');
  });

  test('name matching ignores titles', () {
    expect(nameScore('Haji Allah Ditta', 'Allah Ditta'), 50);
    expect(normalizeName('Muhammad Adnan Ashraf'), 'adnan ashraf');
  });
}
