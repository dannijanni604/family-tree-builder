import 'dart:convert';

import 'package:family_tree_builder/app_state.dart';
import 'package:family_tree_builder/main.dart';
import 'package:family_tree_builder/matching.dart';
import 'package:family_tree_builder/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('demo is one family with great-grandparents inside it', () async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(demoName: 'Demo Family');
    expect(state.trees, hasLength(1));
    expect(state.hasFamily, isTrue);
    final tree = state.myFamily!;
    expect(tree.members, hasLength(9));
    expect(tree.generationCount, 4);
    expect(tree.byId('gp1')!.fatherId, 'ggp1');
    expect(tree.byId('gp1')!.motherId, 'ggp2');
  });

  test('second family create/join blocked until leave', () async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(demoName: 'Demo Family');
    await expectLater(
      state.addTree('Second'),
      throwsA(isA<OneFamilyException>()),
    );
    final code = await state.ensureInviteCode(state.myFamily!);
    // Own code binds profile; a different code is blocked.
    final joined = await state.joinWithCodeLocal(code, 'Zain Khan');
    expect(joined!.id, state.myFamily!.id);
    expect(state.myProfile!.name, 'Zain Khan');
    await expectLater(
      state.joinWithCodeLocal('FTB-ABCD-EFGH', 'Zain Khan'),
      throwsA(isA<OneFamilyException>()),
    );

    await state.leaveFamily();
    expect(state.hasFamily, isFalse);
    final created = await state.addTree('New Family');
    expect(state.myFamily!.id, created.id);
    await expectLater(
      state.addTree('Another'),
      throwsA(isA<OneFamilyException>()),
    );
  });

  test('ancestors added as people in same family, generations up', () async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(demoName: 'Demo Family');
    await state.leaveFamily();
    final tree = await state.addTree('Khan Family');
    final me = Member(id: 'me', name: 'Me', gender: Gender.male);
    await state.upsertMember(tree, me);
    final father = await state.addAncestor(
      tree,
      me,
      father: true,
      name: 'Father',
    );
    final gf = await state.addAncestor(
      tree,
      father,
      father: true,
      name: 'Grandfather',
    );
    final ggf = await state.addAncestor(
      tree,
      gf,
      father: true,
      name: 'Great Grandfather',
    );
    final ggm = await state.addAncestor(
      tree,
      gf,
      father: false,
      name: 'Great Grandmother',
    );
    expect(state.trees, hasLength(1));
    expect(tree.members, hasLength(5));
    expect(tree.generationCount, 4);
    expect(tree.byId(gf.id)!.fatherId, ggf.id);
    expect(tree.byId(gf.id)!.motherId, ggm.id);
    expect(tree.byId(ggf.id)!.spouseId, ggm.id);
  });

  test('import merges people into one family, never a second', () async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(demoName: 'Demo Family');
    final before = state.myFamily!.members.length;
    final imported = FamilyTree(
      id: 'other',
      name: 'Other',
      members: [
        Member(id: 'gp1', name: 'Imported Aunt', gender: Gender.female),
      ],
    );
    final people = await state.importTrees([imported]);
    expect(people, 1);
    expect(state.trees, hasLength(1));
    expect(state.myFamily!.members, hasLength(before + 1));

    const ged = '0 HEAD\n0 @I1@ INDI\n1 NAME Gedcom Uncle\n1 SEX M\n0 TRLR\n';
    final tree = await state.importGedcom(ged);
    expect(tree.id, state.myFamily!.id);
    expect(state.trees, hasLength(1));
    expect(tree.members.any((m) => m.name == 'Gedcom Uncle'), isTrue);
  });

  test('migration merges stored multiple families into one', () async {
    final a = FamilyTree(
      id: 'a',
      name: 'A',
      members: [Member(id: 'm1', name: 'Bound Person', claimedByMe: true)],
    );
    final b = FamilyTree(
      id: 'b',
      name: 'B',
      members: [
        Member(id: 'm1', name: 'Other Person'),
        Member(id: 'm2', name: 'Also Bound', claimedByMe: true),
      ],
    );
    SharedPreferences.setMockInitialValues({
      'ftb.seeded.v1': true,
      'ftb.trees.v1': jsonEncode([b.toJson(), a.toJson()]),
    });
    final state = await AppState.load(demoName: 'Demo Family');
    expect(state.trees, hasLength(1));
    expect(state.myFamily!.id, 'b'); // first stored family kept
    expect(state.myFamily!.members, hasLength(3)); // nobody lost
    expect(state.myFamily!.members.where((m) => m.claimedByMe), hasLength(1));
    expect(state.myProfile!.name, 'Also Bound');
    // Persisted merged state reloads as one family.
    final prefs = await SharedPreferences.getInstance();
    expect(
      AppState.decodeTrees(prefs.getString('ftb.trees.v1')!),
      hasLength(1),
    );
  });

  test('family code format still valid for join', () {
    expect(isValidFamilyCode('FTB-ABCD-EFGH'), isTrue);
  });

  testWidgets(
    'home explains one family and offers add member, not new family',
    (tester) async {
      SharedPreferences.setMockInitialValues({'ftb.onboardingSeen': true});
      final state = await AppState.load(demoName: 'Demo Family');
      await tester.pumpWidget(FamilyTreeApp(state: state));
      await tester.pumpAndSettle();
      expect(find.text('My Family'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('One person, one family'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('One person, one family'), findsOneWidget);
      expect(find.textContaining('great-grandfather'), findsWidgets);
      expect(find.text('Create my family'), findsNothing);
      expect(find.text('Add Member'), findsWidgets);
    },
  );
}
