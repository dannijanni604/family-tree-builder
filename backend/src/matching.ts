// Relative matching: possible same person + common-ancestor detection.
// Pure functions over plain member objects (memberOut shape), unit-testable.

export interface MatchMember {
  id: string;
  treeId: string;
  name: string;
  gender?: string;
  birthDate?: string | null;
  deathDate?: string | null;
  parentIds?: string[];
  spouseIds?: string[];
}

const TITLES = new Set(["mr", "mrs", "ms", "dr", "haji", "hajji", "mian", "chaudhry", "malik", "sheikh", "syed", "muhammad", "mohammad", "mohammed", "md", "m"]);

export function normalizeName(name: string): string {
  const base = name
    .normalize("NFKD")
    .replace(/[̀-ͯ]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9؀-ۿऀ-ॿ\s]/g, " ")
    .split(/\s+/)
    .filter((t) => t && !TITLES.has(t));
  return base.join(" ").trim();
}

function tokens(name: string): Set<string> {
  return new Set(normalizeName(name).split(/\s+/).filter(Boolean));
}

function levenshtein(a: string, b: string): number {
  const dp = Array.from({ length: a.length + 1 }, (_, i) => [i, ...Array(b.length).fill(0)]);
  for (let j = 0; j <= b.length; j++) dp[0][j] = j;
  for (let i = 1; i <= a.length; i++)
    for (let j = 1; j <= b.length; j++)
      dp[i][j] = Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
  return dp[a.length][b.length];
}

export function nameScore(a: string, b: string): number {
  const na = normalizeName(a), nb = normalizeName(b);
  if (!na || !nb) return 0;
  if (na === nb) return 50;
  const ta = tokens(a), tb = tokens(b);
  const shared = [...ta].filter((t) => tb.has(t)).length;
  const ratio = shared / Math.max(ta.size, tb.size, 1);
  let score = Math.round(ratio * 34);
  const sim = 1 - levenshtein(na, nb) / Math.max(na.length, nb.length, 1);
  if (sim >= 0.85) score = Math.max(score, 30);
  else if (sim >= 0.7) score = Math.max(score, 18);
  return score;
}

const year = (d?: string | null) => (d && /^\d{4}/.test(d) ? parseInt(d.slice(0, 4), 10) : null);

/** Ancestors of a member within its tree: id -> generations above (1 = parent). */
export function ancestorsOf(member: MatchMember, byId: Map<string, MatchMember>): Map<string, number> {
  const out = new Map<string, number>();
  const queue: Array<[string, number]> = (member.parentIds ?? []).map((id) => [id, 1]);
  while (queue.length) {
    const [id, dist] = queue.shift()!;
    if (out.has(id) && out.get(id)! <= dist) continue;
    const row = byId.get(id);
    if (!row) continue;
    out.set(id, dist);
    for (const p of row.parentIds ?? []) queue.push([p, dist + 1]);
  }
  return out;
}

export interface PairScore { score: number; reasons: string[] }

export function scorePair(
  a: MatchMember, b: MatchMember,
  aById: Map<string, MatchMember>, bById: Map<string, MatchMember>,
): PairScore {
  const reasons: string[] = [];
  let score = nameScore(a.name, b.name);
  if (score >= 50) reasons.push("same_name");
  else if (score >= 25) reasons.push("similar_name");

  const ya = year(a.birthDate), yb = year(b.birthDate);
  if (ya && yb) {
    const diff = Math.abs(ya - yb);
    if (diff === 0) { score += 20; reasons.push("same_birth_year"); }
    else if (diff <= 2) { score += 12; reasons.push("close_birth_year"); }
    else if (diff <= 5) score += 5;
    else if (diff > 15) score -= 30;
  }
  const da = year(a.deathDate), db = year(b.deathDate);
  if (da && db && Math.abs(da - db) <= 2) { score += 10; reasons.push("same_death_year"); }

  const ga = (a.gender ?? "").toLowerCase(), gb = (b.gender ?? "").toLowerCase();
  if (ga && gb && ga !== "unknown" && gb !== "unknown" && ga !== "other" && gb !== "other") {
    if (ga === gb) score += 5; else score -= 25;
  }

  const ancNames = (m: MatchMember, byId: Map<string, MatchMember>) => {
    const names = new Map<string, number>();
    for (const [id, dist] of ancestorsOf(m, byId)) {
      const n = normalizeName(byId.get(id)?.name ?? "");
      if (n) names.set(n, Math.min(names.get(n) ?? 99, dist));
    }
    return names;
  };
  const aa = ancNames(a, aById), ab = ancNames(b, bById);
  let sharedAncestors = 0;
  for (const n of aa.keys()) if (ab.has(n)) sharedAncestors++;
  if (sharedAncestors) {
    score += Math.min(45, sharedAncestors * 15);
    reasons.push("shared_ancestor_names");
  }
  const spouseNames = (m: MatchMember, byId: Map<string, MatchMember>) =>
    new Set((m.spouseIds ?? []).map((id) => normalizeName(byId.get(id)?.name ?? "")).filter(Boolean));
  const sa = spouseNames(a, aById), sb = spouseNames(b, bById);
  if ([...sa].some((n) => sb.has(n))) { score += 10; reasons.push("same_spouse_name"); }

  return { score: Math.max(0, Math.min(100, score)), reasons };
}

export interface Recommendation {
  type: "possible_same_person" | "common_ancestor";
  score: number;
  reasons: string[];
  myMember: MatchMember;
  otherMember: MatchMember;
  /** For common_ancestor: generations from each descendant up to the ancestor. */
  myDistance?: number;
  otherDistance?: number;
  myDescendant?: MatchMember;
  otherDescendant?: MatchMember;
}

/**
 * Compare my tree against another tree.
 * `otherVisible` filters other-tree members that privacy hides (e.g. living).
 */
export function recommend(
  mine: MatchMember[], other: MatchMember[],
  otherVisible: (m: MatchMember) => boolean = () => true,
): Recommendation[] {
  const myById = new Map(mine.map((m) => [m.id, m]));
  const otherById = new Map(other.map((m) => [m.id, m]));
  const visibleOther = other.filter(otherVisible);
  const out: Recommendation[] = [];

  // 1) Possible same person (e.g. the shared great-grandfather in both trees).
  for (const a of mine) {
    for (const b of visibleOther) {
      const { score, reasons } = scorePair(a, b, myById, otherById);
      if (score >= 55) out.push({ type: "possible_same_person", score, reasons, myMember: a, otherMember: b });
    }
  }

  // 2) Common ancestor: a descendant in each tree shares an ancestor profile
  //    (same normalized name, compatible years) — e.g. "the father of his
  //    grandfather and mine are the same person".
  const seen = new Set<string>();
  for (const a of mine) {
    const aAnc = ancestorsOf(a, myById);
    if (!aAnc.size) continue;
    for (const b of other) {
      const bAnc = ancestorsOf(b, otherById);
      if (!bAnc.size) continue;
      for (const [aAncId, aDist] of aAnc) {
        const aAncestor = myById.get(aAncId)!;
        for (const [bAncId, bDist] of bAnc) {
          const bAncestor = otherById.get(bAncId)!;
          if (!otherVisible(bAncestor)) continue;
          const key = `${aAncId}|${bAncId}`;
          if (seen.has(key)) continue;
          const { score, reasons } = scorePair(aAncestor, bAncestor, myById, otherById);
          if (score >= 55) {
            seen.add(key);
            out.push({
              type: "common_ancestor", score,
              reasons: [...new Set([...reasons, "common_ancestor"])],
              myMember: aAncestor, otherMember: bAncestor,
              myDistance: aDist, otherDistance: bDist,
              myDescendant: a, otherDescendant: b,
            });
          }
        }
      }
    }
  }

  // Dedupe same pair keeping the strongest, sort by score desc.
  const best = new Map<string, Recommendation>();
  for (const r of out) {
    const key = `${r.myMember.id}|${r.otherMember.id}`;
    const prev = best.get(key);
    if (!prev || r.score > prev.score || (r.type === "common_ancestor" && prev.type !== "common_ancestor")) best.set(key, r);
  }
  return [...best.values()].sort((x, y) => y.score - x.score).slice(0, 50);
}
