import 'dart:math' as math;

import 'models.dart';

/// Relative matching + family-code helpers (pure logic, unit-tested).
///
/// Mirrors backend/src/matching.ts so recommendations also work offline
/// between trees stored/imported on this device: a distant relative whose
/// great-grandfather is the same person gets a common-ancestor suggestion.

const _titles = {
  'mr',
  'mrs',
  'ms',
  'dr',
  'haji',
  'hajji',
  'mian',
  'chaudhry',
  'malik',
  'sheikh',
  'syed',
  'muhammad',
  'mohammad',
  'mohammed',
  'md',
  'm',
};

String normalizeName(String name) {
  final cleaned = name
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty && !_titles.contains(t));
  return cleaned.join(' ').trim();
}

int _levenshtein(String a, String b) {
  final dp = List.generate(
    a.length + 1,
    (i) =>
        List<int>.generate(b.length + 1, (j) => i == 0 ? j : (j == 0 ? i : 0)),
  );
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      dp[i][j] = math.min(
        math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
        dp[i - 1][j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
      );
    }
  }
  return dp[a.length][b.length];
}

int nameScore(String a, String b) {
  final na = normalizeName(a), nb = normalizeName(b);
  if (na.isEmpty || nb.isEmpty) return 0;
  if (na == nb) return 50;
  final ta = na.split(' ').toSet(), tb = nb.split(' ').toSet();
  final shared = ta.where(tb.contains).length;
  var score = (shared / math.max(ta.length, math.max(tb.length, 1)) * 34)
      .round();
  final sim =
      1 - _levenshtein(na, nb) / math.max(na.length, math.max(nb.length, 1));
  if (sim >= 0.85) score = math.max(score, 30);
  if (sim >= 0.7) score = math.max(score, 18);
  return score;
}

/// Ancestors of [member]: memberId -> generations above (1 = parent).
Map<String, int> ancestorsOf(FamilyTree tree, Member member) {
  final out = <String, int>{};
  final queue = <(String, int)>[
    if (member.fatherId != null) (member.fatherId!, 1),
    if (member.motherId != null) (member.motherId!, 1),
  ];
  while (queue.isNotEmpty) {
    final (id, dist) = queue.removeAt(0);
    if (out.containsKey(id) && out[id]! <= dist) continue;
    final row = tree.byId(id);
    if (row == null) continue;
    out[id] = dist;
    if (row.fatherId != null) queue.add((row.fatherId!, dist + 1));
    if (row.motherId != null) queue.add((row.motherId!, dist + 1));
  }
  return out;
}

({int score, List<String> reasons}) scorePair(
  FamilyTree aTree,
  Member a,
  FamilyTree bTree,
  Member b,
) {
  final reasons = <String>[];
  var score = nameScore(a.name, b.name);
  if (score >= 50) {
    reasons.add('same_name');
  } else if (score >= 25) {
    reasons.add('similar_name');
  }
  final ya = a.birthDate?.year, yb = b.birthDate?.year;
  if (ya != null && yb != null) {
    final diff = (ya - yb).abs();
    if (diff == 0) {
      score += 20;
      reasons.add('same_birth_year');
    } else if (diff <= 2) {
      score += 12;
      reasons.add('close_birth_year');
    } else if (diff <= 5) {
      score += 5;
    } else if (diff > 15) {
      score -= 30;
    }
  }
  final da = a.deathDate?.year, db = b.deathDate?.year;
  if (da != null && db != null && (da - db).abs() <= 2) {
    score += 10;
    reasons.add('same_death_year');
  }
  if (a.gender != Gender.other && b.gender != Gender.other) {
    score += a.gender == b.gender ? 5 : -25;
  }
  Set<String> ancestorNames(FamilyTree t, Member m) => {
    for (final id in ancestorsOf(t, m).keys)
      if (normalizeName(t.byId(id)?.name ?? '').isNotEmpty)
        normalizeName(t.byId(id)!.name),
  };
  final sharedAncestors = ancestorNames(
    aTree,
    a,
  ).intersection(ancestorNames(bTree, b));
  if (sharedAncestors.isNotEmpty) {
    score += math.min(45, sharedAncestors.length * 15);
    reasons.add('shared_ancestor_names');
  }
  final spouseA = normalizeName(aTree.byId(a.spouseId)?.name ?? '');
  final spouseB = normalizeName(bTree.byId(b.spouseId)?.name ?? '');
  if (spouseA.isNotEmpty && spouseA == spouseB) {
    score += 10;
    reasons.add('same_spouse_name');
  }
  return (score: score.clamp(0, 100), reasons: reasons);
}

enum RecommendationType { possibleSamePerson, commonAncestor }

class RelativeRecommendation {
  const RelativeRecommendation({
    required this.type,
    required this.score,
    required this.reasons,
    required this.myTree,
    required this.myMember,
    required this.otherTree,
    required this.otherMember,
    this.myDistance,
    this.otherDistance,
  });

  final RecommendationType type;
  final int score;
  final List<String> reasons;
  final FamilyTree myTree;
  final Member myMember;
  final FamilyTree otherTree;
  final Member otherMember;

  /// Generations from each descendant up to the common ancestor.
  final int? myDistance;
  final int? otherDistance;

  String get key =>
      '${myTree.id}:${myMember.id}|${otherTree.id}:${otherMember.id}';
}

/// Compare [mine] against [other]. Living members of [other] are hidden when
/// that family has hideLiving on (privacy, like Ancestry/MyHeritage).
List<RelativeRecommendation> recommendationsBetween(
  FamilyTree mine,
  FamilyTree other,
) {
  bool visible(Member m) => !(other.hideLiving && m.isLiving);
  final out = <RelativeRecommendation>[];

  for (final a in mine.members) {
    for (final b in other.members.where(visible)) {
      final s = scorePair(mine, a, other, b);
      if (s.score >= 55) {
        out.add(
          RelativeRecommendation(
            type: RecommendationType.possibleSamePerson,
            score: s.score,
            reasons: s.reasons,
            myTree: mine,
            myMember: a,
            otherTree: other,
            otherMember: b,
          ),
        );
      }
    }
  }

  final seen = <String>{};
  for (final a in mine.members) {
    final aAnc = ancestorsOf(mine, a);
    if (aAnc.isEmpty) continue;
    for (final b in other.members) {
      final bAnc = ancestorsOf(other, b);
      if (bAnc.isEmpty) continue;
      for (final aEntry in aAnc.entries) {
        final aAncestor = mine.byId(aEntry.key)!;
        for (final bEntry in bAnc.entries) {
          final bAncestor = other.byId(bEntry.key)!;
          if (!visible(bAncestor)) continue;
          if (!seen.add('${aAncestor.id}|${bAncestor.id}')) continue;
          final s = scorePair(mine, aAncestor, other, bAncestor);
          if (s.score >= 55) {
            out.add(
              RelativeRecommendation(
                type: RecommendationType.commonAncestor,
                score: s.score,
                reasons: {...s.reasons, 'common_ancestor'}.toList(),
                myTree: mine,
                myMember: aAncestor,
                otherTree: other,
                otherMember: bAncestor,
                myDistance: aEntry.value,
                otherDistance: bEntry.value,
              ),
            );
          }
        }
      }
    }
  }

  final best = <String, RelativeRecommendation>{};
  for (final r in out) {
    final prev = best[r.key];
    if (prev == null ||
        r.score > prev.score ||
        (r.type == RecommendationType.commonAncestor &&
            prev.type != RecommendationType.commonAncestor)) {
      best[r.key] = r;
    }
  }
  return best.values.toList()..sort((x, y) => y.score.compareTo(x.score));
}

/// How two people in the same tree are related (cousin calculator).
class Relationship {
  const Relationship(
    this.kind, {
    this.cousinDegree = 0,
    this.removed = 0,
    this.generations = 0,
  });
  final String kind; // self|ancestor|descendant|sibling|cousin|unrelated|spouse
  final int cousinDegree;
  final int removed;
  final int generations;
}

Relationship relationshipBetween(FamilyTree tree, Member a, Member b) {
  if (a.id == b.id) return const Relationship('self');
  if (a.spouseId == b.id) return const Relationship('spouse');
  final aAnc = ancestorsOf(tree, a);
  final bAnc = ancestorsOf(tree, b);
  if (aAnc.containsKey(b.id)) {
    return Relationship('ancestor', generations: aAnc[b.id]!);
  }
  if (bAnc.containsKey(a.id)) {
    return Relationship('descendant', generations: bAnc[a.id]!);
  }
  final common = aAnc.keys.where(bAnc.containsKey).toList();
  if (common.isEmpty) return const Relationship('unrelated');
  common.sort((x, y) => (aAnc[x]! + bAnc[x]!).compareTo(aAnc[y]! + bAnc[y]!));
  final da = aAnc[common.first]!, db = bAnc[common.first]!;
  if (da == 1 && db == 1) return const Relationship('sibling');
  return Relationship(
    'cousin',
    cousinDegree: math.min(da, db) - 1,
    removed: (da - db).abs(),
  );
}

// ---- family invite codes (offline generation; backend codes are hashed) ----
const _codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

String generateFamilyCode([math.Random? random]) {
  final r = random ?? math.Random.secure();
  String part() => List.generate(
    4,
    (_) => _codeAlphabet[r.nextInt(_codeAlphabet.length)],
  ).join();
  return 'FTB-${part()}-${part()}';
}

String normalizeFamilyCode(String code) =>
    code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

bool isValidFamilyCode(String code) =>
    RegExp(r'^FTB[A-Z2-9]{8}$').hasMatch(normalizeFamilyCode(code));
